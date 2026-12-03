# Run the Indian Health Insurer Scorecard

## Explore the dashboards

Open the [live Market Overview](https://public.tableau.com/app/profile/hemant.yadav4549/viz/IndianHealthInsurerScorecard/MarketOverview) and use the navigation bar to visit Insurer Deep-Dive and Scorecard. To inspect the calculations locally, download the [packaged workbook](tableau/health_insurer_scorecard.twbx) and open it in Tableau Desktop or Tableau Desktop Public Edition. The workbook includes the two data extracts used by the dashboards. To refresh a source on another computer, point its text-file connection at the matching CSV in [reference_exports](tableau/reference_exports/).

## Rebuild the fact tables

Start in the repository folder, beside this file. The three extracted Handbook tables and the curated insurer mappings are included. Use Python 3.10 or later with a version supported by the pinned dependencies. The commands below are for macOS or Linux.

```sh
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
python python/build_load_files.py
```

On Windows PowerShell, use `py -m venv .venv` and `.\.venv\Scripts\Activate.ps1` for the first two commands. The build writes [insurer-year facts](data/fact_insurer_year.csv), [claims-status facts](data/fact_claims_status_year.csv), and the [SQL checks](sql/03_checks.sql). Expect 293 insurer-year rows, 32 claims-status rows, and ten annual totals reconciled to IRDAI.

### Optional Excel extraction

To start from the original workbooks, download Parts II and III of the *Handbook on Indian Insurance Statistics 2024–25*. Supply your local Excel paths below, then rerun the fact-table build. Table 62 provides total health premium and claims. Table 53 supplies claims status for standalone health insurers. [IRDAI handbook catalogue](https://irdai.gov.in/handbook-of-indian-insurance)

```sh
python python/extract_table62.py "/path/to/Part III.xlsx" data/extracted
python python/extract_table53.py "/path/to/Part II.xlsx" data/extracted data/extracted/table62_long.csv
python python/build_load_files.py
```

## Run the SQL analysis

Use SQL Server 2017 or later and a client that understands `GO`, such as SQL Server Management Studio. Use a development instance. Step 1 recreates the project tables in `HealthInsurerScorecard`, and step 2 replaces their contents.

| Order | Script | What to do |
| --- | --- | --- |
| 1 | [Create tables](sql/01_create_tables.sql) | Create the project database, staging tables, dimensions and facts. |
| 2 | [Load data](sql/02_load_data.sql) | Set `@DataDir` to the folder containing the six top-level data CSVs. The SQL Server service must be able to read it. Include the trailing path separator, such as `C:\scorecard\data\` on Windows or `/data/scorecard/` in a Linux container. |
| 3 | [Run checks](sql/03_checks.sql) | Compare the six table counts with the comments. Each annual reconciliation should show `diff_ok = 1`. |
| 4 | [Analysis views](sql/04_analysis_views.sql) | Create the premium, market share, growth, ICR and stability views. |
| 5 | [Example queries](sql/05_try_the_views.sql) | Inspect the results of the analysis views. This step is optional. |
| 6 | [Scoring views](sql/06_scoring_views.sql) | Create the eligibility, component score and ranking views. |
| 7 | [Tableau views](sql/07_tableau_views.sql) | Create the annual and claims-status exports. The scorecard export uses the ranking view from step 6. |

## Rebuild the Tableau data

The [reference exports](tableau/reference_exports/) are ready to open. To generate fresh copies from SQL Server, install Microsoft's ODBC Driver 17 or 18 for SQL Server and run `python -m pip install pyodbc` in the same Python environment. In the [export script](tableau/export_for_tableau.py), set the server and driver to match your instance. The script uses integrated authentication. You can also export each of its three SELECT queries from your SQL client as CSV with column headers.

```sh
python tableau/export_for_tableau.py
```

Look in `tableau/data/` for the fresh CSVs. Expect 293 rows in `insurer_year_wide.csv`, 24 in `scorecard.csv`, and 32 in `claims_status.csv`. At the default weights of 40/30/30, Tata AIG ranks first with 85.7 points. The [Tableau guide](tableau/BUILD_GUIDE.md) walks through building all three dashboards. Its [design previews](tableau/previews/) show the intended layout. The [screenshots](tableau/screenshots/) show the finished workbook.
