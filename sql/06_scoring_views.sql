/* ============================================================================
   06_scoring_views.sql  -  Q5 (healthy ICR band) and Q6 (overall ranking)
   Run after 04_analysis_views.sql.  Safe to re-run (CREATE OR ALTER).

   vw_scoring_params defines the ICR thresholds, default weights and minimum latest-year premium.

   PARAMETERS (defaults)
     healthy ICR band      60% to 100%
        lower edge 60%  : about the 10th percentile of insurer ICRs in FY2023-25 (60.4%), i.e. unusually low vs peers
        upper edge 100% : claims equal premium. Above this the insurer loses money on claims alone.
     sweet spot            75% to 95%   (about the middle half of FY2023-25 insurer ICRs: 73.8% to 97.1%)
     weights               ICR fit 40 | stability 30 | growth 30   (the Tableau sliders recalculate the displayed ranking)
     minimum size to rank  Rs 100 crore of premium in the latest year (a broker needs scale)

   HOW THE SCORE WORKS  (each part is 0 to 100)
     ICR fit    average ICR of the last 3 years. 100 inside the sweet spot, fading in a straight line to 0 at the
                band edges, 0 outside the band.
     Stability  100 x (share of ranked peers whose 5-year ICR spread is LARGER than yours).
     Growth     100 x (share of ranked peers whose 5-year premium CAGR is SMALLER than yours).
                Uses pro forma premium: a merged insurer is combined with its predecessor in every year,
                so a merger does not look like growth.
     Total      weighted average of the three.
   Stability and growth use percentile ranks (relative to peers) so one extreme insurer cannot squash everyone else.
   ============================================================================ */

USE HealthInsurerScorecard;
GO

CREATE OR ALTER VIEW dbo.vw_scoring_params AS
SELECT CAST(60    AS FLOAT)         AS band_low_pct,
       CAST(100   AS FLOAT)         AS band_high_pct,
       CAST(75    AS FLOAT)         AS sweet_low_pct,
       CAST(95    AS FLOAT)         AS sweet_high_pct,
       CAST(40    AS FLOAT)         AS weight_icr,
       CAST(30    AS FLOAT)         AS weight_stability,
       CAST(30    AS FLOAT)         AS weight_growth,
       CAST(10000 AS DECIMAL(20,4)) AS min_rank_nep_lakh;          -- Rs 100 crore
GO

/* ---------------------------------------------------------------- Q5: insurers outside the healthy band
   Technique: CASE flags.  One row per insurer-year. */
CREATE OR ALTER VIEW dbo.vw_q5_icr_band AS
SELECT v.insurer_id, v.short_name, v.sector, v.year_key, v.fy_label, v.nep_crore,
       100.0 * v.icr AS icr_pct,
       CASE WHEN 100.0 * v.icr < s.band_low_pct  THEN N'Below band'
            WHEN 100.0 * v.icr > s.band_high_pct THEN N'Above band'
            ELSE N'Within band' END AS band_flag,
       CASE WHEN 100.0 * v.icr < s.band_low_pct  THEN 100.0 * v.icr - s.band_low_pct
            WHEN 100.0 * v.icr > s.band_high_pct THEN 100.0 * v.icr - s.band_high_pct
            ELSE 0 END AS pts_outside_band,
       v.is_event_year
FROM dbo.vw_insurer_year AS v
CROSS JOIN dbo.vw_params AS p
CROSS JOIN dbo.vw_scoring_params AS s
WHERE v.nep_lakh >= p.min_base_nep_lakh
  AND v.icr IS NOT NULL;
GO

/* Q5 summary: one row per insurer over the latest 5 years */
CREATE OR ALTER VIEW dbo.vw_q5_band_summary AS
WITH f AS (
    SELECT b.*, MAX(b.year_key) OVER () AS latest_year
    FROM dbo.vw_q5_icr_band AS b
)
SELECT insurer_id, short_name, sector,
       COUNT(*)                                                    AS years_in_window,
       SUM(CASE WHEN band_flag = N'Within band' THEN 1 ELSE 0 END) AS years_within_band,
       SUM(CASE WHEN band_flag = N'Above band'  THEN 1 ELSE 0 END) AS years_above_band,
       SUM(CASE WHEN band_flag = N'Below band'  THEN 1 ELSE 0 END) AS years_below_band,
       MAX(CASE WHEN year_key = latest_year THEN band_flag END)    AS latest_year_flag
FROM f
WHERE year_key > latest_year - 5
GROUP BY insurer_id, short_name, sector;
GO

/* ---------------------------------------------------------------- pro forma premium (for fair growth)
   Each insurer's premium is added to its successor's, in every year, using dim_insurer.successor_insurer_id.
   e.g. HDFC ERGO Health + HDFC ERGO General are one series, so the 2020 merger is not counted as growth. */
CREATE OR ALTER VIEW dbo.vw_pro_forma_nep AS
SELECT COALESCE(i.successor_insurer_id, f.insurer_id) AS entity_id,
       f.year_key,
       SUM(f.nep_lakh) AS nep_lakh
FROM dbo.fact_insurer_year AS f
JOIN dbo.dim_insurer       AS i ON i.insurer_id = f.insurer_id
WHERE f.nep_lakh > 0
GROUP BY COALESCE(i.successor_insurer_id, f.insurer_id), f.year_key;
GO

CREATE OR ALTER VIEW dbo.vw_q6_growth_input AS
WITH x AS (
    SELECT entity_id, year_key, nep_lakh,
           LAG(nep_lakh, 5) OVER (PARTITION BY entity_id ORDER BY year_key) AS prev5_nep_lakh,
           LAG(year_key, 5) OVER (PARTITION BY entity_id ORDER BY year_key) AS prev5_year_key,
           MAX(year_key) OVER ()                                            AS latest_year
    FROM dbo.vw_pro_forma_nep
)
SELECT entity_id AS insurer_id, nep_lakh, prev5_nep_lakh,
       100.0 * (POWER(CAST(nep_lakh AS FLOAT) / CAST(prev5_nep_lakh AS FLOAT), 1.0 / 5) - 1) AS cagr_5y_pro_forma_pct
FROM x
WHERE year_key = latest_year
  AND prev5_year_key = year_key - 5
  AND prev5_nep_lakh > 0;
GO

/* ---------------------------------------------------------------- Q6: overall ranking
   Technique: CTE chain.   latest year -> inputs -> eligibility -> scores -> total -> rank.
   Eligible = full 5-year ICR history, premium >= vw_scoring_params.min_rank_nep_lakh in the latest year,
   and a 5-year-ago premium of at least vw_params.min_base_nep_lakh (so growth is comparable). */
CREATE OR ALTER VIEW dbo.vw_q6_scorecard AS
WITH latest AS (
    SELECT MAX(year_key) AS year_key FROM dbo.fact_insurer_year
),
inputs AS (
    SELECT v.insurer_id, v.short_name, v.sector, y.fy_label AS latest_fy,
           v.nep_crore,
           r.icr_avg_3y_pct,
           st.icr_sd_pts,
           g.cagr_5y_pro_forma_pct,
           bs.years_within_band, bs.latest_year_flag
    FROM latest AS l
    JOIN dbo.vw_insurer_year        AS v  ON v.year_key = l.year_key
    JOIN dbo.dim_year               AS y  ON y.year_key = l.year_key
    JOIN dbo.vw_q4_icr_rolling      AS r  ON r.insurer_id = v.insurer_id AND r.year_key = l.year_key
    JOIN dbo.vw_q4_icr_stability    AS st ON st.insurer_id = v.insurer_id AND st.has_full_window = 1
    JOIN dbo.vw_q6_growth_input     AS g  ON g.insurer_id = v.insurer_id
    JOIN dbo.vw_q5_band_summary     AS bs ON bs.insurer_id = v.insurer_id
    CROSS JOIN dbo.vw_params         AS p
    CROSS JOIN dbo.vw_scoring_params AS s
    WHERE r.icr_avg_3y_pct IS NOT NULL
      AND v.nep_lakh        >= s.min_rank_nep_lakh
      AND g.prev5_nep_lakh  >= p.min_base_nep_lakh
),
scored AS (
    SELECT i.*,
           CASE WHEN i.icr_avg_3y_pct BETWEEN s.sweet_low_pct AND s.sweet_high_pct THEN 100.0
                WHEN i.icr_avg_3y_pct >= s.band_low_pct  AND i.icr_avg_3y_pct < s.sweet_low_pct
                     THEN 100.0 * (i.icr_avg_3y_pct - s.band_low_pct) / (s.sweet_low_pct - s.band_low_pct)
                WHEN i.icr_avg_3y_pct >  s.sweet_high_pct AND i.icr_avg_3y_pct <= s.band_high_pct
                     THEN 100.0 * (s.band_high_pct - i.icr_avg_3y_pct) / (s.band_high_pct - s.sweet_high_pct)
                ELSE 0.0 END                                                   AS icr_fit_score,
           100.0 * (1 - PERCENT_RANK() OVER (ORDER BY i.icr_sd_pts))           AS stability_score,
           100.0 * PERCENT_RANK() OVER (ORDER BY i.cagr_5y_pro_forma_pct)      AS growth_score
    FROM inputs AS i
    CROSS JOIN dbo.vw_scoring_params AS s
),
totals AS (
    SELECT sc.*,
           (s.weight_icr * sc.icr_fit_score + s.weight_stability * sc.stability_score + s.weight_growth * sc.growth_score)
           / (s.weight_icr + s.weight_stability + s.weight_growth)             AS total_score
    FROM scored AS sc
    CROSS JOIN dbo.vw_scoring_params AS s
)
SELECT RANK() OVER (ORDER BY total_score DESC) AS overall_rank,
       insurer_id, short_name, sector, latest_fy, nep_crore,
       icr_avg_3y_pct, icr_fit_score,
       icr_sd_pts,     stability_score,
       cagr_5y_pro_forma_pct, growth_score,
       total_score,
       latest_year_flag, years_within_band
FROM totals;
GO

PRINT 'Scoring views created. Try: SELECT * FROM dbo.vw_q6_scorecard ORDER BY overall_rank;';
