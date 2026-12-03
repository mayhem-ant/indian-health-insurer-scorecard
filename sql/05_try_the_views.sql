/* 05_try_the_views.sql - run these one at a time (select the lines, press F5) and read the results.
   Views cannot contain ORDER BY, so the sorting lives here. */
USE HealthInsurerScorecard;
GO

-- Industry per year: premium, ICR, number of insurers reporting
SELECT * FROM dbo.vw_industry_year ORDER BY year_key;

-- Q1: how did premium share move between sectors?
SELECT sector, fy_label, nep_crore, share_pct, change_pts_since_first_year
FROM dbo.vw_q1_sector_share
WHERE year_key IN (2016, 2020, 2025)
ORDER BY sector, year_key;

-- Q2: fastest 5-year premium growth in FY2025.  Look at the flags before trusting a number:
--     small_base_cagr = 1 means the starting premium was under Rs 10 crore, so the % is inflated.
SELECT short_name, sector, nep_crore, cagr_5y_pct, small_base_cagr, is_event_year
FROM dbo.vw_q2_premium_growth
WHERE year_key = 2025 AND cagr_5y_pct IS NOT NULL
ORDER BY cagr_5y_pct DESC;

-- Q2: year-on-year growth for one insurer (change the name)
SELECT fy_label, nep_crore, yoy_growth_pct, is_event_year
FROM dbo.vw_q2_premium_growth
WHERE short_name = N'HDFC ERGO General'
ORDER BY year_key;

-- Q3: highest and lowest ICR in FY2025
SELECT rank_highest_icr, short_name, sector, nep_crore, icr_pct
FROM dbo.vw_q3_icr_rank
WHERE year_key = 2025
ORDER BY rank_highest_icr;

-- Q4a: one insurer's ICR with its 3-year rolling average and spread
SELECT fy_label, icr_pct, icr_avg_3y_pct, icr_sd_3y_pts
FROM dbo.vw_q4_icr_rolling
WHERE short_name = N'Star Health'
ORDER BY year_key;

-- Q4b: stability ranking over the latest 5 years (smaller spread = steadier ICR)
SELECT stability_rank, short_name, sector, icr_avg_pct, icr_sd_pts, icr_min_pct, icr_max_pct, years_in_window
FROM dbo.vw_q4_icr_stability
ORDER BY CASE WHEN stability_rank IS NULL THEN 1 ELSE 0 END, stability_rank;
