# Name: Mugisha Honore
# Student ID: 20251SEN249
# Group: B
# Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
#
# Phase II: READ-ONLY checks behind the design assumptions in docs/design/normalization.md.
# Usage: python scripts/verify_assumptions.py data/work/kiva_loans.csv
import sys
import pandas as pd

d = pd.read_csv(sys.argv[1], dtype=str, keep_default_na=False, na_values=[""])
d = d[d["country_code"] == "RW"]
print(f"Rwanda rows: {len(d):,}\n")

# 1. Does each activity belong to exactly one sector? (needed for activity -> sector in 3NF)
n = d.groupby("activity")["sector"].nunique()
print(f"1. Activities with more than one sector: {(n > 1).sum()} of {len(n)}")
if (n > 1).any():
    print(n[n > 1].to_string())

# 2. Is `date` just the date part of posted_time? (if yes, it is dropped as redundant)
same = (d["date"] == d["posted_time"].str[:10]).sum()
print(f"2. date equals date part of posted_time: {same:,} of {len(d):,} rows")

# 3. Currency values
print("3. Currency values:\n", d["currency"].value_counts(dropna=False).to_string())

# 4. Borrower entries (rows of LOAN_BORROWER / MEMBER to create)
b = d["borrower_genders"].dropna().str.split(",").map(len)
print(f"4. Loans with a gender list: {len(b):,}; total borrower entries: {int(b.sum()):,}; loans with none: {d['borrower_genders'].isna().sum()}")
g = d["borrower_genders"].dropna().str.split(",").explode().str.strip().str.lower()
print("   gender values:\n", g.value_counts().to_string())

# 5. Tags (rows of TAG / LOAN_TAG to create)
t = d["tags"].dropna().str.split(",").explode().str.strip()
print(f"5. Distinct tags: {t.nunique():,}; LOAN_TAG rows: {len(t):,}")

# 6. Branches (partner ids)
print(f"6. Distinct partner_id: {d['partner_id'].nunique()}; missing: {d['partner_id'].isna().sum()}")
print("   loans per partner (top 5):\n", d["partner_id"].value_counts().head(5).to_string())

# 7. Term range per repayment interval (to set LOAN_PRODUCT limits)
d["term"] = pd.to_numeric(d["term_in_months"], errors="coerce")
d["amt"] = pd.to_numeric(d["loan_amount"], errors="coerce")
print("7. term_in_months / loan_amount by repayment_interval:")
print(d.groupby("repayment_interval").agg(loans=("term", "size"), term_min=("term", "min"), term_max=("term", "max"),
                                         amt_min=("amt", "min"), amt_max=("amt", "max")).to_string())
