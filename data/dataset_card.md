**Name:** Mugisha Honore

**Student ID:** 20251SEN249

**Group:** B

**Project:** SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor

**Phase II, Tasks 1 and 2. Counts come from scripts/profile_kiva.py. Nothing has been fixed yet.**

---

# Dataset Card: Kiva Loans

| Item | Detail |
|------|--------|
| Source | Kiva, "Data Science for Good: Kiva Crowdfunding", Kaggle |
| Link | https://www.kaggle.com/kiva/data-science-for-good-kiva-crowdfunding |
| Raw file | `data/raw/kiva_loans.csv.zip` (as downloaded from Kaggle, never edited) |
| Zip size / SHA-256 | <MB> / <paste Get-FileHash result> |
| Licence | <copy the licence text from the Kaggle page; confirm educational use is allowed> |
| Format | CSV, UTF-8, comma-separated, header row (inside the zip: `kiva_loans.csv`, 195,852,823 bytes) |
| Size | 671,205 rows, 20 columns |
| Date collected | <date you downloaded it> |
| One record represents | One Kiva loan (one borrower or one borrower group), not one payment |
| Subset used | `country_code = RW` (Rwanda): **6,735 rows**, used for the whole project. Filtering is done on a working copy in `data/work/` (not committed). |
| Personal data | <confirm: the file has no borrower names or ID numbers; `use` and `tags` are free text> |

## Quality report: Rwanda subset (6,735 rows)

| Check | Column | Count |
|-------|--------|-------|
| Missing values | region | 6,138 (91.1%) |
| Missing values | tags | 1,632 (24.2%) |
| Missing values | funded_time | 552 (8.2%) |
| Missing values | use | 15 (0.2%) |
| Missing values | borrower_genders | 14 (0.2%) |
| Missing values | all other columns | 0 |
| Duplicate rows / duplicate loan id | | 0 / 0 |
| Funded amount greater than loan amount | | 0 |
| Amount or term <= 0 | | 0 |
| Disbursed before posted | | 6,679 |
| Rows with several values in one cell | borrower_genders | 2,865 (max 50 values in one cell) |
| Rows with several values in one cell | tags | 4,441 (max 71 values in one cell) |
| Spelling variants (case/space only) | all text columns | 0 |
| Dates and numbers stored as text | posted_time, disbursed_time, funded_time, date, amounts, term | all stored as text in the CSV. All parse correctly (0 failures), so they need type conversion in Phase IV |

Distinct values: region 24, sector 15, activity 110, repayment_interval 3, currency 2 (RWF 6,711 loans, USD 24 loans), partner_id 8.

Borrower and tag entries: 6,721 loans have a borrower list (51,838 entries: 36,447 female, 15,391 male); 14 have none. 34 distinct tags, 18,584 tag entries.

Checked on all rows: every activity belongs to one sector (0 of 110 have two), and `date` equals the date part of `posted_time` in all 6,735 rows.

Repayment interval: irregular 4,317; monthly 1,459; bullet 959.

## Whole file, for comparison (671,205 rows)

| Check | Count |
|-------|-------|
| Missing: tags / region / partner_id / funded_time | 171,416 / 56,800 / 13,507 / 48,331 |
| Missing: country_code / disbursed_time / use / borrower_genders | 8 / 2,396 / 4,228 / 4,221 |
| Duplicate rows / duplicate loan id | 0 / 0 |
| Funded amount greater than loan amount | 2 |
| Disbursed before posted | 624,422 |
| Region spelling variants (case/space) | 28 |
| Repayment interval | monthly 342,717; irregular 257,158; bullet 70,728; weekly 602 |

## Notes and limits
- "Disbursed before posted" affects almost every row (6,679 of 6,735). Kiva field partners often pay the borrower before the loan is listed online, so this is probably a feature of the data, not an error. <Verify on the Kaggle page or Kiva documentation before stating it as fact.>
- `region` is missing for 91.1% of Rwanda loans, so it cannot supply the district for branches. Use `partner_id` (no missing values in Rwanda) as the branch/institution key.
- Only 1,459 Rwanda loans are `monthly`. `irregular` and `bullet` loans need a stated rule when instalments are generated.
- The file has no instalments, payments, guarantors or savings. These tables will be derived with PL/SQL and labelled as synthetic.
- Kiva loans are crowdfunded, not SACCO loans. Partner (field institution) is mapped to the SACCO branch.