-- =====================================================================
-- Script : 05_transactions_roles.sql -> demo of procedures, triggers,
--          transactions (COMMIT / ROLLBACK / SAVEPOINT) and user roles
-- Author : Avula Venkatesh | Reg. No. 2023BCSE07AED116
-- Run after 01..04. Use SQL Developer "Run Script" (F5).
-- =====================================================================
SET SERVEROUTPUT ON

-- ---------------------------------------------------------------
-- DEMO 1: add an equal-split expense through the procedure
-- Goa trip, Rahul pays Rs. 1,000.01 for snacks (tests paisa rounding).
-- ---------------------------------------------------------------
DECLARE
  v_id NUMBER;
BEGIN
  sp_add_expense_equal(1, 2, 1, 'Midnight snacks', 1000.01, DATE '2026-03-13', v_id);
  DBMS_OUTPUT.PUT_LINE('New expense id = ' || v_id);
END;
/
-- Expected: New expense id = 20
-- Shares: first member (Avula) pays 200.01, the other four pay 200.00 each.
SELECT u.full_name, s.share_amount
FROM   expense_splits s JOIN users u ON u.user_id = s.user_id
WHERE  s.expense_id = 20 ORDER BY s.user_id;
-- Expected output:
--   Avula Venkatesh  200.01
--   Rahul Sharma     200
--   Priya Nair       200
--   Ankit Verma      200
--   Sneha Reddy      200

-- ---------------------------------------------------------------
-- DEMO 2: percentage split through the custom procedure
-- Flat group: Karthik pays Rs. 5,000 for a sofa, shared 50% / 30% / 20%.
-- ---------------------------------------------------------------
DECLARE
  v_id NUMBER;
BEGIN
  sp_add_expense_custom(2, 6, 8, 'New sofa', 5000, DATE '2026-04-15', 'PERCENT',
                        t_split_tab(t_split_rec(6, 50), t_split_rec(1, 30), t_split_rec(7, 20)), v_id);
  DBMS_OUTPUT.PUT_LINE('New expense id = ' || v_id);
END;
/
-- Expected: New expense id = 21  (shares 2500 / 1500 / 1000)

-- ---------------------------------------------------------------
-- DEMO 3: business rule - percentages must total 100  (expects ORA-20003)
-- ---------------------------------------------------------------
DECLARE
  v_id NUMBER;
BEGIN
  sp_add_expense_custom(2, 6, 8, 'Bad split', 1000, SYSDATE, 'PERCENT',
                        t_split_tab(t_split_rec(6, 50), t_split_rec(1, 30)), v_id);
EXCEPTION
  WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('Blocked -> ' || SQLERRM);
END;
/
-- Expected: Blocked -> ORA-20003: Percentages must add up to 100 (got 80).

-- ---------------------------------------------------------------
-- DEMO 4: suggested settlements ("who pays whom") for each group
-- ---------------------------------------------------------------
BEGIN
  DBMS_OUTPUT.PUT_LINE('--- Goa Trip 2026 ---');       sp_suggest_settlements(1);
  DBMS_OUTPUT.PUT_LINE('--- Flat 402 ---');            sp_suggest_settlements(2);
  DBMS_OUTPUT.PUT_LINE('--- Office Lunch Gang ---');   sp_suggest_settlements(3);
END;
/
-- Expected output (after Demo 1 and Demo 2 have added expenses 20 and 21):
--   --- Goa Trip 2026 ---
--   Sneha Reddy pays Avula Venkatesh : Rs. 3950.00
--   Priya Nair pays Avula Venkatesh : Rs. 2350.00       (Priya and Ankit owe the same amount, so
--   Ankit Verma pays Avula Venkatesh : Rs. 2350.00       their order may be swapped)
--   Rahul Sharma pays Avula Venkatesh : Rs. 799.99
--   --- Flat 402 ---
--   Avula Venkatesh pays Karthik Iyer : Rs. 7500.00
--   Avula Venkatesh pays Meera Joshi : Rs. 3100.00
--   --- Office Lunch Gang ---
--   Priya Nair pays Arjun Patel : Rs. 530.00
--   Priya Nair pays Sneha Reddy : Rs. 285.00

-- ---------------------------------------------------------------
-- DEMO 5: trigger - over-payment is rejected (expects ORA-20030 or ORA-20031)
-- Rahul owes the Goa group at most a few thousand; paying 50,000 must fail.
-- ---------------------------------------------------------------
BEGIN
  sp_settle_payment(1, 2, 1, 50000, 'UPI', 'Too much');
EXCEPTION
  WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('Blocked -> ' || SQLERRM);
END;
/
-- Expected: Blocked -> ORA-20030: Settlement exceeds the amount the payer owes in this group.

-- ---------------------------------------------------------------
-- DEMO 6: trigger - a split cannot go to a non-member (expects ORA-20020)
-- User 8 (Arjun) is not in the Goa group.
-- ---------------------------------------------------------------
BEGIN
  INSERT INTO expense_splits (expense_id, user_id, share_amount) VALUES (1, 8, 10);
EXCEPTION
  WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('Blocked -> ' || SQLERRM);
END;
/

-- ---------------------------------------------------------------
-- DEMO 7: audit trail written by trg_expense_audit
-- ---------------------------------------------------------------
SELECT log_id, action, record_id, details FROM audit_log ORDER BY log_id;
-- Expected output:
--   1  INSERT  20  New expense "Midnight snacks" of 1000.01 in group 1
--   2  INSERT  21  New expense "New sofa" of 5000 in group 2

-- ---------------------------------------------------------------
-- TRANSACTION EXAMPLE: SAVEPOINT / ROLLBACK / COMMIT
-- ---------------------------------------------------------------
COMMIT;                                   -- make everything so far permanent

INSERT INTO categories (category_name) VALUES ('Medical');
SAVEPOINT after_category;

UPDATE expenses SET amount = 99999 WHERE expense_id = 1;   -- a wrong edit (audit row also created)
SELECT amount FROM expenses WHERE expense_id = 1;          -- shows 99999

ROLLBACK TO after_category;               -- undo only the wrong edit
SELECT amount FROM expenses WHERE expense_id = 1;          -- back to 25000

COMMIT;                                   -- keeps the new category 'Medical'

-- A full ROLLBACK example
DELETE FROM settlements WHERE settlement_id = 7;
ROLLBACK;                                 -- row is restored
SELECT COUNT(*) AS settlements_after_rollback FROM settlements;   -- 7

-- ---------------------------------------------------------------
-- USER ROLES AND PRIVILEGES  (run as a DBA / schema owner with privileges)
-- Replace EXPENSE_OWNER with the schema that owns the tables.
-- ---------------------------------------------------------------
-- CREATE ROLE expense_member_role;
-- CREATE ROLE expense_admin_role;
--
-- GRANT SELECT ON expense_owner.v_member_balance  TO expense_member_role;
-- GRANT SELECT ON expense_owner.v_group_summary   TO expense_member_role;
-- GRANT SELECT ON expense_owner.v_member_ledger   TO expense_member_role;
-- GRANT EXECUTE ON expense_owner.sp_add_expense_equal  TO expense_member_role;
-- GRANT EXECUTE ON expense_owner.sp_add_expense_custom TO expense_member_role;
-- GRANT EXECUTE ON expense_owner.sp_settle_payment     TO expense_member_role;
--
-- GRANT expense_member_role TO expense_admin_role;
-- GRANT SELECT, INSERT, UPDATE, DELETE ON expense_owner.expenses       TO expense_admin_role;
-- GRANT SELECT, INSERT, UPDATE, DELETE ON expense_owner.group_members  TO expense_admin_role;
-- GRANT SELECT ON expense_owner.audit_log TO expense_admin_role;
--
-- CREATE USER demo_member IDENTIFIED BY "ChangeMe#123";
-- GRANT CREATE SESSION, expense_member_role TO demo_member;
-- REVOKE EXECUTE ON expense_owner.sp_settle_payment FROM expense_member_role;  -- revoke example
