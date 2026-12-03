/* ============================================================================
   01_create_tables.sql  -  Health Insurer Scorecard
   Needs SQL Server 2017 or newer.  Run in SSMS.  Safe to re-run: it drops and
   recreates the tables (not the database), so it also wipes loaded data.

   Star schema
       dim_year ----\
                     >---- fact_insurer_year        (Table 62: premium, claims, ICR)
       dim_insurer --/\
                      \--- fact_claims_status_year   (Table 53: stand-alone health insurers only)
       dim_insurer ----- insurer_event               (renames, mergers, demergers)
       dim_insurer ----- insurer_map                 (raw Handbook name -> insurer_id)

   Units: money is in Rs LAKH (1 crore = 100 lakh).  ICR is a fraction (0.87 = 87%).
   year_key is the year the fiscal year ENDS: 2016 = FY2015-16 (Apr 2015 - Mar 2016).
   ============================================================================ */

IF DB_ID(N'HealthInsurerScorecard') IS NULL
    CREATE DATABASE HealthInsurerScorecard;
GO

USE HealthInsurerScorecard;
GO

IF SCHEMA_ID(N'stg') IS NULL
    EXEC (N'CREATE SCHEMA stg');
GO

/* ---------- drop old objects, children first ---------- */
DROP TABLE IF EXISTS dbo.fact_claims_status_year;
DROP TABLE IF EXISTS dbo.fact_insurer_year;
DROP TABLE IF EXISTS dbo.insurer_event;
DROP TABLE IF EXISTS dbo.insurer_map;
DROP TABLE IF EXISTS dbo.dim_insurer;
DROP TABLE IF EXISTS dbo.dim_year;
DROP TABLE IF EXISTS stg.dim_year;
DROP TABLE IF EXISTS stg.dim_insurer;
DROP TABLE IF EXISTS stg.insurer_map;
DROP TABLE IF EXISTS stg.insurer_event;
DROP TABLE IF EXISTS stg.fact_insurer_year;
DROP TABLE IF EXISTS stg.fact_claims_status_year;
GO

/* ---------- dimensions ---------- */
CREATE TABLE dbo.dim_year (
    year_key       INT          NOT NULL,           -- 2016 = FY2015-16
    fiscal_year    CHAR(7)      NOT NULL,           -- '2015-16' as printed in the Handbook
    fy_label       VARCHAR(10)  NOT NULL,           -- 'FY2016' for charts
    fy_start_date  DATE         NOT NULL,
    fy_end_date    DATE         NOT NULL,
    CONSTRAINT PK_dim_year PRIMARY KEY (year_key),
    CONSTRAINT UQ_dim_year_fiscal_year UNIQUE (fiscal_year)
);

CREATE TABLE dbo.dim_insurer (
    insurer_id            INT           NOT NULL,
    insurer_name          NVARCHAR(120) NOT NULL,   -- clean full name
    short_name            NVARCHAR(40)  NOT NULL,   -- use this in charts and slicers
    former_name           NVARCHAR(120) NULL,       -- e.g. Zuno was Edelweiss
    sector                NVARCHAR(20)  NOT NULL,
    status                NVARCHAR(20)  NOT NULL,   -- Active / Merged / Demerged / Run-off
    successor_insurer_id  INT           NULL,       -- who took over the business, if any
    note                  NVARCHAR(500) NULL,
    CONSTRAINT PK_dim_insurer PRIMARY KEY (insurer_id),
    CONSTRAINT UQ_dim_insurer_name UNIQUE (insurer_name),
    CONSTRAINT UQ_dim_insurer_short UNIQUE (short_name),
    CONSTRAINT CK_dim_insurer_sector CHECK (sector IN (N'Public', N'Private', N'Standalone Health')),
    CONSTRAINT CK_dim_insurer_status CHECK (status IN (N'Active', N'Merged', N'Demerged', N'Run-off')),
    CONSTRAINT FK_dim_insurer_successor FOREIGN KEY (successor_insurer_id)
        REFERENCES dbo.dim_insurer (insurer_id)
);

/* ---------- mapping and events (the "cleaning story") ---------- */
CREATE TABLE dbo.insurer_map (
    insurer_raw      NVARCHAR(150) NOT NULL,        -- name exactly as printed in the Handbook
    insurer_id       INT           NOT NULL,
    footnote_marker  NVARCHAR(5)   NULL,            -- ^ ^^ # * @ $ as printed
    CONSTRAINT PK_insurer_map PRIMARY KEY (insurer_raw),
    CONSTRAINT FK_insurer_map_insurer FOREIGN KEY (insurer_id) REFERENCES dbo.dim_insurer (insurer_id)
);

CREATE TABLE dbo.insurer_event (
    event_id            INT           NOT NULL,
    insurer_id          INT           NOT NULL,
    related_insurer_id  INT           NULL,
    event_type          NVARCHAR(20)  NOT NULL,
    effective_date      DATE          NULL,
    impact_year_key     INT           NULL,         -- first fiscal year whose numbers are visibly affected
    description         NVARCHAR(600) NOT NULL,
    CONSTRAINT PK_insurer_event PRIMARY KEY (event_id),
    CONSTRAINT FK_event_insurer FOREIGN KEY (insurer_id) REFERENCES dbo.dim_insurer (insurer_id),
    CONSTRAINT FK_event_related FOREIGN KEY (related_insurer_id) REFERENCES dbo.dim_insurer (insurer_id),
    CONSTRAINT FK_event_year FOREIGN KEY (impact_year_key) REFERENCES dbo.dim_year (year_key),
    CONSTRAINT CK_event_type CHECK (event_type IN (N'Rename', N'Merger', N'Demerger', N'RunOff'))
);

/* ---------- facts ---------- */
CREATE TABLE dbo.fact_insurer_year (
    insurer_id     INT            NOT NULL,
    year_key       INT            NOT NULL,
    nep_lakh       DECIMAL(20,6)  NULL,             -- net earned premium, Rs lakh
    claims_lakh    DECIMAL(20,6)  NULL,             -- net claims incurred, Rs lakh
    icr_published  DECIMAL(12,6)  NULL,             -- ICR as printed by IRDAI (fraction)
    is_event_year  BIT            NOT NULL CONSTRAINT DF_fiy_event DEFAULT 0,  -- 1 = merger/demerger distorts this year
    icr_calc       AS (claims_lakh / NULLIF(nep_lakh, 0)),                     -- our own recomputed ICR
    CONSTRAINT PK_fact_insurer_year PRIMARY KEY (insurer_id, year_key),
    CONSTRAINT FK_fiy_insurer FOREIGN KEY (insurer_id) REFERENCES dbo.dim_insurer (insurer_id),
    CONSTRAINT FK_fiy_year FOREIGN KEY (year_key) REFERENCES dbo.dim_year (year_key)
);

CREATE TABLE dbo.fact_claims_status_year (
    insurer_id      INT           NOT NULL,
    year_key        INT           NOT NULL,
    os_start        BIGINT        NULL,             -- claims pending at start of year
    intimated       BIGINT        NULL,             -- claims received in the year
    paid            BIGINT        NULL,
    repudiated      BIGINT        NULL,             -- rejected
    closed          BIGINT        NULL,             -- not reported by stand-alone health insurers
    os_end          BIGINT        NULL,             -- claims pending at end of year
    age_lt_3m       DECIMAL(9,4)  NULL,             -- % of paid claims settled in < 3 months
    age_3_6m        DECIMAL(9,4)  NULL,
    age_6m_1y       DECIMAL(9,4)  NULL,
    age_1y_to_3y    DECIMAL(9,4)  NULL,             -- for stand-alone health insurers: 1 to < 2 years
    age_3y_to_5y    DECIMAL(9,4)  NULL,             -- for stand-alone health insurers: beyond 2 years
    age_ge_5y       DECIMAL(9,4)  NULL,
    repudiation_share AS (CAST(repudiated AS FLOAT) / NULLIF(CAST(paid AS FLOAT) + repudiated, 0)),
    CONSTRAINT PK_fact_claims_status PRIMARY KEY (insurer_id, year_key),
    CONSTRAINT FK_fcs_insurer FOREIGN KEY (insurer_id) REFERENCES dbo.dim_insurer (insurer_id),
    CONSTRAINT FK_fcs_year FOREIGN KEY (year_key) REFERENCES dbo.dim_year (year_key)
);
GO

/* ---------- staging: raw text copies of the CSV files ----------
   Column ORDER must match the CSV headers exactly (BULK INSERT maps by position).
   Everything is text here; 02_load_data.sql converts it to proper types. */
CREATE TABLE stg.dim_year (
    year_key NVARCHAR(600), fiscal_year NVARCHAR(600), fy_label NVARCHAR(600),
    fy_start_date NVARCHAR(600), fy_end_date NVARCHAR(600)
);
CREATE TABLE stg.dim_insurer (
    insurer_id NVARCHAR(600), insurer_name NVARCHAR(600), short_name NVARCHAR(600), former_name NVARCHAR(600),
    sector NVARCHAR(600), status NVARCHAR(600), successor_insurer_id NVARCHAR(600), note NVARCHAR(600)
);
CREATE TABLE stg.insurer_map (
    insurer_raw NVARCHAR(600), insurer_id NVARCHAR(600), footnote_marker NVARCHAR(600)
);
CREATE TABLE stg.insurer_event (
    event_id NVARCHAR(600), insurer_id NVARCHAR(600), related_insurer_id NVARCHAR(600), event_type NVARCHAR(600),
    effective_date NVARCHAR(600), impact_year_key NVARCHAR(600), description NVARCHAR(600)
);
CREATE TABLE stg.fact_insurer_year (
    insurer_id NVARCHAR(600), year_key NVARCHAR(600), nep_lakh NVARCHAR(600), claims_lakh NVARCHAR(600),
    icr_published NVARCHAR(600), is_event_year NVARCHAR(600)
);
CREATE TABLE stg.fact_claims_status_year (
    insurer_id NVARCHAR(600), year_key NVARCHAR(600), os_start NVARCHAR(600), intimated NVARCHAR(600),
    paid NVARCHAR(600), repudiated NVARCHAR(600), closed NVARCHAR(600), os_end NVARCHAR(600),
    age_lt_3m NVARCHAR(600), age_3_6m NVARCHAR(600), age_6m_1y NVARCHAR(600),
    age_1y_to_3y NVARCHAR(600), age_3y_to_5y NVARCHAR(600), age_ge_5y NVARCHAR(600)
);
GO

PRINT 'Tables created. Next: run 02_load_data.sql.';
