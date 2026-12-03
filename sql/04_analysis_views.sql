/* ============================================================================
   04_analysis_views.sql  -  analysis questions Q1 to Q4   (SQL Server 2017+)
   Run after 01-03. The Tableau export views build on these calculations.

   HELPERS
     vw_params           one place for the cut-offs used below
     vw_insurer_year     fact + names + years, in Rs crore, with ICR   (every view starts from this)
     vw_industry_year    industry totals per year (for KPI cards and the "industry average" line)

   QUESTIONS
     Q1  vw_q1_sector_share      premium share by sector, and how it moved since FY2016   (CTE, aggregation)
     Q2  vw_q2_premium_growth    year-on-year growth and 5-year CAGR per insurer         (LAG)
     Q3  vw_q3_icr_rank          highest / lowest ICR each year                          (RANK ... PARTITION BY)
     Q4  vw_q4_icr_rolling       3-year rolling average and spread of ICR                (window frames, STDEV)
         vw_q4_icr_stability     one row per insurer: how stable has ICR been in the last 5 years

   READING THE NUMBERS
     * nep = net earned premium, claims = net claims incurred, both in Rs crore here (1 crore = 100 lakh).
     * ICR = claims / premium.  It is shown as a percentage (87.0 = 87%).
     * Views skip tiny insurers: premium below vw_params.min_base_nep_lakh is too small for a meaningful ICR.
     * is_event_year = 1 means a merger / demerger / run-off distorts that year: read growth there with care.
   ============================================================================ */

USE HealthInsurerScorecard;
GO

/* ---------------------------------------------------------------- helpers */
CREATE OR ALTER VIEW dbo.vw_params AS
SELECT CAST(1000 AS DECIMAL(20,4)) AS min_base_nep_lakh;      -- Rs 10 crore: smaller books give noisy ratios
GO

CREATE OR ALTER VIEW dbo.vw_insurer_year AS
SELECT f.insurer_id,
       i.short_name,
       i.insurer_name,
       i.sector,
       i.status,
       f.year_key,
       y.fiscal_year,
       y.fy_label,
       f.nep_lakh,
       f.claims_lakh,
       f.nep_lakh    / 100.0 AS nep_crore,
       f.claims_lakh / 100.0 AS claims_crore,
       f.icr_calc            AS icr,                          -- fraction, e.g. 0.87
       f.is_event_year
FROM dbo.fact_insurer_year AS f
JOIN dbo.dim_insurer       AS i ON i.insurer_id = f.insurer_id
JOIN dbo.dim_year          AS y ON y.year_key   = f.year_key;
GO

CREATE OR ALTER VIEW dbo.vw_industry_year AS
SELECT year_key,
       fy_label,
       SUM(nep_crore)                                        AS industry_nep_crore,
       SUM(claims_crore)                                     AS industry_claims_crore,
       100.0 * SUM(claims_crore) / NULLIF(SUM(nep_crore), 0) AS industry_icr_pct,
       COUNT(CASE WHEN nep_lakh > 0 THEN 1 END)              AS insurers_reporting
FROM dbo.vw_insurer_year
GROUP BY year_key, fy_label;
GO

/* ---------------------------------------------------------------- Q1: market share by sector
   Technique: aggregation + CTEs.
   Two CTEs: premium per sector-year, then the industry total per year, then divide.
   FIRST_VALUE pulls each sector's FY2016 share so we can show the change in percentage points. */
CREATE OR ALTER VIEW dbo.vw_q1_sector_share AS
WITH sector_year AS (
    SELECT year_key, fy_label, sector, SUM(nep_crore) AS nep_crore
    FROM dbo.vw_insurer_year
    GROUP BY year_key, fy_label, sector
),
industry_year AS (
    SELECT year_key, SUM(nep_crore) AS industry_nep_crore
    FROM sector_year
    GROUP BY year_key
),
shares AS (
    SELECT s.year_key, s.fy_label, s.sector, s.nep_crore, t.industry_nep_crore,
           100.0 * s.nep_crore / NULLIF(t.industry_nep_crore, 0) AS share_pct
    FROM sector_year AS s
    JOIN industry_year AS t ON t.year_key = s.year_key
)
SELECT year_key, fy_label, sector, nep_crore, industry_nep_crore, share_pct,
       share_pct - FIRST_VALUE(share_pct) OVER (PARTITION BY sector ORDER BY year_key) AS change_pts_since_first_year
FROM shares;
GO

/* ---------------------------------------------------------------- Q2: premium growth
   Technique: LAG().
   An insurer can have a missing year (we dropped all-zero rows), and LAG() looks at the previous ROW,
   not the previous YEAR. So we also LAG the year_key and only use the comparison when the years
   really are 1 (or 5) apart. Without this check a gap would silently turn into fake growth. */
CREATE OR ALTER VIEW dbo.vw_q2_premium_growth AS
WITH lagged AS (
    SELECT v.insurer_id, v.short_name, v.sector, v.year_key, v.fy_label,
           v.nep_lakh, v.nep_crore, v.is_event_year,
           LAG(v.nep_lakh, 1) OVER (PARTITION BY v.insurer_id ORDER BY v.year_key) AS prev1_nep_lakh,
           LAG(v.year_key, 1) OVER (PARTITION BY v.insurer_id ORDER BY v.year_key) AS prev1_year_key,
           LAG(v.nep_lakh, 5) OVER (PARTITION BY v.insurer_id ORDER BY v.year_key) AS prev5_nep_lakh,
           LAG(v.year_key, 5) OVER (PARTITION BY v.insurer_id ORDER BY v.year_key) AS prev5_year_key
    FROM dbo.vw_insurer_year AS v
    WHERE v.nep_lakh > 0
)
SELECT l.insurer_id, l.short_name, l.sector, l.year_key, l.fy_label, l.nep_crore, l.is_event_year,
       CASE WHEN l.prev1_year_key = l.year_key - 1 AND l.prev1_nep_lakh > 0
            THEN 100.0 * (l.nep_lakh / l.prev1_nep_lakh - 1) END                      AS yoy_growth_pct,
       CASE WHEN l.prev5_year_key = l.year_key - 5 AND l.prev5_nep_lakh > 0
            THEN 100.0 * (POWER(CAST(l.nep_lakh AS FLOAT) / CAST(l.prev5_nep_lakh AS FLOAT), 1.0 / 5) - 1)
            END                                                                        AS cagr_5y_pct,
       CASE WHEN l.prev1_nep_lakh < p.min_base_nep_lakh THEN 1 ELSE 0 END               AS small_base_yoy,
       CASE WHEN l.prev5_nep_lakh < p.min_base_nep_lakh THEN 1 ELSE 0 END               AS small_base_cagr
FROM lagged AS l
CROSS JOIN dbo.vw_params AS p;
GO

/* ---------------------------------------------------------------- Q3: highest and lowest ICR each year
   Technique: RANK() OVER (PARTITION BY year ...).
   "Highest ICR" is not "best": a very high ICR means the insurer pays out a lot relative to premium
   (above 100% it loses money on claims); a very low one can mean overpricing or stingy payouts. */
CREATE OR ALTER VIEW dbo.vw_q3_icr_rank AS
WITH eligible AS (
    SELECT v.insurer_id, v.short_name, v.sector, v.year_key, v.fy_label,
           v.nep_crore, v.icr, v.is_event_year
    FROM dbo.vw_insurer_year AS v
    CROSS JOIN dbo.vw_params AS p
    WHERE v.nep_lakh >= p.min_base_nep_lakh
      AND v.icr IS NOT NULL
)
SELECT insurer_id, short_name, sector, year_key, fy_label, nep_crore,
       100.0 * icr                                                  AS icr_pct,
       RANK() OVER (PARTITION BY year_key ORDER BY icr DESC)        AS rank_highest_icr,
       RANK() OVER (PARTITION BY year_key ORDER BY icr ASC)         AS rank_lowest_icr,
       COUNT(*) OVER (PARTITION BY year_key)                        AS insurers_ranked,
       is_event_year
FROM eligible;
GO

/* ---------------------------------------------------------------- Q4a: 3-year rolling ICR
   Technique: window frame  ROWS BETWEEN 2 PRECEDING AND CURRENT ROW  with AVG and STDEV.
   The window is only valid when it holds 3 consecutive years (same gap check as Q2). */
CREATE OR ALTER VIEW dbo.vw_q4_icr_rolling AS
WITH eligible AS (
    SELECT v.insurer_id, v.short_name, v.sector, v.year_key, v.fy_label,
           CAST(v.icr AS FLOAT) AS icr, v.is_event_year
    FROM dbo.vw_insurer_year AS v
    CROSS JOIN dbo.vw_params AS p
    WHERE v.nep_lakh >= p.min_base_nep_lakh
      AND v.icr IS NOT NULL
),
windowed AS (
    SELECT e.*,
           COUNT(*)      OVER (PARTITION BY insurer_id ORDER BY year_key ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS rows_in_window,
           MIN(year_key) OVER (PARTITION BY insurer_id ORDER BY year_key ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS window_first_year,
           AVG(icr)      OVER (PARTITION BY insurer_id ORDER BY year_key ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS avg_3y,
           STDEV(icr)    OVER (PARTITION BY insurer_id ORDER BY year_key ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS sd_3y
    FROM eligible AS e
)
SELECT insurer_id, short_name, sector, year_key, fy_label,
       100.0 * icr AS icr_pct,
       CASE WHEN rows_in_window = 3 AND window_first_year = year_key - 2 THEN 100.0 * avg_3y END AS icr_avg_3y_pct,
       CASE WHEN rows_in_window = 3 AND window_first_year = year_key - 2 THEN 100.0 * sd_3y  END AS icr_sd_3y_pts,
       is_event_year
FROM windowed;
GO

/* ---------------------------------------------------------------- Q4b: who is stable?
   One row per insurer, looking at the latest 5 fiscal years in the data (FY2021-FY2025 at present).
   icr_sd_pts = standard deviation of yearly ICR, in percentage points: smaller = steadier.
   Only insurers with all 5 years get a stability_rank; others are shown but not ranked.
   Note: FY2022 (COVID) pushed almost every insurer's ICR up, so part of the spread is industry-wide. */
CREATE OR ALTER VIEW dbo.vw_q4_icr_stability AS
WITH eligible AS (
    SELECT v.insurer_id, v.short_name, v.sector, v.year_key,
           CAST(v.icr AS FLOAT) AS icr,
           MAX(v.year_key) OVER () AS latest_year
    FROM dbo.vw_insurer_year AS v
    CROSS JOIN dbo.vw_params AS p
    WHERE v.nep_lakh >= p.min_base_nep_lakh
      AND v.icr IS NOT NULL
),
per_insurer AS (
    SELECT insurer_id, short_name, sector,
           COUNT(*)           AS years_in_window,
           100.0 * AVG(icr)   AS icr_avg_pct,
           100.0 * STDEV(icr) AS icr_sd_pts,
           100.0 * MIN(icr)   AS icr_min_pct,
           100.0 * MAX(icr)   AS icr_max_pct
    FROM eligible
    WHERE year_key > latest_year - 5
    GROUP BY insurer_id, short_name, sector
)
SELECT insurer_id, short_name, sector, years_in_window,
       icr_avg_pct, icr_sd_pts, icr_min_pct, icr_max_pct,
       CASE WHEN years_in_window = 5 THEN 1 ELSE 0 END AS has_full_window,
       CASE WHEN years_in_window = 5
            THEN RANK() OVER (PARTITION BY CASE WHEN years_in_window = 5 THEN 1 ELSE 0 END
                              ORDER BY icr_sd_pts) END  AS stability_rank
FROM per_insurer;
GO

PRINT 'Views created. Try the example queries in 05_try_the_views.sql.';
