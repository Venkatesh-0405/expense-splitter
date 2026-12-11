-- =====================================================================
-- Script : 02_data.sql  -> sample data (8 users, 3 groups, 19 expenses, 73 splits, 7 settlements)
-- Run on a fresh schema right after 01_schema.sql.
-- =====================================================================

-- USERS
INSERT INTO users (full_name, email, phone) VALUES ('Avula Venkatesh', 'venkatesh.avula@example.com', '9876500001');
INSERT INTO users (full_name, email, phone) VALUES ('Rahul Sharma', 'rahul.sharma@example.com', '9876500002');
INSERT INTO users (full_name, email, phone) VALUES ('Priya Nair', 'priya.nair@example.com', '9876500003');
INSERT INTO users (full_name, email, phone) VALUES ('Ankit Verma', 'ankit.verma@example.com', '9876500004');
INSERT INTO users (full_name, email, phone) VALUES ('Sneha Reddy', 'sneha.reddy@example.com', '9876500005');
INSERT INTO users (full_name, email, phone) VALUES ('Karthik Iyer', 'karthik.iyer@example.com', '9876500006');
INSERT INTO users (full_name, email, phone) VALUES ('Meera Joshi', 'meera.joshi@example.com', '9876500007');
INSERT INTO users (full_name, email, phone) VALUES ('Arjun Patel', 'arjun.patel@example.com', '9876500008');

-- EXPENSE_GROUPS
INSERT INTO expense_groups (group_name, description, created_by) VALUES ('Goa Trip 2026', 'Five friends, beach trip in March', 1);
INSERT INTO expense_groups (group_name, description, created_by) VALUES ('Flat 402 Rent & Bills', 'Shared flat expenses', 6);
INSERT INTO expense_groups (group_name, description, created_by) VALUES ('Office Lunch Gang', 'Colleagues sharing lunches and outings', 8);

-- GROUP_MEMBERS
INSERT INTO group_members (group_id, user_id, role, joined_on) VALUES (1, 1, 'ADMIN', DATE '2026-03-01');
INSERT INTO group_members (group_id, user_id, role, joined_on) VALUES (1, 2, 'MEMBER', DATE '2026-03-01');
INSERT INTO group_members (group_id, user_id, role, joined_on) VALUES (1, 3, 'MEMBER', DATE '2026-03-01');
INSERT INTO group_members (group_id, user_id, role, joined_on) VALUES (1, 4, 'MEMBER', DATE '2026-03-01');
INSERT INTO group_members (group_id, user_id, role, joined_on) VALUES (1, 5, 'MEMBER', DATE '2026-03-01');
INSERT INTO group_members (group_id, user_id, role, joined_on) VALUES (2, 6, 'ADMIN', DATE '2026-02-25');
INSERT INTO group_members (group_id, user_id, role, joined_on) VALUES (2, 1, 'MEMBER', DATE '2026-02-25');
INSERT INTO group_members (group_id, user_id, role, joined_on) VALUES (2, 7, 'MEMBER', DATE '2026-02-25');
INSERT INTO group_members (group_id, user_id, role, joined_on) VALUES (3, 8, 'ADMIN', DATE '2026-04-01');
INSERT INTO group_members (group_id, user_id, role, joined_on) VALUES (3, 2, 'MEMBER', DATE '2026-04-01');
INSERT INTO group_members (group_id, user_id, role, joined_on) VALUES (3, 3, 'MEMBER', DATE '2026-04-01');
INSERT INTO group_members (group_id, user_id, role, joined_on) VALUES (3, 5, 'MEMBER', DATE '2026-04-01');

-- CATEGORIES
INSERT INTO categories (category_name) VALUES ('Food');
INSERT INTO categories (category_name) VALUES ('Travel');
INSERT INTO categories (category_name) VALUES ('Accommodation');
INSERT INTO categories (category_name) VALUES ('Utilities');
INSERT INTO categories (category_name) VALUES ('Rent');
INSERT INTO categories (category_name) VALUES ('Entertainment');
INSERT INTO categories (category_name) VALUES ('Groceries');
INSERT INTO categories (category_name) VALUES ('Shopping');

-- EXPENSES
INSERT INTO expenses (group_id, paid_by, category_id, description, amount, expense_date, split_type) VALUES (1, 1, 3, 'Beach resort booking (3 nights)', 25000, DATE '2026-03-10', 'EQUAL');
INSERT INTO expenses (group_id, paid_by, category_id, description, amount, expense_date, split_type) VALUES (1, 2, 2, 'Airport pickup cab', 3000, DATE '2026-03-10', 'EQUAL');
INSERT INTO expenses (group_id, paid_by, category_id, description, amount, expense_date, split_type) VALUES (1, 3, 1, 'Beach shack dinner', 4500, DATE '2026-03-11', 'EQUAL');
INSERT INTO expenses (group_id, paid_by, category_id, description, amount, expense_date, split_type) VALUES (1, 4, 2, 'Scooter rentals', 2500, DATE '2026-03-11', 'EXACT');
INSERT INTO expenses (group_id, paid_by, category_id, description, amount, expense_date, split_type) VALUES (1, 5, 6, 'Water sports package', 6000, DATE '2026-03-12', 'PERCENT');
INSERT INTO expenses (group_id, paid_by, category_id, description, amount, expense_date, split_type) VALUES (1, 2, 1, 'Seafood lunch', 3750, DATE '2026-03-12', 'EQUAL');
INSERT INTO expenses (group_id, paid_by, category_id, description, amount, expense_date, split_type) VALUES (1, 1, 8, 'Souvenirs', 2000, DATE '2026-03-13', 'EXACT');
INSERT INTO expenses (group_id, paid_by, category_id, description, amount, expense_date, split_type) VALUES (1, 4, 2, 'Cab to airport', 2500, DATE '2026-03-13', 'EQUAL');
INSERT INTO expenses (group_id, paid_by, category_id, description, amount, expense_date, split_type) VALUES (2, 6, 5, 'March rent', 30000, DATE '2026-03-01', 'EQUAL');
INSERT INTO expenses (group_id, paid_by, category_id, description, amount, expense_date, split_type) VALUES (2, 1, 4, 'Electricity bill', 2400, DATE '2026-03-05', 'EQUAL');
INSERT INTO expenses (group_id, paid_by, category_id, description, amount, expense_date, split_type) VALUES (2, 7, 7, 'Monthly groceries', 3300, DATE '2026-03-07', 'EQUAL');
INSERT INTO expenses (group_id, paid_by, category_id, description, amount, expense_date, split_type) VALUES (2, 6, 4, 'WiFi broadband', 1200, DATE '2026-03-08', 'EQUAL');
INSERT INTO expenses (group_id, paid_by, category_id, description, amount, expense_date, split_type) VALUES (2, 7, 5, 'April rent', 30000, DATE '2026-04-01', 'EQUAL');
INSERT INTO expenses (group_id, paid_by, category_id, description, amount, expense_date, split_type) VALUES (2, 1, 7, 'Groceries and cleaning supplies', 2700, DATE '2026-04-06', 'EQUAL');
INSERT INTO expenses (group_id, paid_by, category_id, description, amount, expense_date, split_type) VALUES (3, 8, 1, 'Team lunch', 3200, DATE '2026-04-10', 'EQUAL');
INSERT INTO expenses (group_id, paid_by, category_id, description, amount, expense_date, split_type) VALUES (3, 2, 1, 'Pizza Friday', 2000, DATE '2026-04-17', 'EQUAL');
INSERT INTO expenses (group_id, paid_by, category_id, description, amount, expense_date, split_type) VALUES (3, 3, 1, 'Birthday cake', 1500, DATE '2026-04-22', 'EQUAL');
INSERT INTO expenses (group_id, paid_by, category_id, description, amount, expense_date, split_type) VALUES (3, 5, 6, 'Movie night', 3600, DATE '2026-05-02', 'EQUAL');
INSERT INTO expenses (group_id, paid_by, category_id, description, amount, expense_date, split_type) VALUES (3, 8, 1, 'Coffee run', 960, DATE '2026-05-09', 'EQUAL');

-- EXPENSE_SPLITS (expense_id follows insertion order above)
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (1, 1, 5000.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (1, 2, 5000.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (1, 3, 5000.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (1, 4, 5000.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (1, 5, 5000.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (2, 1, 600.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (2, 2, 600.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (2, 3, 600.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (2, 4, 600.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (2, 5, 600.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (3, 1, 900.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (3, 2, 900.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (3, 3, 900.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (3, 4, 900.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (3, 5, 900.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (4, 1, 800, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (4, 2, 800, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (4, 4, 900, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (5, 1, 1800.00, 30);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (5, 2, 1800.00, 30);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (5, 3, 1200.00, 20);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (5, 5, 1200.00, 20);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (6, 1, 750.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (6, 2, 750.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (6, 3, 750.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (6, 4, 750.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (6, 5, 750.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (7, 1, 500, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (7, 3, 700, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (7, 5, 800, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (8, 1, 500.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (8, 2, 500.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (8, 3, 500.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (8, 4, 500.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (8, 5, 500.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (9, 1, 10000.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (9, 6, 10000.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (9, 7, 10000.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (10, 1, 800.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (10, 6, 800.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (10, 7, 800.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (11, 1, 1100.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (11, 6, 1100.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (11, 7, 1100.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (12, 1, 400.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (12, 6, 400.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (12, 7, 400.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (13, 1, 10000.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (13, 6, 10000.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (13, 7, 10000.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (14, 1, 900.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (14, 6, 900.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (14, 7, 900.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (15, 2, 800.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (15, 3, 800.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (15, 5, 800.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (15, 8, 800.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (16, 2, 500.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (16, 3, 500.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (16, 5, 500.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (16, 8, 500.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (17, 2, 375.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (17, 3, 375.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (17, 5, 375.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (17, 8, 375.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (18, 2, 900.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (18, 3, 900.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (18, 5, 900.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (18, 8, 900.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (19, 2, 240.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (19, 3, 240.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (19, 5, 240.00, NULL);
INSERT INTO expense_splits (expense_id, user_id, share_amount, share_percent) VALUES (19, 8, 240.00, NULL);

-- SETTLEMENTS
INSERT INTO settlements (group_id, payer_id, receiver_id, amount, settled_on, payment_mode, note) VALUES (1, 4, 1, 1500, DATE '2026-03-16', 'UPI', 'Scooter and cab share');
INSERT INTO settlements (group_id, payer_id, receiver_id, amount, settled_on, payment_mode, note) VALUES (1, 2, 1, 2000, DATE '2026-03-18', 'NEFT', 'Part payment for resort');
INSERT INTO settlements (group_id, payer_id, receiver_id, amount, settled_on, payment_mode, note) VALUES (1, 3, 1, 3000, DATE '2026-03-20', 'UPI', 'Trip settlement part 1');
INSERT INTO settlements (group_id, payer_id, receiver_id, amount, settled_on, payment_mode, note) VALUES (2, 1, 7, 6000, DATE '2026-04-08', 'UPI', 'Rent and grocery share');
INSERT INTO settlements (group_id, payer_id, receiver_id, amount, settled_on, payment_mode, note) VALUES (2, 1, 6, 3000, DATE '2026-04-12', 'IMPS', 'Rent share part payment');
INSERT INTO settlements (group_id, payer_id, receiver_id, amount, settled_on, payment_mode, note) VALUES (3, 2, 8, 815, DATE '2026-05-10', 'CASH', 'Cleared all lunch dues');
INSERT INTO settlements (group_id, payer_id, receiver_id, amount, settled_on, payment_mode, note) VALUES (3, 3, 5, 500, DATE '2026-05-11', 'UPI', 'Movie night share');

COMMIT;
