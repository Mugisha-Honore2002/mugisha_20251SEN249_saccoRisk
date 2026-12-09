# Name: Mugisha Honore
# Student ID: 20251SEN249
# Group: B
# Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
#
# Phase IV: READ-ONLY. Finds rows of the Rwanda CSV that can confuse the SQL Developer import
# (double quotes, line breaks or tabs inside a field) and prints the failing area.
# Usage: python scripts/find_bad_rows.py data/work/kiva_rw.csv 1848
import csv, sys

path = sys.argv[1]
target = int(sys.argv[2]) if len(sys.argv) > 2 else 1848

with open(path, newline="", encoding="utf-8") as f:
    rows = list(csv.reader(f))
header, data = rows[0], rows[1:]
print(f"Header columns: {len(header)}   Data rows: {len(data):,}")

bad_cols = [(i + 1, len(r)) for i, r in enumerate(data) if len(r) != len(header)]
print(f"Rows with a wrong number of columns: {len(bad_cols)}")

quote = [i + 1 for i, r in enumerate(data) if any('"' in c for c in r)]
newline = [i + 1 for i, r in enumerate(data) if any(("\n" in c) or ("\r" in c) for c in r)]
tab = [i + 1 for i, r in enumerate(data) if any("\t" in c for c in r)]
print(f"Rows with a double quote inside a field: {len(quote)}  first: {quote[:10]}")
print(f"Rows with a line break inside a field:   {len(newline)}  first: {newline[:10]}")
print(f"Rows with a tab inside a field:          {len(tab)}  first: {tab[:10]}")

print(f"\nData rows {target - 2} to {target + 1} (row numbers count the first data row as 1):")
for n in range(target - 2, target + 2):
    if 1 <= n <= len(data):
        r = data[n - 1]
        print(f"--- row {n}: id={r[0]}")
        print("use_text =", repr(r[5]))
