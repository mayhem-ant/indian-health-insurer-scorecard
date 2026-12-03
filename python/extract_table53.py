"""Extract Table 53 (Status of Claims) for STAND-ALONE HEALTH INSURERS only
from IRDAI Handbook 2024-25 'Part II.xlsx' (sheet "53"), FY2020-21..FY2024-25.

Why only stand-alone health insurers: Table 53 covers general + health insurers
across ALL lines of business, so for general insurers the numbers are mostly
non-health. Stand-alone health insurers sell only health, so their rows are clean.

Usage: python extract_table53.py "<Part II.xlsx>" <out_dir> [table62_long.csv]
Counts are numbers of claims; age columns are % of claims paid.
"""
import sys, os
import pandas as pd
from openpyxl import load_workbook

BLOCK, FIRST = 12, 2
COLS = ["os_start", "intimated", "paid", "repudiated", "closed", "os_end",
        "age_lt_3m", "age_3_6m", "age_6m_1y", "age_1y_to_3y", "age_3y_to_5y", "age_ge_5y"]
# Table 53 name -> name used in Table 62 (so the two tables join)
NAME_MAP = {
    "Aditya Birla Health insurance Co. Ltd.": "Aditya Birla Health insurance Co. Ltd.",
    "Care Health Insurance Ltd.": "Care Health Insurance Ltd.",
    "Galaxy Health Insurance Co. Ltd.": "Galaxy Health Insurance Co Ltd.",
    "ManipalCigna Health Insurance Co. Ltd.": "ManipalCigna Health Insurance Co. Ltd.",
    "Narayana Health Insurance Co. Ltd.": "Narayana Health Insurance Ltd.",
    "Niva Bupa Health Insurance Co. Ltd.": "Niva Bupa Health Insurance Co. Ltd.",
    "Reliance Health Insurance Ltd.": "Reliance Health Insurance Ltd.@",
    "Star Health and Allied Insurance Co. Ltd.": "Star Health & Allied  Insurance Co. Ltd.",
}

def num(v):
    return pd.to_numeric(v, errors="coerce")   # '--' and '' become NaN

def parse(path):
    rows = list(load_workbook(path, read_only=True, data_only=True)["53"].iter_rows(values_only=True))
    years = [(c, rows[1][c]) for c in range(FIRST, len(rows[1])) if rows[1][c]]
    recs, on = [], False
    for r in rows:
        nm = r[1]
        if nm == "Stand-alone Health Insurers": on = True; continue
        if not on or not nm: continue
        nm = " ".join(str(nm).split())
        is_total = nm.endswith("Total")
        for c0, fy in years:
            vals = [num(r[c0 + j]) for j in range(BLOCK)]
            if all(pd.isna(v) for v in vals[:6]): continue      # insurer not yet reporting
            rec = dict(fiscal_year=fy, insurer_raw=nm, is_total_row=is_total)
            rec.update(dict(zip(COLS, vals)))
            recs.append(rec)
        if is_total: break
    return pd.DataFrame(recs)

def normalise_age(d):
    """FY2023-24 age columns are claim COUNTS (they sum to claims paid); other years
    are PERCENTAGES (sum to 100). Convert everything to percent of claims paid."""
    ac = [c for c in COLS if c.startswith("age_")]
    d["age_unit_raw"] = "percent"
    ssum = d[ac].sum(axis=1)
    is_count = d.age_lt_3m.notna() & ((ssum - d.paid).abs() <= 1) & ((ssum - 100).abs() > 1)
    d.loc[is_count, ac] = d.loc[is_count, ac].div(d.loc[is_count, "paid"], axis=0) * 100
    d.loc[is_count, "age_unit_raw"] = "count (converted to percent)"
    d.loc[d.age_lt_3m.isna(), "age_unit_raw"] = None
    return d

def derive(df):
    d = normalise_age(df.copy())
    d["insurer_table62_name"] = d.insurer_raw.map(NAME_MAP)
    d["claims_decided"] = d.paid + d.repudiated
    d["repudiation_share"] = d.repudiated / d.claims_decided
    return d

def validate(df):
    ins, tot = df[~df.is_total_row], df[df.is_total_row]
    # 1) roll-forward identity: start + intimated - paid - repudiated - closed = end
    x = ins.assign(rf=ins.os_start.fillna(0) + ins.intimated - ins.paid - ins.repudiated
                   - ins.closed.fillna(0) - ins.os_end)
    bad = x[x.rf.abs() > 1]
    print(f"[1] roll-forward identity off by >1 claim: {len(bad)} of {len(x)} insurer-years"
          " (IRDAI's own footnote says it need not hold exactly)")
    if len(bad): print(bad[["fiscal_year", "insurer_raw", "rf"]].to_string(index=False))
    # 2) insurers sum to the printed total
    s = ins.groupby("fiscal_year")[["intimated", "paid", "repudiated"]].sum()
    t = tot.set_index("fiscal_year")[["intimated", "paid", "repudiated"]]
    print("[2] insurer rows vs printed total, max abs diff (claims):",
          (s - t).abs().max().to_dict())
    # 3) age % sums to ~100
    a = ins.dropna(subset=["age_lt_3m"]).copy()
    a["age_sum"] = a[[c for c in COLS if c.startswith("age_")]].sum(axis=1)
    off = a[(a.age_sum - 100).abs() > 1]
    print(f"[3] age-% rows not summing to 100: {len(off)} of {len(a)}")
    # 4) opening balance = previous year's closing
    p = ins.sort_values(["insurer_raw", "fiscal_year"]).copy()
    p["prev_end"] = p.groupby("insurer_raw").os_end.shift()
    g = p[p.prev_end.notna() & p.os_start.notna() & ((p.os_start - p.prev_end).abs() > 1)]
    print(f"[4] opening != prior-year closing: {len(g)} insurer-years")
    if len(g): print(g[["fiscal_year", "insurer_raw", "os_start", "prev_end"]].to_string(index=False))
    return bad

if __name__ == "__main__":
    path, out = sys.argv[1], sys.argv[2]
    os.makedirs(out, exist_ok=True)
    df = derive(parse(path)); validate(df)
    if len(sys.argv) > 3:
        names = set(pd.read_csv(sys.argv[3]).insurer_raw.unique())
        miss = df[~df.is_total_row & ~df.insurer_table62_name.isin(names)].insurer_raw.unique()
        print("[5] names not found in Table 62 file:", list(miss) or "none")
    df.to_csv(f"{out}/table53_standalone_health.csv", index=False)
    print("rows:", len(df), "| insurers:", df[~df.is_total_row].insurer_raw.nunique())
