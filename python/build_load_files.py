"""Step 2 of the pipeline: turn the extracted Handbook tables into SQL-ready fact files.

Reads  (relative to the repo root, i.e. the folder that holds /data, /python, /sql)
  data/extracted/table62_long.csv            from extract_table62.py
  data/extracted/table62_printed_totals.csv  IRDAI's own printed totals (used for checking)
  data/extracted/table53_standalone_health.csv  from extract_table53.py
  data/insurer_map.csv, dim_insurer.csv, insurer_event.csv   hand-curated, edit these, not the code

Writes
  data/fact_insurer_year.csv        one row per insurer x fiscal year (Total segment)
  data/fact_claims_status_year.csv  one row per stand-alone health insurer x fiscal year
  sql/03_checks.sql                 reconciliation queries with the expected numbers filled in

Run from the repo root:   python python/build_load_files.py
"""
import sys
from pathlib import Path
import pandas as pd

ROOT = Path(__file__).resolve().parent.parent
DATA, SQL = ROOT / "data", ROOT / "sql"
EXT = DATA / "extracted"


def read(path, **kw):
    return pd.read_csv(path, dtype=str, keep_default_na=False, **kw)


def write_csv(df, path, float_format="%.6f"):
    # CRLF line endings + fixed-point numbers + blank for missing: what SQL Server's BULK INSERT expects
    df.to_csv(path, index=False, na_rep="", float_format=float_format, lineterminator="\r\n")


def fail(msg):
    print("FAILED:", msg)
    sys.exit(1)


def year_key(fiscal_year):
    return int(fiscal_year[:2] + fiscal_year[5:7])      # '2015-16' -> 2016


# ------------------------------------------------------------------ curated files
imap = read(DATA / "insurer_map.csv")
dim = read(DATA / "dim_insurer.csv")
events = read(DATA / "insurer_event.csv")

if imap.insurer_raw.duplicated().any():
    fail("duplicate insurer_raw in insurer_map.csv")
missing = set(imap.insurer_id) - set(dim.insurer_id)
if missing:
    fail(f"insurer_map points at ids not in dim_insurer: {missing}")
bad_succ = set(dim.successor_insurer_id[dim.successor_insurer_id != ""]) - set(dim.insurer_id)
if bad_succ:
    fail(f"successor ids not in dim_insurer: {bad_succ}")
print(f"[ok] curated files: {len(dim)} insurers, {len(imap)} raw names mapped, {len(events)} events")

# ------------------------------------------------------------------ Table 62 -> fact_insurer_year
raw = read(EXT / "table62_long.csv")
raw = raw[raw.segment == "total"].copy()
for c in ("nep_lakh", "claims_lakh", "icr_published"):
    raw[c] = pd.to_numeric(raw[c], errors="coerce")

unmapped = sorted(set(raw.insurer_raw) - set(imap.insurer_raw))
if unmapped:
    fail(f"names in Table 62 with no mapping: {unmapped}")
print("[ok] every Table 62 insurer name is mapped")

f = raw.merge(imap[["insurer_raw", "insurer_id"]], on="insurer_raw", how="left")
f["insurer_id"] = f.insurer_id.astype(int)
f["year_key"] = f.fiscal_year.map(year_key)

# Keep a row only if the insurer reported something. All-zero / empty rows are "not reporting".
reported = (f.nep_lakh.fillna(0) != 0) | (f.claims_lakh.fillna(0) != 0)
dropped = f[~reported]
f = f[reported].copy()
print(f"[ok] dropped {len(dropped)} empty/all-zero insurer-years, kept {len(f)}")

# Flag years whose numbers are distorted by a merger / demerger / run-off (see insurer_event.csv)
f["is_event_year"] = 0
for _, e in events.iterrows():
    if e.impact_year_key == "":
        continue
    ids = [int(e.insurer_id)]
    if e.related_insurer_id != "" and e.event_type in ("Merger", "Demerger"):
        ids.append(int(e.related_insurer_id))
    f.loc[f.insurer_id.isin(ids) & (f.year_key == int(e.impact_year_key)), "is_event_year"] = 1

if f.duplicated(["insurer_id", "year_key"]).any():
    fail("two rows for the same insurer and year after mapping")

# Reconcile against IRDAI's printed Grand Total, year by year
tot = read(EXT / "table62_printed_totals.csv")
tot = tot[(tot.insurer_raw == "Grand Total") & (tot.segment == "total")].copy()
tot["year_key"] = tot.fiscal_year.map(year_key)
for c in ("nep_lakh", "claims_lakh"):
    tot[c] = pd.to_numeric(tot[c])
mine = f.groupby("year_key")[["nep_lakh", "claims_lakh"]].sum()
printed = tot.set_index("year_key", verify_integrity=True)[["nep_lakh", "claims_lakh"]]
expected_years = set(read(DATA / "dim_year.csv").year_key.astype(int))
if set(mine.index) != expected_years or set(printed.index) != expected_years or printed.isna().any().any():
    fail("each fiscal year must have insurer facts and a printed Grand Total for premium and claims")
chk = mine.join(printed, rsuffix="_printed")
worst = max((chk.nep_lakh - chk.nep_lakh_printed).abs().max(),
            (chk.claims_lakh - chk.claims_lakh_printed).abs().max())
if worst > 0.5:
    print(chk)
    fail(f"fact totals differ from printed Grand Total by up to {worst:.2f} lakh")
print(f"[ok] fact totals match IRDAI Grand Total in all {len(chk)} years (max diff {worst:.4f} lakh)")

out = f[["insurer_id", "year_key", "nep_lakh", "claims_lakh", "icr_published", "is_event_year"]]
out = out.sort_values(["insurer_id", "year_key"])
write_csv(out, DATA / "fact_insurer_year.csv")
print(f"[ok] wrote data/fact_insurer_year.csv ({len(out)} rows, {int(out.is_event_year.sum())} flagged event years)")

# ------------------------------------------------------------------ Table 53 -> fact_claims_status_year
c = read(EXT / "table53_standalone_health.csv")
c = c[c.is_total_row == "False"].copy()
name_to_id = dict(zip(imap.insurer_raw, imap.insurer_id))
c["insurer_id"] = c.insurer_table62_name.map(name_to_id)
if c.insurer_id.isna().any():
    fail("Table 53 insurer with no match in insurer_map")
c["year_key"] = c.fiscal_year.map(year_key)
count_cols = ["os_start", "intimated", "paid", "repudiated", "closed", "os_end"]
age_cols = ["age_lt_3m", "age_3_6m", "age_6m_1y", "age_1y_to_3y", "age_3y_to_5y", "age_ge_5y"]
for col in count_cols + age_cols:
    c[col] = pd.to_numeric(c[col], errors="coerce")
for col in count_cols:                                   # whole numbers, blank when missing
    c[col] = c[col].round().astype("Int64")
c["insurer_id"] = c.insurer_id.astype(int)
c = c[["insurer_id", "year_key"] + count_cols + age_cols].sort_values(["insurer_id", "year_key"])
write_csv(c, DATA / "fact_claims_status_year.csv", float_format="%.4f")
print(f"[ok] wrote data/fact_claims_status_year.csv ({len(c)} rows)")

# ------------------------------------------------------------------ expected numbers for the SQL check script
exp_rows = ",\n".join(
    f"    ({int(y)}, {r.nep_lakh_printed:.2f}, {r.claims_lakh_printed:.2f})" for y, r in chk.iterrows()
)
n_fact, n_flag = len(out), int(out.is_event_year.sum())
n_claims = len(c)
sql = f"""/* 03_checks.sql - run after 02_load_data.sql.  Every check should print what the comment says. */
USE HealthInsurerScorecard;
GO

-- 1) Row counts.  Expected: dim_year 10 | dim_insurer {len(dim)} | insurer_map {len(imap)} | insurer_event {len(events)}
--                          fact_insurer_year {n_fact} | fact_claims_status_year {n_claims}
SELECT 'dim_year' AS tbl, COUNT(*) AS n FROM dbo.dim_year
UNION ALL SELECT 'dim_insurer', COUNT(*) FROM dbo.dim_insurer
UNION ALL SELECT 'insurer_map', COUNT(*) FROM dbo.insurer_map
UNION ALL SELECT 'insurer_event', COUNT(*) FROM dbo.insurer_event
UNION ALL SELECT 'fact_insurer_year', COUNT(*) FROM dbo.fact_insurer_year
UNION ALL SELECT 'fact_claims_status_year', COUNT(*) FROM dbo.fact_claims_status_year;

-- 2) Reconcile to IRDAI's printed Grand Total.  Expected: every row has diff_ok = 1
WITH printed (year_key, nep_printed, claims_printed) AS (
    SELECT * FROM (VALUES
{exp_rows}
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

-- 4) Event years flagged.  Expected: {n_flag} rows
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
"""
(SQL / "03_checks.sql").write_text(sql, encoding="ascii", newline="\r\n")
print("[ok] wrote sql/03_checks.sql")
