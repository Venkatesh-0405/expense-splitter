# Viva Preparation: Expense Splitter (Oracle)

1. **What does the project do?** It records shared group expenses, splits each one (equal, percentage or exact), tracks who owes whom, records real settlement payments, and shows a net balance per member.
2. **Why is `GROUP_MEMBERS` a separate table?** A user can be in many groups and a group has many users (M:N). The junction table resolves this and also stores the role and join date.
3. **How do you stop a non-member from paying an expense?** `EXPENSES` has a composite foreign key `(group_id, paid_by)` to `GROUP_MEMBERS (group_id, user_id)`.
4. **How is the net balance calculated?** `paid - share + settlements sent - settlements received`. Positive means the member gets money back, negative means the member owes.
5. **Which normal form is the schema in and why?** 3NF (also BCNF): every non-key attribute depends on the key, the whole key, and nothing but the key. Shares live in `EXPENSE_SPLITS`, not repeated in `EXPENSES`.
6. **Why store `share_amount` when it can be derived from percent?** Rounding. Storing the exact rupee/paisa share keeps totals equal to the expense amount. It is a deliberate, documented decision.
7. **Primary key vs unique key?** A primary key is unique and not null, one per table. A unique key (such as `email`) is unique, may be null, and a table can have many.
8. **Why use views?** `v_member_balance` hides a complex four-subquery calculation; every query and procedure reuses one definition.
9. **Procedure vs function vs trigger?** A procedure performs an action and is called explicitly; a function returns a value and can be used in SQL; a trigger fires automatically on DML events.
10. **What is the mutating table error (ORA-04091) and how did you avoid it?** A row-level trigger cannot query the table it is changing. The settlement check uses a compound trigger and validates in `AFTER STATEMENT`; the member-leave trigger avoids reading `GROUP_MEMBERS`.
11. **Explain ACID.** Atomicity (all or nothing), Consistency (constraints always hold), Isolation (concurrent transactions do not see each other's partial work), Durability (committed data survives failure).
12. **What do SAVEPOINT, ROLLBACK and COMMIT do?** SAVEPOINT marks a point, ROLLBACK TO undoes work back to it, ROLLBACK undoes everything since the last COMMIT, COMMIT makes changes permanent.
13. **Which joins and set operations did you use?** Inner joins (2 to 4 tables), a self-style join on `USERS` twice, `UNION ALL` in the ledger view, `MINUS`, and `INTERSECT`.
14. **Why index foreign key columns?** Oracle does not create indexes on foreign keys automatically; indexes speed up joins and avoid table-level locks when parent rows are deleted.
15. **How would the app handle simplifying debts?** `sp_suggest_settlements` uses a greedy method: the largest debtor pays the largest creditor until every balance is zero, which gives at most (members - 1) payments.
