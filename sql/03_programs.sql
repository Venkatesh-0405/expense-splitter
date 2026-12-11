-- =====================================================================
-- Script : 03_programs.sql -> views, object types, procedures, function, triggers
-- Author : Avula Venkatesh | Reg. No. 2023BCSE07AED116
-- Run in SQL Developer as a script (F5) so that each "/" terminates a block.
-- =====================================================================

-- ---------------------------------------------------------------------
-- VIEW 1: v_member_balance  (net position of every member in every group)
-- net_balance = paid - share + settlements sent - settlements received
--   > 0 : member is owed money      < 0 : member owes money
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW v_member_balance AS
SELECT t.group_id, t.group_name, t.user_id, t.full_name,
       t.total_paid, t.total_share, t.settled_sent, t.settled_received,
       (t.total_paid - t.total_share + t.settled_sent - t.settled_received) AS net_balance
FROM (
  SELECT gm.group_id, g.group_name, u.user_id, u.full_name,
         (SELECT COALESCE(SUM(e.amount),0) FROM expenses e
           WHERE e.group_id = gm.group_id AND e.paid_by = gm.user_id)            AS total_paid,
         (SELECT COALESCE(SUM(s.share_amount),0) FROM expense_splits s
            JOIN expenses e ON e.expense_id = s.expense_id
           WHERE e.group_id = gm.group_id AND s.user_id = gm.user_id)            AS total_share,
         (SELECT COALESCE(SUM(st.amount),0) FROM settlements st
           WHERE st.group_id = gm.group_id AND st.payer_id = gm.user_id)         AS settled_sent,
         (SELECT COALESCE(SUM(st.amount),0) FROM settlements st
           WHERE st.group_id = gm.group_id AND st.receiver_id = gm.user_id)      AS settled_received
  FROM group_members gm
  JOIN expense_groups g ON g.group_id = gm.group_id
  JOIN users u          ON u.user_id  = gm.user_id
) t;

-- ---------------------------------------------------------------------
-- VIEW 2: v_group_summary (one row per group)
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW v_group_summary AS
SELECT g.group_id, g.group_name,
       (SELECT COUNT(*) FROM group_members gm WHERE gm.group_id = g.group_id)                AS member_count,
       (SELECT COUNT(*) FROM expenses e WHERE e.group_id = g.group_id)                       AS expense_count,
       (SELECT COALESCE(SUM(e.amount),0) FROM expenses e WHERE e.group_id = g.group_id)      AS total_spent,
       (SELECT COALESCE(SUM(st.amount),0) FROM settlements st WHERE st.group_id = g.group_id) AS total_settled
FROM expense_groups g;

-- ---------------------------------------------------------------------
-- VIEW 3: v_member_ledger (chronological money movements)
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW v_member_ledger AS
SELECT e.group_id, e.paid_by AS user_id, e.expense_date AS txn_date,
       'PAID EXPENSE' AS txn_type, e.description AS details, e.amount AS amount
FROM expenses e
UNION ALL
SELECT e.group_id, s.user_id, e.expense_date, 'SHARE OWED', e.description, -s.share_amount
FROM expense_splits s JOIN expenses e ON e.expense_id = s.expense_id
UNION ALL
SELECT st.group_id, st.payer_id, st.settled_on, 'SETTLEMENT SENT', COALESCE(st.note,'Settlement'), st.amount
FROM settlements st
UNION ALL
SELECT st.group_id, st.receiver_id, st.settled_on, 'SETTLEMENT RECEIVED', COALESCE(st.note,'Settlement'), -st.amount
FROM settlements st;

-- ---------------------------------------------------------------------
-- Object types used to pass custom splits (user, percent-or-amount) to a procedure
-- ---------------------------------------------------------------------
CREATE OR REPLACE TYPE t_split_rec AS OBJECT (user_id NUMBER, split_value NUMBER);
/
CREATE OR REPLACE TYPE t_split_tab AS TABLE OF t_split_rec;
/

-- ---------------------------------------------------------------------
-- FUNCTION: fn_net_balance(group, user)
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_net_balance (p_group_id NUMBER, p_user_id NUMBER)
RETURN NUMBER IS
  v_bal NUMBER;
BEGIN
  SELECT net_balance INTO v_bal
  FROM   v_member_balance
  WHERE  group_id = p_group_id AND user_id = p_user_id;
  RETURN v_bal;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20010, 'User ' || p_user_id || ' is not a member of group ' || p_group_id);
END fn_net_balance;
/

-- ---------------------------------------------------------------------
-- PROCEDURE 1: sp_add_expense_equal  (equal split among ALL group members)
-- Any leftover paisa from rounding is added to the first member's share.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_add_expense_equal (
  p_group_id    IN  NUMBER,
  p_paid_by     IN  NUMBER,
  p_category_id IN  NUMBER,
  p_description IN  VARCHAR2,
  p_amount      IN  NUMBER,
  p_date        IN  DATE DEFAULT SYSDATE,
  p_expense_id  OUT NUMBER
) IS
  v_count NUMBER;
  v_base  NUMBER(12,2);
  v_rem   NUMBER(12,2);
  v_first BOOLEAN := TRUE;
BEGIN
  SELECT COUNT(*) INTO v_count FROM group_members WHERE group_id = p_group_id;
  IF v_count = 0 THEN
    RAISE_APPLICATION_ERROR(-20001, 'Group has no members or does not exist.');
  END IF;

  INSERT INTO expenses (group_id, paid_by, category_id, description, amount, expense_date, split_type)
  VALUES (p_group_id, p_paid_by, p_category_id, p_description, p_amount, p_date, 'EQUAL')
  RETURNING expense_id INTO p_expense_id;

  v_base := TRUNC(p_amount / v_count, 2);
  v_rem  := p_amount - v_base * v_count;

  FOR m IN (SELECT user_id FROM group_members WHERE group_id = p_group_id ORDER BY user_id) LOOP
    INSERT INTO expense_splits (expense_id, user_id, share_amount)
    VALUES (p_expense_id, m.user_id, v_base + CASE WHEN v_first THEN v_rem ELSE 0 END);
    v_first := FALSE;
  END LOOP;
END sp_add_expense_equal;
/

-- ---------------------------------------------------------------------
-- PROCEDURE 2: sp_add_expense_custom  (PERCENT or EXACT split)
-- p_splits : list of (user_id, value); value = percent or exact amount
-- Business rules: percentages must total 100, exact amounts must total the expense.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_add_expense_custom (
  p_group_id    IN  NUMBER,
  p_paid_by     IN  NUMBER,
  p_category_id IN  NUMBER,
  p_description IN  VARCHAR2,
  p_amount      IN  NUMBER,
  p_date        IN  DATE,
  p_split_type  IN  VARCHAR2,          -- 'PERCENT' or 'EXACT'
  p_splits      IN  t_split_tab,
  p_expense_id  OUT NUMBER
) IS
  v_total    NUMBER := 0;
  v_assigned NUMBER(12,2) := 0;
  v_share    NUMBER(12,2);
  v_n        NUMBER := p_splits.COUNT;
BEGIN
  IF p_split_type NOT IN ('PERCENT','EXACT') THEN
    RAISE_APPLICATION_ERROR(-20002, 'Split type must be PERCENT or EXACT.');
  END IF;

  FOR i IN 1 .. v_n LOOP
    v_total := v_total + p_splits(i).split_value;
  END LOOP;

  IF p_split_type = 'PERCENT' AND v_total <> 100 THEN
    RAISE_APPLICATION_ERROR(-20003, 'Percentages must add up to 100 (got ' || v_total || ').');
  ELSIF p_split_type = 'EXACT' AND v_total <> p_amount THEN
    RAISE_APPLICATION_ERROR(-20004, 'Exact shares must add up to ' || p_amount || ' (got ' || v_total || ').');
  END IF;

  INSERT INTO expenses (group_id, paid_by, category_id, description, amount, expense_date, split_type)
  VALUES (p_group_id, p_paid_by, p_category_id, p_description, p_amount, p_date, p_split_type)
  RETURNING expense_id INTO p_expense_id;

  FOR i IN 1 .. v_n LOOP
    IF p_split_type = 'PERCENT' THEN
      IF i = v_n THEN
        v_share := p_amount - v_assigned;          -- last member absorbs rounding difference
      ELSE
        v_share := ROUND(p_amount * p_splits(i).split_value / 100, 2);
      END IF;
      INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent)
      VALUES (p_expense_id, p_splits(i).user_id, v_share, p_splits(i).split_value);
    ELSE
      v_share := p_splits(i).split_value;
      INSERT INTO expense_splits (expense_id, user_id, share_amount)
      VALUES (p_expense_id, p_splits(i).user_id, v_share);
    END IF;
    v_assigned := v_assigned + v_share;
  END LOOP;
END sp_add_expense_custom;
/

-- ---------------------------------------------------------------------
-- PROCEDURE 3: sp_settle_payment  (record a payment between two members)
-- The compound trigger trg_settlement_check enforces "no over-payment".
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_settle_payment (
  p_group_id IN NUMBER,
  p_payer_id IN NUMBER,
  p_receiver IN NUMBER,
  p_amount   IN NUMBER,
  p_mode     IN VARCHAR2 DEFAULT 'UPI',
  p_note     IN VARCHAR2 DEFAULT NULL
) IS
BEGIN
  INSERT INTO settlements (group_id, payer_id, receiver_id, amount, payment_mode, note)
  VALUES (p_group_id, p_payer_id, p_receiver, p_amount, p_mode, p_note);
END sp_settle_payment;
/

-- ---------------------------------------------------------------------
-- PROCEDURE 4: sp_suggest_settlements  (minimum "who pays whom" list)
-- Greedy method: biggest debtor pays biggest creditor until all balances are zero.
-- Use SET SERVEROUTPUT ON to see the result.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_suggest_settlements (p_group_id IN NUMBER) IS
  TYPE t_bal IS RECORD (uid NUMBER, nm VARCHAR2(100), bal NUMBER);
  TYPE t_bal_tab IS TABLE OF t_bal INDEX BY PLS_INTEGER;
  debtors   t_bal_tab;
  creditors t_bal_tab;
  d PLS_INTEGER := 0;
  c PLS_INTEGER := 0;
  i PLS_INTEGER := 1;
  j PLS_INTEGER := 1;
  v_amt NUMBER;
BEGIN
  FOR r IN (SELECT user_id, full_name, net_balance FROM v_member_balance
            WHERE group_id = p_group_id AND net_balance < 0 ORDER BY net_balance) LOOP
    d := d + 1;
    debtors(d).uid := r.user_id;  debtors(d).nm := r.full_name;  debtors(d).bal := -r.net_balance;
  END LOOP;

  FOR r IN (SELECT user_id, full_name, net_balance FROM v_member_balance
            WHERE group_id = p_group_id AND net_balance > 0 ORDER BY net_balance DESC) LOOP
    c := c + 1;
    creditors(c).uid := r.user_id;  creditors(c).nm := r.full_name;  creditors(c).bal := r.net_balance;
  END LOOP;

  IF d = 0 THEN
    DBMS_OUTPUT.PUT_LINE('Group ' || p_group_id || ' is fully settled.');
    RETURN;
  END IF;

  WHILE i <= d AND j <= c LOOP
    v_amt := LEAST(debtors(i).bal, creditors(j).bal);
    DBMS_OUTPUT.PUT_LINE(debtors(i).nm || ' pays ' || creditors(j).nm || ' : Rs. ' || TO_CHAR(v_amt, 'FM9999990.00'));
    debtors(i).bal   := debtors(i).bal   - v_amt;
    creditors(j).bal := creditors(j).bal - v_amt;
    IF debtors(i).bal   = 0 THEN i := i + 1; END IF;
    IF creditors(j).bal = 0 THEN j := j + 1; END IF;
  END LOOP;
END sp_suggest_settlements;
/

-- =====================================================================
-- TRIGGERS
-- =====================================================================

-- TRIGGER 1: a split can only be given to a member of the expense's group
CREATE OR REPLACE TRIGGER trg_split_member_check
BEFORE INSERT OR UPDATE OF user_id ON expense_splits
FOR EACH ROW
DECLARE
  v_cnt NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_cnt
  FROM   expenses e
  JOIN   group_members gm ON gm.group_id = e.group_id
  WHERE  e.expense_id = :NEW.expense_id
  AND    gm.user_id   = :NEW.user_id;

  IF v_cnt = 0 THEN
    RAISE_APPLICATION_ERROR(-20020, 'User ' || :NEW.user_id || ' is not a member of the expense''s group.');
  END IF;
END;
/

-- TRIGGER 2: a settlement can never exceed what the payer owes or what the receiver is owed.
-- Compound trigger: rows are collected, then validated AFTER the statement
-- (this avoids the "mutating table" error ORA-04091).
CREATE OR REPLACE TRIGGER trg_settlement_check
FOR INSERT OR UPDATE ON settlements
COMPOUND TRIGGER
  TYPE t_pair IS RECORD (grp NUMBER, payer NUMBER, receiver NUMBER);
  TYPE t_pairs IS TABLE OF t_pair INDEX BY PLS_INTEGER;
  g_rows         t_pairs;
  v_payer_bal    NUMBER;
  v_receiver_bal NUMBER;

  BEFORE EACH ROW IS
  BEGIN
    g_rows(g_rows.COUNT + 1).grp      := :NEW.group_id;
    g_rows(g_rows.COUNT).payer        := :NEW.payer_id;
    g_rows(g_rows.COUNT).receiver     := :NEW.receiver_id;
  END BEFORE EACH ROW;

  AFTER STATEMENT IS
  BEGIN
    FOR i IN 1 .. g_rows.COUNT LOOP
      SELECT net_balance INTO v_payer_bal FROM v_member_balance
       WHERE group_id = g_rows(i).grp AND user_id = g_rows(i).payer;
      SELECT net_balance INTO v_receiver_bal FROM v_member_balance
       WHERE group_id = g_rows(i).grp AND user_id = g_rows(i).receiver;

      IF v_payer_bal > 0 THEN
        RAISE_APPLICATION_ERROR(-20030, 'Settlement exceeds the amount the payer owes in this group.');
      ELSIF v_receiver_bal < 0 THEN
        RAISE_APPLICATION_ERROR(-20031, 'Settlement exceeds the amount the receiver is owed in this group.');
      END IF;
    END LOOP;
  END AFTER STATEMENT;
END trg_settlement_check;
/

-- TRIGGER 3: audit every insert / update / delete on EXPENSES
CREATE OR REPLACE TRIGGER trg_expense_audit
AFTER INSERT OR UPDATE OR DELETE ON expenses
FOR EACH ROW
DECLARE
  v_action VARCHAR2(10);
BEGIN
  IF INSERTING THEN
    v_action := 'INSERT';
    INSERT INTO audit_log (table_name, action, record_id, details)
    VALUES ('EXPENSES', v_action, :NEW.expense_id,
            'New expense "' || :NEW.description || '" of ' || :NEW.amount || ' in group ' || :NEW.group_id);
  ELSIF UPDATING THEN
    v_action := 'UPDATE';
    INSERT INTO audit_log (table_name, action, record_id, details)
    VALUES ('EXPENSES', v_action, :NEW.expense_id,
            'Amount changed from ' || :OLD.amount || ' to ' || :NEW.amount);
  ELSE
    v_action := 'DELETE';
    INSERT INTO audit_log (table_name, action, record_id, details)
    VALUES ('EXPENSES', v_action, :OLD.expense_id,
            'Deleted expense "' || :OLD.description || '" of ' || :OLD.amount);
  END IF;
END;
/

-- TRIGGER 4: block removing a member who still has a non-zero balance.
-- The balance is computed from EXPENSES / EXPENSE_SPLITS / SETTLEMENTS only,
-- because reading GROUP_MEMBERS inside this trigger would raise ORA-04091 (mutating table).
CREATE OR REPLACE TRIGGER trg_member_leave_check
BEFORE DELETE ON group_members
FOR EACH ROW
DECLARE
  v_paid NUMBER; v_share NUMBER; v_sent NUMBER; v_recv NUMBER; v_bal NUMBER;
BEGIN
  SELECT COALESCE(SUM(amount),0) INTO v_paid FROM expenses
   WHERE group_id = :OLD.group_id AND paid_by = :OLD.user_id;
  SELECT COALESCE(SUM(s.share_amount),0) INTO v_share FROM expense_splits s
    JOIN expenses e ON e.expense_id = s.expense_id
   WHERE e.group_id = :OLD.group_id AND s.user_id = :OLD.user_id;
  SELECT COALESCE(SUM(amount),0) INTO v_sent FROM settlements
   WHERE group_id = :OLD.group_id AND payer_id = :OLD.user_id;
  SELECT COALESCE(SUM(amount),0) INTO v_recv FROM settlements
   WHERE group_id = :OLD.group_id AND receiver_id = :OLD.user_id;

  v_bal := v_paid - v_share + v_sent - v_recv;
  IF v_bal <> 0 THEN
    RAISE_APPLICATION_ERROR(-20040, 'Member still has an unsettled balance of ' || v_bal || '. Settle up before leaving.');
  END IF;
END;
/

SHOW ERRORS
