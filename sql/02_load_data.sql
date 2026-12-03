/* ============================================================================
   02_load_data.sql  -  loads the six CSV files from /data into the tables
   created by 01_create_tables.sql.   Safe to re-run: it reloads everything.

   BEFORE YOU RUN
   1) Put the /data folder somewhere SQL Server can read, e.g. C:\scorecard\data\
   2) Edit @DataDir below.  Include the trailing path separator (backslash on Windows, slash on Linux).
   3) Needs SQL Server 2017+ (BULK INSERT ... FORMAT = 'CSV').
   If you get "Operating system error code 5 (Access is denied)", the SQL Server
   service account cannot read that folder: move the files to a folder every user can
   read, e.g. C:\Users\Public\scorecard\data\ .
   (If SQL Server runs in Docker or on another machine, the path must exist THERE.)
   ============================================================================ */

USE HealthInsurerScorecard;
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @DataDir NVARCHAR(260) = N'C:\scorecard\data\';      -- <<< EDIT THIS
DECLARE @tbl SYSNAME, @fname NVARCHAR(100), @sql NVARCHAR(MAX);

BEGIN TRY

    /* ---- A. CSV files -> staging tables (all text) ---- */
    DECLARE c CURSOR LOCAL FAST_FORWARD FOR
        SELECT tbl, fname
        FROM (VALUES
            (N'stg.dim_year',                N'dim_year.csv'),
            (N'stg.dim_insurer',             N'dim_insurer.csv'),
            (N'stg.insurer_map',             N'insurer_map.csv'),
            (N'stg.insurer_event',           N'insurer_event.csv'),
            (N'stg.fact_insurer_year',       N'fact_insurer_year.csv'),
            (N'stg.fact_claims_status_year', N'fact_claims_status_year.csv')
        ) AS f (tbl, fname);

    OPEN c;
    FETCH NEXT FROM c INTO @tbl, @fname;
    WHILE @@FETCH_STATUS = 0
    BEGIN
        SET @sql = N'TRUNCATE TABLE ' + @tbl + N'; '
                 + N'BULK INSERT ' + @tbl + N' FROM ''' + @DataDir + @fname + N''' '
                 + N'WITH (FORMAT = ''CSV'', FIRSTROW = 2, FIELDQUOTE = ''"'', ROWTERMINATOR = ''0x0d0a'', KEEPNULLS, TABLOCK);';
        EXEC sys.sp_executesql @sql;
        PRINT 'Loaded into staging: ' + @fname;
        FETCH NEXT FROM c INTO @tbl, @fname;
    END
    CLOSE c;
    DEALLOCATE c;

    /* ---- B. staging -> real tables, converting text to proper types ----
       Required columns use CAST (a bad value fails loudly).
       Optional columns use NULLIF(x, '') first: TRY_CAST of an empty string gives 0, not NULL. */
    BEGIN TRANSACTION;

    DELETE FROM dbo.fact_claims_status_year;
    DELETE FROM dbo.fact_insurer_year;
    DELETE FROM dbo.insurer_event;
    DELETE FROM dbo.insurer_map;
    DELETE FROM dbo.dim_insurer;
    DELETE FROM dbo.dim_year;

    INSERT INTO dbo.dim_year (year_key, fiscal_year, fy_label, fy_start_date, fy_end_date)
    SELECT CAST(year_key AS INT), fiscal_year, fy_label,
           CAST(fy_start_date AS DATE), CAST(fy_end_date AS DATE)
    FROM stg.dim_year;

    INSERT INTO dbo.dim_insurer (insurer_id, insurer_name, short_name, former_name, sector,
                                 status, successor_insurer_id, note)
    SELECT CAST(insurer_id AS INT), insurer_name, short_name, NULLIF(former_name, N''), sector,
           status, TRY_CAST(NULLIF(successor_insurer_id, N'') AS INT), NULLIF(note, N'')
    FROM stg.dim_insurer;

    INSERT INTO dbo.insurer_map (insurer_raw, insurer_id, footnote_marker)
    SELECT insurer_raw, CAST(insurer_id AS INT), NULLIF(footnote_marker, N'')
    FROM stg.insurer_map;

    INSERT INTO dbo.insurer_event (event_id, insurer_id, related_insurer_id, event_type,
                                   effective_date, impact_year_key, description)
    SELECT CAST(event_id AS INT), CAST(insurer_id AS INT),
           TRY_CAST(NULLIF(related_insurer_id, N'') AS INT), event_type,
           TRY_CAST(NULLIF(effective_date, N'') AS DATE),
           TRY_CAST(NULLIF(impact_year_key, N'') AS INT), description
    FROM stg.insurer_event;

    INSERT INTO dbo.fact_insurer_year (insurer_id, year_key, nep_lakh, claims_lakh, icr_published, is_event_year)
    SELECT CAST(insurer_id AS INT), CAST(year_key AS INT),
           TRY_CAST(NULLIF(nep_lakh, N'') AS DECIMAL(20,6)),
           TRY_CAST(NULLIF(claims_lakh, N'') AS DECIMAL(20,6)),
           TRY_CAST(NULLIF(icr_published, N'') AS DECIMAL(12,6)),
           CAST(is_event_year AS BIT)
    FROM stg.fact_insurer_year;

    INSERT INTO dbo.fact_claims_status_year
           (insurer_id, year_key, os_start, intimated, paid, repudiated, closed, os_end,
            age_lt_3m, age_3_6m, age_6m_1y, age_1y_to_3y, age_3y_to_5y, age_ge_5y)
    SELECT CAST(insurer_id AS INT), CAST(year_key AS INT),
           TRY_CAST(NULLIF(os_start, N'') AS BIGINT),   TRY_CAST(NULLIF(intimated, N'') AS BIGINT),
           TRY_CAST(NULLIF(paid, N'') AS BIGINT),       TRY_CAST(NULLIF(repudiated, N'') AS BIGINT),
           TRY_CAST(NULLIF(closed, N'') AS BIGINT),     TRY_CAST(NULLIF(os_end, N'') AS BIGINT),
           TRY_CAST(NULLIF(age_lt_3m, N'') AS DECIMAL(9,4)),
           TRY_CAST(NULLIF(age_3_6m, N'') AS DECIMAL(9,4)),
           TRY_CAST(NULLIF(age_6m_1y, N'') AS DECIMAL(9,4)),
           TRY_CAST(NULLIF(age_1y_to_3y, N'') AS DECIMAL(9,4)),
           TRY_CAST(NULLIF(age_3y_to_5y, N'') AS DECIMAL(9,4)),
           TRY_CAST(NULLIF(age_ge_5y, N'') AS DECIMAL(9,4))
    FROM stg.fact_claims_status_year;

    COMMIT TRANSACTION;
    PRINT 'Load finished. Now run 03_checks.sql.';

END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'LOAD FAILED: ' + ERROR_MESSAGE();
    THROW;
END CATCH;
