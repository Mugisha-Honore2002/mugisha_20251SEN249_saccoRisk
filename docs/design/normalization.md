
**Name:** Mugisha Honore

**Student ID:** 20251SEN249

**Group:** B

**Project:** SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor

**Phase II, Tasks 3 and 4:** entities and normalization (UNF -> 1NF -> 2NF -> 3NF).

All rows below are real rows from the Rwanda subset of kiva_loans.csv (country_code = RW).
Long text is shortened with "..." and marked.

---

# Normalization: from the Kiva file to 3NF
 
## 0. Starting point (UNF)
 
One record is one Kiva loan, with 20 columns. Two columns hold **lists inside one cell**: `borrower_genders` and `tags`.
 
| id | activity | sector | loan_amount | partner_id | term_in_months | repayment_interval | tags | borrower_genders |
|----|----------|--------|-------------|------------|----------------|--------------------|------|------------------|
| 657106 | Fruits & Vegetables | Food | 600.0 | 161.0 | 6.0 | irregular | (empty) | female |
| 657116 | Construction Supplies | Construction | 1200.0 | 161.0 | 14.0 | monthly | #Repeat Borrower, #Biz Durable Asset, #Parent | female |
| 657136 | Food Production/Sales | Food | 4000.0 | 161.0 | 6.0 | irregular | (empty) | female, male, female, female, female, ... (20 values) |
 
(The other columns, `funded_amount`, `use`, `country_code`, `country`, `region`, `currency`, `posted_time`, `disbursed_time`, `funded_time`, `lender_count` and `date`, are not shown here to keep the table narrow.)
 
## 1. First Normal Form (1NF)
 
**Dependency removed: repeating groups.** A cell must hold one value. Loan 657136 holds 20 borrowers in one cell, and loan 657116 holds 3 tags in one cell. Each list becomes its own table, with one row per value.
 
**LOAN_BORROWER** (key: loan_id + borrower_seq; first 5 of the 20 rows for loan 657136)
 
| loan_id | borrower_seq | gender |
|---------|--------------|--------|
| 657136 | 1 | female |
| 657136 | 2 | male |
| 657136 | 3 | female |
| 657136 | 4 | female |
| 657136 | 5 | female |
 
**LOAN_TAG** (key: loan_id + tag; all 3 rows for loan 657116)
 
| loan_id | tag |
|---------|-----|
| 657116 | #Repeat Borrower |
| 657116 | #Biz Durable Asset |
| 657116 | #Parent |
 
**LOAN** keeps the 18 remaining columns, key: `id`.
 
## 2. Second Normal Form (2NF)
 
2NF removes **partial dependencies**: a column that depends on only part of a composite key.
 
- **LOAN** has a single-column key (`id`), so it cannot have a partial dependency.
- **LOAN_BORROWER** has the composite key (loan_id, borrower_seq). Its only other column, `gender`, describes that one borrower, so it depends on the whole key.
- **LOAN_TAG** has no columns outside its key.
 
No partial dependency exists in the real data, so no further split is forced by 2NF. The check matters because the common mistake is to flatten loans and borrowers into one table keyed by (loan_id, borrower_seq). There, `loan_amount` or `sector` would depend on `loan_id` alone, a partial dependency. Keeping borrowers in their own table avoids it.
 
**Many-to-many resolved.** The tag `#Parent` is not specific to one loan: the same tag text appears on many loans, and a loan has many tags. The tag text depends on the tag, not on the loan, so it moves to **TAG**, and LOAN_TAG becomes a junction table (loan_id, tag_id). In the same way, a person can borrow in many loans and a loan can have many borrowers, so borrowers become **MEMBER** rows and LOAN_BORROWER becomes the junction table (loan_id, member_id).
 
## 3. Third Normal Form (3NF)
 
3NF removes **transitive dependencies**: a non-key column that depends on another non-key column.
 
**Activity determines sector.** In LOAN, `sector` depends on `activity`, not directly on the loan (loan -> activity -> sector). The sector text is repeated on every row of the same activity.
 
| activity | sector |
|----------|--------|
| Fruits & Vegetables | Food |
| Food Production/Sales | Food |
| Food Market | Food |
| Construction Supplies | Construction |
| General Store | Retail |
 
These five rows are real. The split gives **SECTOR** (sector_id, sector_name) and **ACTIVITY** (activity_id, activity_name, sector_id). LOAN keeps only `activity_id`. Verified on all 6,735 Rwanda loans (`verify_assumptions.py`, check 1): none of the 110 activities has more than one sector, so the dependency holds.
 
**Repayment interval belongs to a loan product.** The loan product (monthly, bullet, irregular) determines how the loan is repaid, so `repayment_interval` moves to **LOAN_PRODUCT**, and LOAN keeps `product_id` (loan -> product -> repayment interval). This is a modelling decision: Kiva has no product column, so the product is defined by repayment interval (see "Decisions to confirm").
 
**Partner is a branch.** `partner_id` (161.0 in all sample rows) identifies the lending institution. It becomes **BRANCH** (branch_id, branch_code), and LOAN keeps `branch_id`. The file has no other partner attributes, so `branch_name` is generated.
 
## 4. Result: the 14 tables
 
| Table | Origin | Key | Purpose |
|-------|--------|-----|---------|
| SECTOR | Kiva `sector` | sector_id | Business sector of a loan |
| ACTIVITY | Kiva `activity` | activity_id | Activity, belongs to one sector |
| BRANCH | Kiva `partner_id` | branch_id | Lending branch / institution |
| LOAN_PRODUCT | Kiva `repayment_interval` + assumed terms | product_id | Type of loan and its repayment rule |
| LOAN | Kiva (one row per Kiva loan) | loan_id | The loan itself |
| MEMBER | Kiva `borrower_genders` + generated code | member_id | A borrower (anonymised) |
| LOAN_BORROWER | Kiva `borrower_genders` | loan_id + member_id | Junction: borrowers on a loan |
| TAG | Kiva `tags` | tag_id | Tag vocabulary |
| LOAN_TAG | Kiva `tags` | loan_id + tag_id | Junction: tags on a loan |
| GUARANTOR | generated | guarantor_id | A member who guarantees a loan (junction with an amount) |
| REPAYMENT_SCHEDULE | generated | schedule_id | Instalments due for a loan |
| REPAYMENT | generated | repayment_id | Payments received against an instalment |
| RISK_ASSESSMENT | generated by PL/SQL | assessment_id | Risk score of a member |
| ARREARS_ALERT | generated by PL/SQL | alert_id | Early warning by PAR bucket |
 
HOLIDAYS and AUDIT_LOG are not normalization results. They are added in Phase VI.
 
## 4b. Expected row counts (Rwanda subset, from `verify_assumptions.py`)
 
| Table | Rows | Where the number comes from |
|-------|------|------------------------------|
| SECTOR | 15 | distinct `sector` values |
| ACTIVITY | 110 | distinct `activity` values |
| BRANCH | 8 | distinct `partner_id` values (5,013 of the 6,735 loans belong to partner 161) |
| LOAN_PRODUCT | 3 | monthly, bullet, irregular |
| LOAN | 6,735 | one row per Kiva loan |
| MEMBER and LOAN_BORROWER | 51,838 each | borrower entries in `borrower_genders` (36,447 female, 15,391 male) |
| TAG | 34 | distinct tags |
| LOAN_TAG | 18,584 | tag entries |
| Generated tables | to decide | see decision 6 |
 
## 5. Changes from the proposal
 
- **LOAN_APPLICATION is removed.** Kiva's `posted_time` and `disbursed_time` already give the application and disbursement dates, and generating approval decisions would add invented data. `LOAN.status` and the dates cover the lifecycle.
- **MEMBER.branch_id is removed.** The branch is stored once, on LOAN, so a member's branch cannot disagree with their loan's branch.
- **TAG, LOAN_TAG and LOAN_BORROWER are added.** They are the result of normalizing the two list columns.
 
## 6. Decisions (all accepted)
 
| # | Decision taken |
|---|----------------|
| 1 | Loan product = repayment interval: monthly, bullet, irregular, with the observed limits from the table below |
| 2 | One member per borrower entry (51,838). Extra loans are generated for some members to test the arrears rule. This is synthetic and documented as such |
| 3 | The 14 loans with no borrower each get one member of unknown gender, so no loan is lost |
| 4 | Savings is dropped from the risk score. The score uses late-payment history, loan size and guarantor cover. The proposal text must be updated to match |
| 5 | Instalments: monthly loans get monthly instalments; bullet loans get one instalment at the end of the term; irregular loans get equal monthly instalments (stated assumption) |
| 6 | Generated tables (schedule, payments, guarantors, alerts) are built for a subset of about 500 loans. The selection rule is documented in Phase IV |
 
Details of each decision follow.
 
1. **Loan product = repayment interval.** Three products with an assumed interest rate. The limits come from the observed data and are not real SACCO rules:
 
   | Product | Loans | Term (months) | Amount |
   |---------|-------|---------------|--------|
   | bullet | 959 | 2 to 25 | 150 to 50,000 |
   | irregular | 4,317 | 4 to 40 | 25 to 25,000 |
   | monthly | 1,459 | 4 to 41 | 100 to 16,975 |
 
   Confirm that you accept this, or tell me another definition.
2. **One member per borrower entry.** The file has no borrower identity, so a repeat borrower cannot be traced and each of the 51,838 borrower entries becomes a new member. For the Phase VI rule "no new loan while in arrears", you will need to generate extra loans for some existing members. Document this as synthetic.
3. **14 loans have no `borrower_genders` (confirmed).** Either create one member with unknown gender for each, or exclude those loans. The ERD assumes every loan has at least one borrower.
4. **Savings.** The proposal's risk score uses "loan size relative to savings", but there is no savings table. Add SAVINGS_ACCOUNT, or remove savings from the score.
5. **`irregular` and `bullet` loans** (5,276 of 6,735) need a stated rule for generating instalments, for example one instalment at the end of the term for bullet loans.
6. **How many generated rows?** Schedules, payments, guarantors and alerts can be generated for all 6,735 loans or only for a subset (for example a few hundred active loans). All loans gives the most realistic arrears analysis but a much larger load. Phase IV only asks for main tables with 100 to 500+ rows, so a subset is enough.