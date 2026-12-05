
**Name:** Mugisha Honore

**Student ID:** 20251SEN249

**Group:** B

**Project:** SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor

**Phase II, Tasks 5 and 6:** field mapping and logical data dictionary.

**Logical level only:** no Oracle data types or sizes. Phase IV adds them.

---

# Phase II: Field Mapping and Logical Data Dictionary

## Part A. Field mapping (all 20 Kiva fields)

Counts are for the Rwanda subset (6,735 rows). The last column is the Phase IV cleaning checklist.

| # | Raw field | Target (table.column) | Conversion / cleaning needed in Phase IV |
|---|-----------|-----------------------|------------------------------------------|
| 1 | id | LOAN.loan_id | Text to number |
| 2 | funded_amount | LOAN.funded_amount | Text such as "600.0" to number |
| 3 | loan_amount | LOAN.loan_amount | Text such as "600.0" to number |
| 4 | activity | ACTIVITY.activity_name; LOAN.activity_id | Trim; load distinct values (110) first, then look up the id |
| 5 | sector | SECTOR.sector_name; ACTIVITY.sector_id | Trim; load distinct values (15) first |
| 6 | use | LOAN.purpose_text | Keep as text; 15 missing allowed; check that no names appear |
| 7 | country_code | Dropped | Always "RW" in the subset (constant) |
| 8 | country | Dropped | Always "Rwanda" in the subset (constant) |
| 9 | region | LOAN.region_name (optional) | 6,138 missing (91.1%) stay NULL; 24 distinct values |
| 10 | currency | LOAN.currency_code | 2 values: RWF (6,711 loans) and USD (24 loans) |
| 11 | partner_id | BRANCH.branch_code; LOAN.branch_id | Text "161.0" to whole number; 8 distinct values, load them first |
| 12 | posted_time | LOAN.posted_at | Text with "+00:00" offset to a date/time |
| 13 | disbursed_time | LOAN.disbursed_at | Text to date/time; 6,679 rows are earlier than posted_time (probably normal for Kiva, to be verified) |
| 14 | funded_time | LOAN.funded_at | Text to date/time; 552 missing stay NULL |
| 15 | term_in_months | LOAN.term_months | Text "6.0" to whole number |
| 16 | lender_count | LOAN.lender_count | Text to whole number |
| 17 | tags | TAG.tag_name; LOAN_TAG | Split on comma, trim each value; 1,632 missing give no rows |
| 18 | borrower_genders | MEMBER.gender; LOAN_BORROWER | Split on comma, trim, lowercase; 14 missing (see decision 3 in normalization.md) |
| 19 | repayment_interval | LOAN_PRODUCT.repayment_interval; LOAN.product_id | Lookup of 3 values: irregular, monthly, bullet |
| 20 | date | Dropped | Equals the date part of posted_time on all 6,735 rows (verified) |

**Amount unit to check.** The file does not say whether `loan_amount` is in the loan's own currency or in US dollars (24 loans are in USD, the rest in RWF). Check the Kaggle data description before you use amounts in the risk score or in PAR totals.

Generated tables (GUARANTOR, REPAYMENT_SCHEDULE, REPAYMENT, RISK_ASSESSMENT, ARREARS_ALERT) have no source field. They are produced by PL/SQL in Phase IV/V and labelled as synthetic. Generated columns inside real tables: MEMBER.member_code, MEMBER.join_date, BRANCH.branch_name, LOAN.status, LOAN_PRODUCT interest_rate, max_amount and max_term_months.

## Part B. Data dictionary

"Req." means the value must always be present. "Unique" means no two rows may share the value. Foreign keys always refer to the parent's primary key.

### SECTOR (real): business sector of a loan
| Column | Meaning | Req. | Key / Unique |
|--------|---------|------|--------------|
| sector_id | Identifier of the sector | Yes | PK |
| sector_name | Sector name, such as Food or Retail | Yes | Unique |

### ACTIVITY (real): economic activity financed
| Column | Meaning | Req. | Key / Unique |
|--------|---------|------|--------------|
| activity_id | Identifier of the activity | Yes | PK |
| activity_name | Activity name, such as Food Market | Yes | Unique |
| sector_id | Sector this activity belongs to | Yes | FK -> SECTOR |

### BRANCH (real id, generated name): SACCO branch or lending institution
| Column | Meaning | Req. | Key / Unique |
|--------|---------|------|--------------|
| branch_id | Identifier of the branch | Yes | PK |
| branch_code | Kiva partner id of the institution | Yes | Unique |
| branch_name | Name of the branch (generated) | Yes | |

### LOAN_PRODUCT (real interval, assumed terms): type of loan
| Column | Meaning | Req. | Key / Unique |
|--------|---------|------|--------------|
| product_id | Identifier of the product | Yes | PK |
| product_name | Product name | Yes | Unique |
| repayment_interval | How the loan is repaid: monthly, bullet or irregular | Yes | Unique |
| interest_rate | Interest rate charged (assumed) | Yes | |
| max_amount | Largest amount allowed for the product (assumed from data range) | Yes | |
| max_term_months | Longest term allowed in months (assumed from data range) | Yes | |

### LOAN (real): one Kiva loan
| Column | Meaning | Req. | Key / Unique |
|--------|---------|------|--------------|
| loan_id | Kiva loan id | Yes | PK |
| branch_id | Branch that made the loan | Yes | FK -> BRANCH |
| product_id | Product the loan follows | Yes | FK -> LOAN_PRODUCT |
| activity_id | Activity financed | Yes | FK -> ACTIVITY |
| loan_amount | Amount requested and approved | Yes | |
| funded_amount | Amount actually funded | Yes | |
| currency_code | Currency of the loan | Yes | |
| purpose_text | Free-text reason for the loan | No | |
| term_months | Length of the loan in months | Yes | |
| lender_count | Number of lenders who funded it | Yes | |
| region_name | Region, when recorded | No | |
| posted_at | When the loan was posted (application date) | Yes | |
| disbursed_at | When the money was paid out | No | |
| funded_at | When the loan was fully funded | No | |
| status | Lifecycle state, such as active, closed or in arrears (generated) | Yes | |

### MEMBER (real gender, generated code): anonymised borrower
| Column | Meaning | Req. | Key / Unique |
|--------|---------|------|--------------|
| member_id | Identifier of the member | Yes | PK |
| member_code | Generated anonymous code shown to users | Yes | Unique |
| gender | Gender from the borrower list | No | |
| join_date | Date the member joined (generated, not after the first loan) | Yes | |

### LOAN_BORROWER (real): junction, borrowers on a loan
| Column | Meaning | Req. | Key / Unique |
|--------|---------|------|--------------|
| loan_id | The loan | Yes | PK (part), FK -> LOAN |
| member_id | The borrower | Yes | PK (part), FK -> MEMBER |

### TAG (real): tag vocabulary
| Column | Meaning | Req. | Key / Unique |
|--------|---------|------|--------------|
| tag_id | Identifier of the tag | Yes | PK |
| tag_name | Tag text, such as #Parent | Yes | Unique |

### LOAN_TAG (real): junction, tags on a loan
| Column | Meaning | Req. | Key / Unique |
|--------|---------|------|--------------|
| loan_id | The loan | Yes | PK (part), FK -> LOAN |
| tag_id | The tag | Yes | PK (part), FK -> TAG |

### GUARANTOR (generated): member guaranteeing a loan
| Column | Meaning | Req. | Key / Unique |
|--------|---------|------|--------------|
| guarantor_id | Identifier of the guarantee | Yes | PK |
| loan_id | The guaranteed loan | Yes | FK -> LOAN |
| member_id | The member who guarantees | Yes | FK -> MEMBER; (loan_id, member_id) unique |
| amount_guaranteed | Amount covered by the guarantee | Yes | |

### REPAYMENT_SCHEDULE (generated): instalments due
| Column | Meaning | Req. | Key / Unique |
|--------|---------|------|--------------|
| schedule_id | Identifier of the instalment | Yes | PK |
| loan_id | The loan being repaid | Yes | FK -> LOAN |
| installment_no | Order of the instalment in the loan (1, 2, 3...) | Yes | (loan_id, installment_no) unique |
| due_date | Date the instalment is due | Yes | |
| amount_due | Amount due on that date | Yes | |
| status | Pending, paid, partly paid or overdue | Yes | |

### REPAYMENT (generated): payment received
| Column | Meaning | Req. | Key / Unique |
|--------|---------|------|--------------|
| repayment_id | Identifier of the payment | Yes | PK |
| schedule_id | Instalment the payment is applied to | Yes | FK -> REPAYMENT_SCHEDULE |
| paid_date | Date the payment was received | Yes | |
| amount_paid | Amount received | Yes | |

### RISK_ASSESSMENT (generated by PL/SQL): member risk score
| Column | Meaning | Req. | Key / Unique |
|--------|---------|------|--------------|
| assessment_id | Identifier of the assessment | Yes | PK |
| member_id | The member scored | Yes | FK -> MEMBER |
| risk_score | Score from 0 to 100 | Yes | |
| risk_band | Low, medium or high | Yes | |
| assessed_at | When the score was calculated | Yes | |

### ARREARS_ALERT (generated by PL/SQL): early warning
| Column | Meaning | Req. | Key / Unique |
|--------|---------|------|--------------|
| alert_id | Identifier of the alert | Yes | PK |
| loan_id | The loan in arrears | Yes | FK -> LOAN |
| days_overdue | Days past the due date | Yes | |
| par_bucket | PAR group: 30, 60 or 90 days | Yes | |
| raised_at | When the alert was raised | Yes | |
| resolved | Whether the arrears are cleared | Yes | |

## Part C. Relationships (cardinality and optionality)

| Parent (one) | Child (many) | Reading |
|--------------|--------------|---------|
| SECTOR | ACTIVITY | A sector has zero or many activities; an activity belongs to exactly one sector |
| ACTIVITY | LOAN | An activity has zero or many loans; a loan has exactly one activity |
| BRANCH | LOAN | A branch makes zero or many loans; a loan belongs to exactly one branch |
| LOAN_PRODUCT | LOAN | A product has zero or many loans; a loan follows exactly one product |
| LOAN | LOAN_BORROWER | A loan has one or many borrowers; each link row belongs to one loan |
| MEMBER | LOAN_BORROWER | A member has zero or many loan links |
| LOAN | LOAN_TAG | A loan has zero or many tags |
| TAG | LOAN_TAG | A tag labels zero or many loans |
| LOAN | GUARANTOR | A loan has zero or many guarantors |
| MEMBER | GUARANTOR | A member guarantees zero or many loans |
| LOAN | REPAYMENT_SCHEDULE | A loan has one or many instalments (created at approval) |
| REPAYMENT_SCHEDULE | REPAYMENT | An instalment has zero or many payments |
| MEMBER | RISK_ASSESSMENT | A member has zero or many assessments |
| LOAN | ARREARS_ALERT | A loan has zero or many alerts |

Delete rules are chosen in Phase IV.