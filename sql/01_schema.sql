-- =====================================================================
-- Project   : Expense Splitter (Banking domain, Intermediate)
-- Author    : Avula Venkatesh | Reg. No. 2023BCSE07AED116
-- Database  : Oracle 19c / 21c  (SQL Developer or SQL*Plus)
-- Script    : 01_schema.sql  -> tables, constraints, indexes
-- Run order : 01_schema -> 02_data -> 03_programs -> 04_queries -> 05_transactions_roles
-- NOTE      : Run on a fresh schema (identity columns start at 1).
-- =====================================================================

-- Optional clean-up so the script can be re-run
BEGIN
  FOR t IN (SELECT table_name FROM user_tables
            WHERE table_name IN ('AUDIT_LOG','SETTLEMENTS','EXPENSE_SPLITS','EXPENSES',
                                 'CATEGORIES','GROUP_MEMBERS','EXPENSE_GROUPS','USERS')) LOOP
    EXECUTE IMMEDIATE 'DROP TABLE ' || t.table_name || ' CASCADE CONSTRAINTS PURGE';
  END LOOP;
END;
/

-- 1. USERS --------------------------------------------------------------
CREATE TABLE users (
  user_id     NUMBER GENERATED ALWAYS AS IDENTITY,
  full_name   VARCHAR2(100) NOT NULL,
  email       VARCHAR2(120) NOT NULL,
  phone       VARCHAR2(15),
  created_at  TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
  CONSTRAINT pk_users       PRIMARY KEY (user_id),
  CONSTRAINT uq_users_email UNIQUE (email),
  CONSTRAINT ck_users_email CHECK (email LIKE '%_@_%._%')
);

-- 2. EXPENSE_GROUPS (a "group" such as a trip or a flat) -----------------
CREATE TABLE expense_groups (
  group_id    NUMBER GENERATED ALWAYS AS IDENTITY,
  group_name  VARCHAR2(100) NOT NULL,
  description VARCHAR2(250),
  created_by  NUMBER NOT NULL,
  created_at  TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
  CONSTRAINT pk_groups PRIMARY KEY (group_id),
  CONSTRAINT fk_groups_creator FOREIGN KEY (created_by) REFERENCES users (user_id)
);

-- 3. GROUP_MEMBERS (many-to-many between users and groups) ---------------
CREATE TABLE group_members (
  group_id  NUMBER NOT NULL,
  user_id   NUMBER NOT NULL,
  role      VARCHAR2(10) DEFAULT 'MEMBER' NOT NULL,
  joined_on DATE DEFAULT SYSDATE NOT NULL,
  CONSTRAINT pk_group_members PRIMARY KEY (group_id, user_id),
  CONSTRAINT fk_gm_group FOREIGN KEY (group_id) REFERENCES expense_groups (group_id) ON DELETE CASCADE,
  CONSTRAINT fk_gm_user  FOREIGN KEY (user_id)  REFERENCES users (user_id),
  CONSTRAINT ck_gm_role  CHECK (role IN ('ADMIN','MEMBER'))
);

-- 4. CATEGORIES ----------------------------------------------------------
CREATE TABLE categories (
  category_id   NUMBER GENERATED ALWAYS AS IDENTITY,
  category_name VARCHAR2(50) NOT NULL,
  CONSTRAINT pk_categories PRIMARY KEY (category_id),
  CONSTRAINT uq_category_name UNIQUE (category_name)
);

-- 5. EXPENSES ------------------------------------------------------------
-- The composite FK (group_id, paid_by) guarantees the payer is a member of the group.
CREATE TABLE expenses (
  expense_id   NUMBER GENERATED ALWAYS AS IDENTITY,
  group_id     NUMBER NOT NULL,
  paid_by      NUMBER NOT NULL,
  category_id  NUMBER NOT NULL,
  description  VARCHAR2(200) NOT NULL,
  amount       NUMBER(12,2) NOT NULL,
  expense_date DATE DEFAULT SYSDATE NOT NULL,
  split_type   VARCHAR2(10) DEFAULT 'EQUAL' NOT NULL,
  created_at   TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
  CONSTRAINT pk_expenses PRIMARY KEY (expense_id),
  CONSTRAINT fk_exp_member FOREIGN KEY (group_id, paid_by) REFERENCES group_members (group_id, user_id),
  CONSTRAINT fk_exp_category FOREIGN KEY (category_id) REFERENCES categories (category_id),
  CONSTRAINT ck_exp_amount CHECK (amount > 0),
  CONSTRAINT ck_exp_split_type CHECK (split_type IN ('EQUAL','PERCENT','EXACT'))
);

-- 6. EXPENSE_SPLITS (how each expense is shared) -------------------------
CREATE TABLE expense_splits (
  split_id      NUMBER GENERATED ALWAYS AS IDENTITY,
  expense_id    NUMBER NOT NULL,
  user_id       NUMBER NOT NULL,
  share_amount  NUMBER(12,2) NOT NULL,
  share_percent NUMBER(5,2),
  CONSTRAINT pk_splits PRIMARY KEY (split_id),
  CONSTRAINT fk_split_expense FOREIGN KEY (expense_id) REFERENCES expenses (expense_id) ON DELETE CASCADE,
  CONSTRAINT fk_split_user FOREIGN KEY (user_id) REFERENCES users (user_id),
  CONSTRAINT uq_split_once UNIQUE (expense_id, user_id),
  CONSTRAINT ck_split_amount CHECK (share_amount >= 0),
  CONSTRAINT ck_split_percent CHECK (share_percent IS NULL OR share_percent BETWEEN 0 AND 100)
);

-- 7. SETTLEMENTS (real payments made to clear debts) ---------------------
CREATE TABLE settlements (
  settlement_id NUMBER GENERATED ALWAYS AS IDENTITY,
  group_id      NUMBER NOT NULL,
  payer_id      NUMBER NOT NULL,   -- member who pays money
  receiver_id   NUMBER NOT NULL,   -- member who receives money
  amount        NUMBER(12,2) NOT NULL,
  settled_on    DATE DEFAULT SYSDATE NOT NULL,
  payment_mode  VARCHAR2(10) DEFAULT 'UPI' NOT NULL,
  note          VARCHAR2(200),
  CONSTRAINT pk_settlements PRIMARY KEY (settlement_id),
  CONSTRAINT fk_set_payer    FOREIGN KEY (group_id, payer_id)    REFERENCES group_members (group_id, user_id),
  CONSTRAINT fk_set_receiver FOREIGN KEY (group_id, receiver_id) REFERENCES group_members (group_id, user_id),
  CONSTRAINT ck_set_amount CHECK (amount > 0),
  CONSTRAINT ck_set_diff   CHECK (payer_id <> receiver_id),
  CONSTRAINT ck_set_mode   CHECK (payment_mode IN ('UPI','CASH','NEFT','IMPS','CARD'))
);

-- 8. AUDIT_LOG (filled by a trigger) -------------------------------------
CREATE TABLE audit_log (
  log_id     NUMBER GENERATED ALWAYS AS IDENTITY,
  table_name VARCHAR2(30) NOT NULL,
  action     VARCHAR2(10) NOT NULL,
  record_id  NUMBER,
  details    VARCHAR2(300),
  logged_at  TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
  logged_by  VARCHAR2(30) DEFAULT USER NOT NULL,
  CONSTRAINT pk_audit PRIMARY KEY (log_id)
);

-- Indexes on foreign keys / frequent filters
CREATE INDEX ix_gm_user       ON group_members (user_id);
CREATE INDEX ix_exp_group     ON expenses (group_id, expense_date);
CREATE INDEX ix_exp_payer     ON expenses (group_id, paid_by);
CREATE INDEX ix_exp_category  ON expenses (category_id);
CREATE INDEX ix_split_user    ON expense_splits (user_id);
CREATE INDEX ix_set_group     ON settlements (group_id, payer_id, receiver_id);
