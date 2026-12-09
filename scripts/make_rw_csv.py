# Name: Mugisha Honore
# Student ID: 20251SEN249
# Group: B
# Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
#
# Phase IV: builds the working file data/work/kiva_rw.csv for the staging load.
#   1. keeps only country_code = RW (Rwanda)
#   2. renames two headers: use -> use_text, date -> raw_date (awkward names in Oracle)
#   3. replaces line breaks and tabs inside a field with one space, because the SQL Developer
#      import wizard cannot read them. Nothing else is changed. The raw zip is never touched.
# Usage: python scripts/make_rw_csv.py data/work/kiva_loans.csv data/work/kiva_rw.csv
import re
import sys
import pandas as pd

src, dst = sys.argv[1], sys.argv[2]
d = pd.read_csv(src, dtype=str, keep_default_na=False)
r = d[d["country_code"] == "RW"].rename(columns={"use": "use_text", "date": "raw_date"}).copy()
print(f"Rwanda rows: {len(r):,}")

changed_cells = 0
changed_rows = set()
for col in r.columns:
    cleaned = r[col].str.replace(r"[\r\n\t]+", " ", regex=True)
    diff = cleaned != r[col]
    if diff.any():
        print(f"  {col}: {int(diff.sum())} value(s) with a line break or tab replaced by a space")
        changed_cells += int(diff.sum())
        changed_rows.update(r.index[diff])
        r[col] = cleaned
print(f"Rows changed: {len(changed_rows)}   Values changed: {changed_cells}")

r.to_csv(dst, index=False, encoding="utf-8")
print(f"Written: {dst}")
