# Part B – DDL, Constraints & SQL Command Types

All statements are in [`schema.sql`](../schema.sql) and [`queries.sql`](../queries.sql) (section B).

## B.1 Constraints in `schema.sql`

| Constraint | Where |
|---|---|
| **PRIMARY KEY** | `branch_id`, `author_id`, `book_id`, `member_id`, `loan_id` |
| **FOREIGN KEY** | `book.branch_id → branch`, `book.author_id → author` (ON DELETE SET NULL), `loan.book_id → book`, `loan.member_id → member` |
| **UNIQUE** | `book.isbn`, `member.email`, `author.email`, `branch.branch_name` |
| **NOT NULL** | names, titles, ISBN, genre, price, total copies, branch of a book, member dates and type, loan dates and status |
| **CHECK** | `price > 0`, `total_copies >= 1`, `membership_type IN ('Standard','Premium')`, ISBN is 13 digits, `due_date > issue_date`, `return_date >= issue_date`, `membership_end > membership_start`, `status IN ('Issued','Returned','Overdue')` |
| **DEFAULT** | `loan.status = 'Issued'`, `book.book_type = 'Print'` |

`PRAGMA foreign_keys = ON;` is at the top of every script, because SQLite does not enforce foreign keys unless it is switched on for the connection.

Two business rules are *not* constraints: "under 12 needs a guardian" and "only issue when a copy is available". A CHECK constraint cannot use `date('now')` or look at other rows, so these would need a trigger or application code. The Python model in Part F enforces the copy rule.

## B.2 Three inserts that fail

| # | Statement (shortened) | Constraint | SQLite error |
|---|---|---|---|
| 1 | `INSERT INTO book (…isbn…) VALUES (…'9789990000101'…)` – ISBN already used by *The Monsoon Archive* | UNIQUE | `UNIQUE constraint failed: book.isbn` |
| 2 | `INSERT INTO book (…price…) VALUES (…0…)` | CHECK | `CHECK constraint failed: price > 0` |
| 3 | `INSERT INTO loan (book_id, member_id, …) VALUES (1, 99, …)` – no member 99 | FOREIGN KEY | `FOREIGN KEY constraint failed` |

A fourth failure appears in Part C 8: `DELETE FROM member WHERE member_id = 1` fails with `FOREIGN KEY constraint failed`, because member 1 still has loans.

## B.3 ALTER TABLE

```sql
ALTER TABLE book ADD COLUMN language TEXT NOT NULL DEFAULT 'English';
```

The new column appears on all 15 existing books with the default value `English`. In SQLite a NOT NULL column can only be added if it has a default.

## B.4 DROP vs DELETE vs TRUNCATE

| Command | Type | What it removes | Table afterwards | WHERE allowed | Can be rolled back |
|---|---|---|---|---|---|
| `DELETE FROM t WHERE …` | DML | Only the matching rows | Exists | Yes | Yes |
| `DELETE FROM t` | DML | All rows, one by one | Exists, empty | – | Yes |
| `TRUNCATE TABLE t` | DDL | All rows at once (fast, resets storage) | Exists, empty | No | Depends on the database (not in Oracle/MySQL) |
| `DROP TABLE t` | DDL | The rows **and** the table definition | Gone | No | Depends on the database |

SQLite has no `TRUNCATE`. A `DELETE` without `WHERE` does the same job, and SQLite optimises it internally ("truncate optimisation"). `queries.sql` B3 shows all three on a throw-away copy, `loan_archive`: 25 rows → 13 after `DELETE … WHERE` → 0 after `DELETE` → table gone after `DROP`.

## B.5 SQL command types

| Statement used | Type | Purpose |
|---|---|---|
| `CREATE TABLE` | DDL | Define the five tables |
| `CREATE TABLE … AS SELECT` | DDL | Create `loan_archive` as a copy |
| `CREATE INDEX` | DDL | Index the foreign-key columns |
| `ALTER TABLE … ADD COLUMN` | DDL | Add `book.language` |
| `DROP TABLE` | DDL | Remove a table |
| `INSERT` | DML | Add rows |
| `UPDATE` | DML | Mark loans Overdue; extend a membership |
| `DELETE` | DML | Remove rows |
| `SELECT` | DQL | Read data (all queries in Parts C and D) |
| `GRANT`, `REVOKE` | DCL | Give / remove user permissions (server databases only) |
| `CREATE USER` | DCL (account management) | Create a database login (server databases only) |
| `BEGIN TRANSACTION` | TCL | Start a transaction |
| `COMMIT` | TCL | Make the transaction's changes permanent |
| `ROLLBACK` | TCL | Undo the transaction's changes |
| `PRAGMA foreign_keys = ON` | SQLite configuration | Not one of the five types; switches on foreign-key checks |

## B.6 GRANT / REVOKE (not runnable in SQLite)

SQLite is a single file with no user accounts: access is controlled by file permissions. In a server database (PostgreSQL syntax) a Volunteer would get read-only access to `book` like this:

```sql
CREATE USER volunteer_user WITH PASSWORD '<set-by-dba>';
GRANT SELECT ON book TO volunteer_user;                       -- read only
REVOKE INSERT, UPDATE, DELETE ON book FROM volunteer_user;    -- make sure no write access remains
```

## B.7 Transaction: ROLLBACK, then COMMIT

```sql
BEGIN TRANSACTION;
INSERT INTO loan (loan_id, book_id, member_id, issue_date, due_date)
VALUES (26, 4, 20, '2026-12-18', '2027-01-01');
SELECT … FROM loan WHERE loan_id = 26;      -- 1 row inside the transaction
ROLLBACK;
SELECT COUNT(*) FROM loan WHERE loan_id = 26;   -- 0: the insert was undone

BEGIN TRANSACTION;
INSERT INTO loan (loan_id, book_id, member_id, issue_date, due_date)
VALUES (26, 4, 20, '2026-12-18', '2027-01-01');
COMMIT;
SELECT … FROM loan WHERE loan_id = 26;      -- 1 row: the insert is permanent
```

Until `COMMIT`, the new row exists only inside the transaction. `ROLLBACK` discards it, so the same insert can be repeated after the rollback without a primary-key clash.
