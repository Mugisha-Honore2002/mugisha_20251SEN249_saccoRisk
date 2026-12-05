# Name: Mugisha Honore
# Student ID: 20251SEN249
# Group: B
# Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
#
# Phase II, Task 2: READ-ONLY quality profile of the raw Kiva file.
# It never writes to the raw file. Paste the printed counts into data/dataset_card.md.
#
# Usage:  python scripts/profile_kiva.py data/raw/kiva_loans.csv [RW]
#   2nd argument (optional) = country_code to profile a subset (for example RW).
import sys
import pandas as pd

path = sys.argv[1]
cc = sys.argv[2] if len(sys.argv) > 2 else None

# dtype=str so nothing is silently converted: we want to COUNT text-stored problems.
df = pd.read_csv(path, dtype=str, keep_default_na=False, na_values=[""])
print(f"File: {path}")
print(f"Total rows: {len(df):,}   Columns: {len(df.columns)}")
if cc:
    if "country_code" not in df.columns:
        sys.exit("No country_code column in this file.")
    df = df[df["country_code"] == cc]
    print(f"Subset country_code == {cc}: {len(df):,} rows")

print("\n== Columns: missing values ==")
miss = df.isna().sum()
for col in df.columns:
    print(f"{col:22s} missing={miss[col]:>8,}  ({miss[col]/max(len(df),1):.1%})")

print("\n== Duplicates ==")
print(f"Fully duplicate rows: {df.duplicated().sum():,}")
if "id" in df.columns:
    print(f"Duplicate loan id values: {df['id'].duplicated().sum():,}")

print("\n== Numbers stored as text (cannot convert) ==")
for col in ["id", "funded_amount", "loan_amount", "partner_id", "term_in_months", "lender_count"]:
    if col in df.columns:
        s = df[col].dropna()
        bad = pd.to_numeric(s, errors="coerce").isna().sum()
        print(f"{col:22s} non-numeric values={bad:,}")

print("\n== Dates stored as text (cannot convert) ==")
for col in ["posted_time", "disbursed_time", "funded_time", "date"]:
    if col in df.columns:
        s = df[col].dropna()
        bad = pd.to_datetime(s, errors="coerce", utc=True).isna().sum()
        print(f"{col:22s} unparseable={bad:,}  missing={df[col].isna().sum():,}")

print("\n== Business-rule oddities ==")
if {"funded_amount", "loan_amount"} <= set(df.columns):
    f = pd.to_numeric(df["funded_amount"], errors="coerce")
    l = pd.to_numeric(df["loan_amount"], errors="coerce")
    print(f"funded_amount > loan_amount: {(f > l).sum():,}")
    print(f"loan_amount <= 0:            {(l <= 0).sum():,}")
if "term_in_months" in df.columns:
    t = pd.to_numeric(df["term_in_months"], errors="coerce")
    print(f"term_in_months <= 0:         {(t <= 0).sum():,}")
if {"disbursed_time", "posted_time"} <= set(df.columns):
    d = pd.to_datetime(df["disbursed_time"], errors="coerce", utc=True)
    p = pd.to_datetime(df["posted_time"], errors="coerce", utc=True)
    print(f"disbursed before posted:     {(d < p).sum():,}")

print("\n== Repeating groups / lists (need child tables) ==")
for col in ["borrower_genders", "tags"]:
    if col in df.columns:
        s = df[col].dropna()
        n = s.str.count(",") + 1
        print(f"{col:22s} rows with >1 value={(n > 1).sum():,}  max values in one row={int(n.max()) if len(n) else 0}")

print("\n== Spelling variants (case/space only) ==")
for col in ["country", "region", "sector", "activity", "repayment_interval", "currency"]:
    if col in df.columns:
        s = df[col].dropna()
        distinct = s.nunique()
        norm = s.str.strip().str.lower().nunique()
        print(f"{col:22s} distinct={distinct:,}  after trim+lowercase={norm:,}  variants={distinct-norm:,}")
if "repayment_interval" in df.columns:
    print("\nrepayment_interval values:\n", df["repayment_interval"].value_counts(dropna=False).to_string())
