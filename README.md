# Expense Splitter (Banking Domain, Intermediate)

DBMS micro project from the "50 Industry Micro Projects" list (Project #2).
**Author:** Avula Venkatesh | **Reg. No.:** 2023BCSE07AED116 | **GitHub:** [Venkatesh-0405](https://github.com/Venkatesh-0405)
**Database:** Oracle 19c / 21c

## What it does
Friends, flatmates or colleagues create a group, record shared expenses, split them equally, by percentage or by exact amounts, and the database works out each person's net balance and who should pay whom. Real payments are recorded as settlements and validated so nobody can over-pay.

## Repository layout
```
expense-splitter/
├── sql/
│   ├── 01_schema.sql              tables, constraints, indexes
│   ├── 02_data.sql                8 users, 3 groups, 19 expenses, 73 splits, 7 settlements
│   ├── 03_programs.sql            3 views, 4 procedures, 1 function, 4 triggers, 2 object types
│   ├── 04_queries.sql             19 queries with expected output
│   └── 05_transactions_roles.sql  demos, SAVEPOINT/ROLLBACK, roles and GRANTs
├── diagrams/                      ER diagram (PNG, Graphviz .dot, Mermaid)
├── docs/                          project report (Word) and viva notes
└── README.md
```

## How to run (Oracle SQL Developer)
1. Connect to your schema (use a fresh schema; identity columns start at 1).
2. Open and run each file with **Run Script (F5)**, in this order: `01_schema.sql`, `02_data.sql`, `03_programs.sql`, `04_queries.sql`, `05_transactions_roles.sql`.
3. For `sp_suggest_settlements`, turn on output: **View > Dbms Output**, or run `SET SERVEROUTPUT ON`.

## Core design
| Table | Purpose |
|---|---|
| USERS | people using the app |
| EXPENSE_GROUPS | a trip, flat or team |
| GROUP_MEMBERS | users in groups (M:N), with role |
| CATEGORIES | Food, Travel, Rent, ... |
| EXPENSES | who paid what, when, and split type |
| EXPENSE_SPLITS | each member's share of an expense |
| SETTLEMENTS | real payments between members |
| AUDIT_LOG | written by a trigger |

Balance rule: `net = paid - share + settlements sent - settlements received` (positive = gets money back, negative = owes).

## Sample calls
```sql
-- equal split among all group members
DECLARE v_id NUMBER;
BEGIN sp_add_expense_equal(1, 2, 1, 'Midnight snacks', 1000.01, DATE '2026-03-13', v_id); END;
/
-- who pays whom
SET SERVEROUTPUT ON
EXEC sp_suggest_settlements(1);
-- record a payment (validated by a compound trigger)
EXEC sp_settle_payment(1, 3, 1, 500, 'UPI', 'Trip share');
-- current balances
SELECT * FROM v_member_balance WHERE group_id = 1;
```

## Push to GitHub
```bash
cd expense-splitter
git init
git add .
git commit -m "Expense Splitter: Oracle schema, data, programs, queries and report"
git branch -M main
git remote add origin https://github.com/Venkatesh-0405/expense-splitter.git
git push -u origin main
```
(Create the empty repository `expense-splitter` on GitHub first.)
