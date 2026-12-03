"""Extract Table 62 (Health insurance: NEP, claims incurred, ICR) from IRDAI
Handbook 2024-25 'Part III.xlsx' into a long-format CSV, and validate it.

Usage: python extract_table62.py "<path to Part III.xlsx>" <out_dir>
Amounts are in Rs lakh; icr_published is a fraction (0.85 = 85%).
"""
import sys, os
import pandas as pd
from openpyxl import load_workbook

SEGMENTS = ["govt_sponsored", "group", "family_floater", "individual_other", "total"]
BLOCK = 15          # 5 segments x 3 metrics per fiscal year
FIRST_COL = 2       # column C

def load(path):
    ws = load_workbook(path, read_only=True, data_only=True)["62"]
    return list(ws.iter_rows(values_only=True))

def parse(rows):
    year_row, seg_row = rows[2], rows[3]
    years = [(c, year_row[c]) for c in range(FIRST_COL, len(year_row)) if year_row[c]]
    sector, out, checks, footnotes = None, [], [], []
    for r in rows[5:]:
        name, sno = r[1], r[0]
        if name is None and isinstance(sno, str):
            footnotes.append(sno.strip()); continue
        if name is None: continue
        name = str(name).strip()
        if name.endswith("Insurers") and sno is None and all(v in (None, 0, "") for v in r[2:]):
            sector = name; continue
        is_total = name.endswith("Total")
        for c0, fy in years:
            for k, seg in enumerate(SEGMENTS):
                nep, clm, icr = r[c0 + 3*k: c0 + 3*k + 3]
                if all(v in (None, "") for v in (nep, clm, icr)): continue
                rec = dict(fiscal_year=fy, sector=sector, insurer_raw=name, segment=seg,
                           segment_label_raw=str(seg_row[c0 + 3*k]).strip(),
                           nep_lakh=nep, claims_lakh=clm, icr_published=icr)
                (checks if is_total else out).append(rec)
    return pd.DataFrame(out), pd.DataFrame(checks), footnotes

def validate(fact, tot):
    num = lambda s: pd.to_numeric(s, errors="coerce")
    for c in ("nep_lakh", "claims_lakh", "icr_published"):
        fact[c] = num(fact[c]); tot[c] = num(tot[c])
    t = fact[fact.segment == "total"].copy()
    # 1) recomputed ICR vs published
    t["icr_calc"] = t.claims_lakh / t.nep_lakh
    bad = t[(t.nep_lakh > 0) & ((t.icr_calc - t.icr_published).abs() > 0.005)]
    print(f"[1] ICR recompute mismatches (>0.5pt): {len(bad)} of {len(t)}")
    # 2) insurer rows sum to sector total / grand total
    tt = tot[tot.segment == "total"]
    s = t.groupby(["fiscal_year", "sector"])[["nep_lakh", "claims_lakh"]].sum().reset_index()
    tt = tt.assign(sector=tt.insurer_raw.str.replace(" Total", "", regex=False))
    m = s.merge(tt[["fiscal_year", "sector", "nep_lakh", "claims_lakh"]],
                on=["fiscal_year", "sector"], suffixes=("", "_printed"))
    m["nep_diff"] = (m.nep_lakh - m.nep_lakh_printed).abs()
    m["clm_diff"] = (m.claims_lakh - m.claims_lakh_printed).abs()
    print(f"[2] sector-total rows checked: {len(m)}; "
          f"max |NEP diff|={m.nep_diff.max():.2f}, max |claims diff|={m.clm_diff.max():.2f} (Rs lakh)")
    print(m[(m.nep_diff > 1) | (m.clm_diff > 1)].to_string(index=False) or "    all within Rs 1 lakh")
    # 3) sector totals sum to Grand Total
    g = tot[(tot.insurer_raw == "Grand Total") & (tot.segment == "total")].set_index("fiscal_year")
    sec = tt[tt.insurer_raw != "Grand Total"].groupby("fiscal_year")[["nep_lakh", "claims_lakh"]].sum()
    d = (sec - g[["nep_lakh", "claims_lakh"]]).abs().max()
    print(f"[3] sector totals vs Grand Total, max diff (Rs lakh): NEP={d.nep_lakh:.2f}, claims={d.claims_lakh:.2f}")
    return t, bad, m

if __name__ == "__main__":
    path, out = sys.argv[1], sys.argv[2]
    os.makedirs(out, exist_ok=True)
    fact, tot, notes = parse(load(path))
    t, bad, m = validate(fact, tot)
    fact.to_csv(f"{out}/table62_long.csv", index=False)
    tot.to_csv(f"{out}/table62_printed_totals.csv", index=False)
    bad.to_csv(f"{out}/table62_icr_mismatches.csv", index=False)
    print("rows:", len(fact), "| insurers:", fact.insurer_raw.nunique(),
          "| years:", sorted(fact.fiscal_year.unique()))
    print("footnotes:"); [print("  ", n) for n in notes]
