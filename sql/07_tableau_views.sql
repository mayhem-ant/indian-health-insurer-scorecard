/* ============================================================================
   07_tableau_views.sql  -  flat tables for Tableau   (run after 04 and 06)

   Tableau Public cannot connect to SQL Server, only to files. So we export these views to CSV
   (see /tableau/export_for_tableau.py) and Tableau reads the CSVs.

     vw_tableau_insurer_year   one row per insurer x year: facts + Q2 growth + Q3 ranks + Q4 rolling + Q5 band
     vw_tableau_claims_status  stand-alone health insurers: claim rejection and settlement speed (optional page)
     vw_q6_scorecard           already exists (06): one row per ranked insurer with the three component scores

   LEFT JOINs keep every insurer-year, even where a Q2-Q5 view has no row for it (small or missing years).
   ============================================================================ */

USE HealthInsurerScorecard;
GO

CREATE OR ALTER VIEW dbo.vw_tableau_insurer_year AS
SELECT v.insurer_id,
       v.short_name,
       v.sector,
       v.status,
       v.year_key,
       v.fy_label,
       v.nep_crore,
       v.claims_crore,
       100.0 * v.icr                         AS icr_pct,
       CAST(v.is_event_year AS INT)          AS is_event_year,        -- 1 = merger / demerger distorts this year
       CASE WHEN v.nep_lakh > 0
            THEN RANK() OVER (PARTITION BY v.year_key, CASE WHEN v.nep_lakh > 0 THEN 1 ELSE 0 END
                              ORDER BY v.nep_lakh DESC) END                 AS premium_rank,   -- 1 = biggest that year
       g.yoy_growth_pct,
       g.cagr_5y_pct,
       g.small_base_yoy,
       g.small_base_cagr,
       r.icr_avg_3y_pct,
       r.icr_sd_3y_pts,
       k.rank_highest_icr,
       k.rank_lowest_icr,
       k.insurers_ranked,
       b.band_flag,
       b.pts_outside_band
FROM dbo.vw_insurer_year        AS v
LEFT JOIN dbo.vw_q2_premium_growth AS g ON g.insurer_id = v.insurer_id AND g.year_key = v.year_key
LEFT JOIN dbo.vw_q4_icr_rolling    AS r ON r.insurer_id = v.insurer_id AND r.year_key = v.year_key
LEFT JOIN dbo.vw_q3_icr_rank       AS k ON k.insurer_id = v.insurer_id AND k.year_key = v.year_key
LEFT JOIN dbo.vw_q5_icr_band       AS b ON b.insurer_id = v.insurer_id AND b.year_key = v.year_key;
GO

CREATE OR ALTER VIEW dbo.vw_tableau_claims_status AS
SELECT c.insurer_id,
       i.short_name,
       c.year_key,
       y.fy_label,
       c.intimated,
       c.paid,
       c.repudiated,
       c.os_end,
       100.0 * c.repudiation_share AS repudiation_pct,
       c.age_lt_3m                 AS paid_within_3m_pct
FROM dbo.fact_claims_status_year AS c
JOIN dbo.dim_insurer             AS i ON i.insurer_id = c.insurer_id
JOIN dbo.dim_year                AS y ON y.year_key   = c.year_key;
GO

PRINT 'Tableau views created. From the repository root, run python tableau/export_for_tableau.py.';
