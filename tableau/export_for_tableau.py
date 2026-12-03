"""Export the Tableau-ready views from SQL Server to CSV.

Why: Tableau Public can read files but cannot connect to SQL Server.
Needs:  pip install pyodbc pandas      and the "ODBC Driver 17 (or 18) for SQL Server" from Microsoft.
Run from the repo root, after running sql/01 to sql/07:   python tableau/export_for_tableau.py

Edit SERVER and DRIVER below if your setup differs (SQL Server Express is usually  .\\SQLEXPRESS  ).
Prefer clicking? Same result in SSMS: run  SELECT * FROM dbo.<view>  , right-click the result grid,
"Save Results As...", CSV. Use the file names in EXPORTS. Include the column headers.
"""
from pathlib import Path
import pandas as pd
import pyodbc

SERVER = "localhost"
DATABASE = "HealthInsurerScorecard"
DRIVER = "ODBC Driver 17 for SQL Server"          # or "ODBC Driver 18 for SQL Server"
OUT_DIR = Path(__file__).resolve().parent / "data"

EXPORTS = {
    "insurer_year_wide.csv": "SELECT * FROM dbo.vw_tableau_insurer_year ORDER BY insurer_id, year_key",
    "scorecard.csv":         "SELECT * FROM dbo.vw_q6_scorecard ORDER BY overall_rank",
    "claims_status.csv":     "SELECT * FROM dbo.vw_tableau_claims_status ORDER BY insurer_id, year_key",
}

conn_str = (f"DRIVER={{{DRIVER}}};SERVER={SERVER};DATABASE={DATABASE};"
            "Trusted_Connection=yes;TrustServerCertificate=yes;")

OUT_DIR.mkdir(exist_ok=True)
with pyodbc.connect(conn_str) as conn:
    for name, query in EXPORTS.items():
        df = pd.read_sql(query, conn, coerce_float=True)      # DECIMAL -> float so Tableau reads numbers
        df = df.round(6)
        df.to_csv(OUT_DIR / name, index=False)
        print(f"wrote {name}: {len(df)} rows, {len(df.columns)} columns")

print("Done. Connect Tableau to the three CSV files in tableau/data/.")
print("Compare with tableau/reference_exports/: row counts should be 293, 24 and 32.")
