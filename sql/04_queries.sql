-- =====================================================================
-- Script : 04_queries.sql -> 19 analysis queries with expected output
-- Author : Avula Venkatesh | Reg. No. 2023BCSE07AED116
-- Needs  : 01_schema, 02_data and 03_programs already executed.
-- Expected output (shown as comments) is for the sample data in 02_data.sql.
-- =====================================================================
SET LINESIZE 200
SET PAGESIZE 100

-- Q1. Total amount spent and number of expenses per group (JOIN + GROUP BY)
SELECT g.group_name, COUNT(e.expense_id) AS no_of_expenses, SUM(e.amount) AS total_spent
FROM   expense_groups g
JOIN   expenses e ON e.group_id = g.group_id
GROUP  BY g.group_name
ORDER  BY total_spent DESC;
-- Expected output:
--   GROUP_NAME             NO_OF_EXPENSES  TOTAL_SPENT
--   ---------------------  --------------  -----------
--   Flat 402 Rent & Bills  6               69600
--   Goa Trip 2026          8               49250
--   Office Lunch Gang      5               11260

-- Q2. Members of every group with their role (3-table JOIN)
SELECT g.group_name, u.full_name, gm.role
FROM   group_members gm
JOIN   expense_groups g ON g.group_id = gm.group_id
JOIN   users u          ON u.user_id  = gm.user_id
ORDER  BY g.group_id, gm.role, u.full_name;
-- Expected output:
--   GROUP_NAME             FULL_NAME        ROLE
--   ---------------------  ---------------  ------
--   Goa Trip 2026          Avula Venkatesh  ADMIN
--   Goa Trip 2026          Ankit Verma      MEMBER
--   Goa Trip 2026          Priya Nair       MEMBER
--   Goa Trip 2026          Rahul Sharma     MEMBER
--   Goa Trip 2026          Sneha Reddy      MEMBER
--   Flat 402 Rent & Bills  Karthik Iyer     ADMIN
--   Flat 402 Rent & Bills  Avula Venkatesh  MEMBER
--   Flat 402 Rent & Bills  Meera Joshi      MEMBER
--   Office Lunch Gang      Arjun Patel      ADMIN
--   Office Lunch Gang      Priya Nair       MEMBER
--   Office Lunch Gang      Rahul Sharma     MEMBER
--   Office Lunch Gang      Sneha Reddy      MEMBER

-- Q3. Amount paid versus fair share for each member (uses view)
SELECT group_name, full_name, total_paid, total_share
FROM   v_member_balance
ORDER  BY group_id, user_id;
-- Expected output:
--   GROUP_NAME             FULL_NAME        TOTAL_PAID  TOTAL_SHARE
--   ---------------------  ---------------  ----------  -----------
--   Goa Trip 2026          Avula Venkatesh  27000       10850
--   Goa Trip 2026          Rahul Sharma     6750        10350
--   Goa Trip 2026          Priya Nair       4500        9650
--   Goa Trip 2026          Ankit Verma      5000        8650
--   Goa Trip 2026          Sneha Reddy      6000        9750
--   Flat 402 Rent & Bills  Avula Venkatesh  5100        23200
--   Flat 402 Rent & Bills  Karthik Iyer     31200       23200
--   Flat 402 Rent & Bills  Meera Joshi      33300       23200
--   Office Lunch Gang      Rahul Sharma     2000        2815
--   Office Lunch Gang      Priya Nair       1500        2815
--   Office Lunch Gang      Sneha Reddy      3600        2815
--   Office Lunch Gang      Arjun Patel      4160        2815

-- Q4. Net balance of every member (who gets back / who owes)
SELECT group_name, full_name, net_balance,
       CASE WHEN net_balance > 0 THEN 'GETS BACK'
            WHEN net_balance < 0 THEN 'OWES'
            ELSE 'SETTLED' END AS status
FROM   v_member_balance
ORDER  BY group_id, net_balance DESC, full_name;
-- Expected output:
--   GROUP_NAME             FULL_NAME        NET_BALANCE  STATUS
--   ---------------------  ---------------  -----------  ---------
--   Goa Trip 2026          Avula Venkatesh  9650         GETS BACK
--   Goa Trip 2026          Rahul Sharma     -1600        OWES
--   Goa Trip 2026          Ankit Verma      -2150        OWES
--   Goa Trip 2026          Priya Nair       -2150        OWES
--   Goa Trip 2026          Sneha Reddy      -3750        OWES
--   Flat 402 Rent & Bills  Karthik Iyer     5000         GETS BACK
--   Flat 402 Rent & Bills  Meera Joshi      4100         GETS BACK
--   Flat 402 Rent & Bills  Avula Venkatesh  -9100        OWES
--   Office Lunch Gang      Arjun Patel      530          GETS BACK
--   Office Lunch Gang      Sneha Reddy      285          GETS BACK
--   Office Lunch Gang      Rahul Sharma     0            SETTLED
--   Office Lunch Gang      Priya Nair       -815         OWES

-- Q5. Members who still owe money, biggest debt first
SELECT group_name, full_name, ABS(net_balance) AS amount_owed
FROM   v_member_balance
WHERE  net_balance < 0
ORDER  BY amount_owed DESC, full_name;
-- Expected output:
--   GROUP_NAME             FULL_NAME        AMOUNT_OWED
--   ---------------------  ---------------  -----------
--   Flat 402 Rent & Bills  Avula Venkatesh  9100
--   Goa Trip 2026          Sneha Reddy      3750
--   Goa Trip 2026          Ankit Verma      2150
--   Goa Trip 2026          Priya Nair       2150
--   Goa Trip 2026          Rahul Sharma     1600
--   Office Lunch Gang      Priya Nair       815

-- Q6. Who owes whom in the Goa trip, before netting (gross debts per payer)
SELECT d.full_name AS debtor, c.full_name AS creditor, SUM(s.share_amount) AS owed
FROM   expense_splits s
JOIN   expenses e ON e.expense_id = s.expense_id
JOIN   users d    ON d.user_id = s.user_id
JOIN   users c    ON c.user_id = e.paid_by
WHERE  e.group_id = 1
AND    s.user_id <> e.paid_by
GROUP  BY d.full_name, c.full_name
ORDER  BY d.full_name, owed DESC;
-- Expected output:
--   DEBTOR           CREDITOR         OWED
--   ---------------  ---------------  ----
--   Ankit Verma      Avula Venkatesh  5000
--   Ankit Verma      Rahul Sharma     1350
--   Ankit Verma      Priya Nair       900
--   Avula Venkatesh  Sneha Reddy      1800
--   Avula Venkatesh  Rahul Sharma     1350
--   Avula Venkatesh  Ankit Verma      1300
--   Avula Venkatesh  Priya Nair       900
--   Priya Nair       Avula Venkatesh  5700
--   Priya Nair       Rahul Sharma     1350
--   Priya Nair       Sneha Reddy      1200
--   Priya Nair       Ankit Verma      500
--   Rahul Sharma     Avula Venkatesh  5000
--   Rahul Sharma     Sneha Reddy      1800
--   Rahul Sharma     Ankit Verma      1300
--   Rahul Sharma     Priya Nair       900
--   Sneha Reddy      Avula Venkatesh  5800
--   Sneha Reddy      Rahul Sharma     1350
--   Sneha Reddy      Priya Nair       900
--   Sneha Reddy      Ankit Verma      500

-- Q7. Monthly expense report per group
SELECT TO_CHAR(e.expense_date, 'YYYY-MM') AS month, g.group_name, SUM(e.amount) AS total
FROM   expenses e
JOIN   expense_groups g ON g.group_id = e.group_id
GROUP  BY TO_CHAR(e.expense_date, 'YYYY-MM'), g.group_name
ORDER  BY month, g.group_name;
-- Expected output:
--   MONTH    GROUP_NAME             TOTAL
--   -------  ---------------------  -----
--   2026-03  Flat 402 Rent & Bills  36900
--   2026-03  Goa Trip 2026          49250
--   2026-04  Flat 402 Rent & Bills  32700
--   2026-04  Office Lunch Gang      6700
--   2026-05  Office Lunch Gang      4560

-- Q8. Top 3 spenders overall (amount paid across all groups)
SELECT u.full_name, SUM(e.amount) AS total_paid
FROM   expenses e
JOIN   users u ON u.user_id = e.paid_by
GROUP  BY u.full_name
ORDER  BY total_paid DESC
FETCH FIRST 3 ROWS ONLY;
-- Expected output:
--   FULL_NAME        TOTAL_PAID
--   ---------------  ----------
--   Meera Joshi      33300
--   Avula Venkatesh  32100
--   Karthik Iyer     31200

-- Q9. Groups with pending dues (GROUP BY + HAVING on the balance view)
SELECT group_name,
       COUNT(CASE WHEN net_balance < 0 THEN 1 END)          AS members_in_debt,
       SUM(CASE WHEN net_balance < 0 THEN -net_balance ELSE 0 END) AS total_pending
FROM   v_member_balance
GROUP  BY group_name
HAVING SUM(CASE WHEN net_balance < 0 THEN -net_balance ELSE 0 END) > 0
ORDER  BY total_pending DESC;
-- Expected output:
--   GROUP_NAME             MEMBERS_IN_DEBT  TOTAL_PENDING
--   ---------------------  ---------------  -------------
--   Goa Trip 2026          4                9650
--   Flat 402 Rent & Bills  1                9100
--   Office Lunch Gang      1                815

-- Q10. Expenses by category with percentage share (analytic function)
SELECT c.category_name, COUNT(*) AS no_of_expenses, SUM(e.amount) AS total,
       ROUND(100.0 * SUM(e.amount) / SUM(SUM(e.amount)) OVER (), 2) AS pct_of_all_spending
FROM   expenses e
JOIN   categories c ON c.category_id = e.category_id
GROUP  BY c.category_name
ORDER  BY total DESC;
-- Expected output:
--   CATEGORY_NAME  NO_OF_EXPENSES  TOTAL  PCT_OF_ALL_SPENDING
--   -------------  --------------  -----  -------------------
--   Rent           2               60000  46.11
--   Accommodation  1               25000  19.21
--   Food           6               15910  12.23
--   Entertainment  2               9600   7.38
--   Travel         3               8000   6.15
--   Groceries      2               6000   4.61
--   Utilities      2               3600   2.77
--   Shopping       1               2000   1.54

-- Q11. Expenses larger than the average of their own group (correlated subquery)
SELECT e.group_id, e.description, e.amount
FROM   expenses e
WHERE  e.amount > (SELECT AVG(x.amount) FROM expenses x WHERE x.group_id = e.group_id)
ORDER  BY e.group_id, e.amount DESC;
-- Expected output:
--   GROUP_ID  DESCRIPTION                      AMOUNT
--   --------  -------------------------------  ------
--   1         Beach resort booking (3 nights)  25000
--   2         March rent                       30000
--   2         April rent                       30000
--   3         Movie night                      3600
--   3         Team lunch                       3200

-- Q12. Complete ledger of Avula Venkatesh in the Goa trip (UNION ALL view)
SELECT txn_date, txn_type, details, amount
FROM   v_member_ledger
WHERE  group_id = 1 AND user_id = 1
ORDER  BY txn_date, txn_type;
-- Expected output:
--   TXN_DATE    TXN_TYPE             DETAILS                          AMOUNT
--   ----------  -------------------  -------------------------------  ------
--   2026-03-10  PAID EXPENSE         Beach resort booking (3 nights)  25000
--   2026-03-10  SHARE OWED           Beach resort booking (3 nights)  -5000
--   2026-03-10  SHARE OWED           Airport pickup cab               -600
--   2026-03-11  SHARE OWED           Beach shack dinner               -900
--   2026-03-11  SHARE OWED           Scooter rentals                  -800
--   2026-03-12  SHARE OWED           Water sports package             -1800
--   2026-03-12  SHARE OWED           Seafood lunch                    -750
--   2026-03-13  PAID EXPENSE         Souvenirs                        2000
--   2026-03-13  SHARE OWED           Souvenirs                        -500
--   2026-03-13  SHARE OWED           Cab to airport                   -500
--   2026-03-16  SETTLEMENT RECEIVED  Scooter and cab share            -1500
--   2026-03-18  SETTLEMENT RECEIVED  Part payment for resort          -2000
--   2026-03-20  SETTLEMENT RECEIVED  Trip settlement part 1           -3000

-- Q13. Members who have never paid back anyone (set operation MINUS)
SELECT u.full_name
FROM   users u
WHERE  u.user_id IN (SELECT user_id FROM group_members
                     MINUS
                     SELECT payer_id FROM settlements)
ORDER  BY u.full_name;
-- Expected output:
--   FULL_NAME
--   ------------
--   Arjun Patel
--   Karthik Iyer
--   Meera Joshi
--   Sneha Reddy

-- Q14. Users who belong to both the Goa trip and the flat group (INTERSECT)
SELECT u.full_name
FROM   users u
WHERE  u.user_id IN (SELECT user_id FROM group_members WHERE group_id = 1
                     INTERSECT
                     SELECT user_id FROM group_members WHERE group_id = 2);
-- Expected output:
--   FULL_NAME
--   ---------------
--   Avula Venkatesh

-- Q15. Running total of spending inside each group (window function)
SELECT e.group_id, e.expense_date, e.description, e.amount,
       SUM(e.amount) OVER (PARTITION BY e.group_id ORDER BY e.expense_date, e.expense_id) AS running_total
FROM   expenses e
ORDER  BY e.group_id, e.expense_date, e.expense_id;
-- Expected output:
--   GROUP_ID  EXPENSE_DATE  DESCRIPTION                      AMOUNT  RUNNING_TOTAL
--   --------  ------------  -------------------------------  ------  -------------
--   1         2026-03-10    Beach resort booking (3 nights)  25000   25000
--   1         2026-03-10    Airport pickup cab               3000    28000
--   1         2026-03-11    Beach shack dinner               4500    32500
--   1         2026-03-11    Scooter rentals                  2500    35000
--   1         2026-03-12    Water sports package             6000    41000
--   1         2026-03-12    Seafood lunch                    3750    44750
--   1         2026-03-13    Souvenirs                        2000    46750
--   1         2026-03-13    Cab to airport                   2500    49250
--   2         2026-03-01    March rent                       30000   30000
--   2         2026-03-05    Electricity bill                 2400    32400
--   2         2026-03-07    Monthly groceries                3300    35700
--   2         2026-03-08    WiFi broadband                   1200    36900
--   2         2026-04-01    April rent                       30000   66900
--   2         2026-04-06    Groceries and cleaning supplies  2700    69600
--   3         2026-04-10    Team lunch                       3200    3200
--   3         2026-04-17    Pizza Friday                     2000    5200
--   3         2026-04-22    Birthday cake                    1500    6700
--   3         2026-05-02    Movie night                      3600    10300
--   3         2026-05-09    Coffee run                       960     11260

-- Q16. Categories with at least two expenses, average and maximum (HAVING)
SELECT c.category_name, COUNT(*) AS no_of_expenses,
       ROUND(AVG(e.amount), 2) AS avg_amount, MAX(e.amount) AS max_amount
FROM   expenses e
JOIN   categories c ON c.category_id = e.category_id
GROUP  BY c.category_name
HAVING COUNT(*) >= 2
ORDER  BY avg_amount DESC;
-- Expected output:
--   CATEGORY_NAME  NO_OF_EXPENSES  AVG_AMOUNT  MAX_AMOUNT
--   -------------  --------------  ----------  ----------
--   Rent           2               30000       30000
--   Entertainment  2               4800        6000
--   Groceries      2               3000        3300
--   Travel         3               2666.67     3000
--   Food           6               2651.67     4500
--   Utilities      2               1800        2400

-- Q17. Users who are members of more than one group
SELECT u.full_name, COUNT(gm.group_id) AS groups_joined
FROM   users u
JOIN   group_members gm ON gm.user_id = u.user_id
GROUP  BY u.full_name
HAVING COUNT(gm.group_id) > 1
ORDER  BY groups_joined DESC, u.full_name;
-- Expected output:
--   FULL_NAME        GROUPS_JOINED
--   ---------------  -------------
--   Avula Venkatesh  2
--   Priya Nair       2
--   Rahul Sharma     2
--   Sneha Reddy      2

-- Q18. Integrity check: expenses whose splits do not add up to the amount (expects 0 rows)
SELECT e.expense_id, e.amount, SUM(s.share_amount) AS split_total
FROM   expenses e
JOIN   expense_splits s ON s.expense_id = e.expense_id
GROUP  BY e.expense_id, e.amount
HAVING SUM(s.share_amount) <> e.amount;
-- Expected output:
--   no rows selected

-- Q19. Settlement history with payer and receiver names (self-join on USERS)
SELECT st.settlement_id, g.group_name, p.full_name AS payer, r.full_name AS receiver,
       st.amount, st.payment_mode
FROM   settlements st
JOIN   expense_groups g ON g.group_id = st.group_id
JOIN   users p ON p.user_id = st.payer_id
JOIN   users r ON r.user_id = st.receiver_id
ORDER  BY st.settlement_id;
-- Expected output:
--   SETTLEMENT_ID  GROUP_NAME             PAYER            RECEIVER         AMOUNT  PAYMENT_MODE
--   -------------  ---------------------  ---------------  ---------------  ------  ------------
--   1              Goa Trip 2026          Ankit Verma      Avula Venkatesh  1500    UPI
--   2              Goa Trip 2026          Rahul Sharma     Avula Venkatesh  2000    NEFT
--   3              Goa Trip 2026          Priya Nair       Avula Venkatesh  3000    UPI
--   4              Flat 402 Rent & Bills  Avula Venkatesh  Meera Joshi      6000    UPI
--   5              Flat 402 Rent & Bills  Avula Venkatesh  Karthik Iyer     3000    IMPS
--   6              Office Lunch Gang      Rahul Sharma     Arjun Patel      815     CASH
--   7              Office Lunch Gang      Priya Nair       Sneha Reddy      500     UPI
