/* 03_checks.sql - run after 02_load_data.sql.  Every check should print what the comment says. */
USE HealthInsurerScorecard;
GO

-- 1) Row counts.  Expected: dim_year 10 | dim_insurer 36 | insurer_map 36 | insurer_event 6
--                          fact_insurer_year 293 | fact_claims_status_year 32
SELECT 'dim_year' AS tbl, COUNT(*) AS n FROM dbo.dim_year
UNION ALL SELECT 'dim_insurer', COUNT(*) FROM dbo.dim_insurer
UNION ALL SELECT 'insurer_map', COUNT(*) FROM dbo.insurer_map
UNION ALL SELECT 'insurer_event', COUNT(*) FROM dbo.insurer_event
UNION ALL SELECT 'fact_insurer_year', COUNT(*) FROM dbo.fact_insurer_year
UNION ALL SELECT 'fact_claims_status_year', COUNT(*) FROM dbo.fact_claims_status_year;

-- 2) Reconcile to IRDAI's printed Grand Total.  Expected: every row has diff_ok = 1
WITH printed (year_key, nep_printed, claims_printed) AS (
    SELECT * FROM (VALUES
    (2016, 2045657.46, 2090017.72),
    (2017, 2470975.11, 2608858.80),
    (2018, 2787523.53, 2624722.15),
    (2019, 3301089.49, 3002726.16),
    (2020, 3851475.45, 3405791.68),
    (2021, 4340824.50, 4071846.11),
    (2022, 5806527.33, 6336083.53),
    (2023, 7271082.02, 6463137.43),
    (2024, 8639904.88, 7616042.76),
    (2025, 9754547.47, 8484959.83)
    ) v (year_key, nep_printed, claims_printed)
)
SELECT p.year_key,
       SUM(f.nep_lakh)    AS nep_loaded,    p.nep_printed,
       SUM(f.claims_lakh) AS claims_loaded, p.claims_printed,
       CASE WHEN ABS(SUM(f.nep_lakh) - p.nep_printed) < 1
             AND ABS(SUM(f.claims_lakh) - p.claims_printed) < 1 THEN 1 ELSE 0 END AS diff_ok
FROM dbo.fact_insurer_year f
JOIN printed p ON p.year_key = f.year_key
GROUP BY p.year_key, p.nep_printed, p.claims_printed
ORDER BY p.year_key;

-- 3) Our recomputed ICR vs IRDAI's published ICR.  Expected: 0 rows (more than 0.5 point apart)
SELECT insurer_id, year_key, icr_calc, icr_published
FROM dbo.fact_insurer_year
WHERE icr_calc IS NOT NULL AND icr_published IS NOT NULL
  AND ABS(icr_calc - icr_published) > 0.005;

-- 4) Event years flagged.  Expected: 4 rows
SELECT i.short_name, f.year_key, e.event_type
FROM dbo.fact_insurer_year f
JOIN dbo.dim_insurer i ON i.insurer_id = f.insurer_id
LEFT JOIN dbo.insurer_event e
       ON e.impact_year_key = f.year_key
      AND (e.insurer_id = f.insurer_id OR e.related_insurer_id = f.insurer_id)
WHERE f.is_event_year = 1
ORDER BY i.short_name, f.year_key;

-- 5) Industry ICR by year (a first look at the data; FY2025 should be about 0.87)
SELECT y.fy_label, SUM(f.nep_lakh) / 100.0 AS industry_nep_crore,
       SUM(f.claims_lakh) / NULLIF(SUM(f.nep_lakh), 0) AS industry_icr
FROM dbo.fact_insurer_year f
JOIN dbo.dim_year y ON y.year_key = f.year_key
GROUP BY y.year_key, y.fy_label
ORDER BY y.year_key;
