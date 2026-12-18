# Query output (Parts B, C and D)

Every statement in [`queries.sql`](../queries.sql), run in order on a fresh database built from `schema.sql` and `data.sql`, with the result underneath.
Statements that fail on purpose show the SQLite error.

Run date: **2026-12-18**. Queries that use `date('now')` (C4, C5, C6, D10) give different rows on other days.
DB Browser screenshots of the same results are in [`screenshots/`](screenshots/).

| Part | Screenshots |
|---|---|
| B1 | [B1a UNIQUE](screenshots/B1a_unique_isbn.png) · [B1b CHECK](screenshots/B1b_check_price.png) · [B1c FOREIGN KEY](screenshots/B1c_foreign_key.png) |
| B2–B3 | [B2 ALTER](screenshots/B2_alter_table.png) · [B3 DELETE / DROP](screenshots/B3_delete_drop.png) |
| C | [C1](screenshots/C1_fiction_books.png) · [C2](screenshots/C2_distinct.png) · [C3](screenshots/C3_between_like.png) · [C4](screenshots/C4_premium_ending.png) · [C5](screenshots/C5_overdue_loans.png) · [C6](screenshots/C6_update_overdue.png) · [C7](screenshots/C7_extend_membership.png) · [C8a](screenshots/C8a_delete_member.png) |
| D | [D1](screenshots/D1_count_by_genre.png) · [D2](screenshots/D2_stock_value.png) · [D3](screenshots/D3_avg_min_max.png) · [D4](screenshots/D4_having.png) · [D5](screenshots/D5_inner_join.png) · [D6](screenshots/D6_three_table_join.png) · [D7](screenshots/D7_books_never_borrowed.png) · [D8](screenshots/D8_members_never_borrowed.png) · [D9](screenshots/D9_loans_per_member.png) · [D10](screenshots/D10_fines.png) |

Note on the screenshots: B5 (transactions) and C8b (blocked delete) are shown below as text output only.
B5 was not committed in the DB Browser session, so loan 26 does not exist there: the D6 screenshot shows 25 loans and the D8 screenshot also lists Karan Bhatia. The text output below includes the B5 commit.

```sql
-- ShelfWise Community Library - queries (SQLite)
-- Run after schema.sql and data.sql, section by section, in order.
-- Statements marked "EXPECTED ERROR" fail on purpose: run them one at a time.
-- Dates are compared with date('now'), so overdue results depend on the day you run them.
PRAGMA foreign_keys = ON;
```

_0 row(s) affected_


## PART B - Constraints and SQL command types

```sql
-- B1. Three inserts that fail because of a constraint
-- EXPECTED ERROR: UNIQUE constraint failed: book.isbn
INSERT INTO book (title, isbn, genre, price, total_copies, branch_id, author_id)
VALUES ('Duplicate Monsoon', '9789990000101', 'Fiction', 350, 1, 1, 1);
```

**Error:** `UNIQUE constraint failed: book.isbn`


```sql
-- EXPECTED ERROR: CHECK constraint failed: price > 0
INSERT INTO book (title, isbn, genre, price, total_copies, branch_id, author_id)
VALUES ('Free Book', '9789990000199', 'Fiction', 0, 1, 1, 1);
```

**Error:** `CHECK constraint failed: price > 0`


```sql
-- EXPECTED ERROR: FOREIGN KEY constraint failed (member 99 does not exist)
INSERT INTO loan (book_id, member_id, issue_date, due_date)
VALUES (1, 99, '2026-12-18', '2027-01-01');
```

**Error:** `FOREIGN KEY constraint failed`


```sql
-- B2. ALTER TABLE: add a column
ALTER TABLE book ADD COLUMN language TEXT NOT NULL DEFAULT 'English';
```

_0 row(s) affected_


```sql
SELECT book_id, title, language FROM book LIMIT 5;
```

| book_id | title | language |
|---|---|---|
| 1 | The Monsoon Archive | English |
| 2 | Rivers of Brass | English |
| 3 | The Quiet Orbit | English |
| 4 | Little Lantern Tales | English |
| 5 | A Life in Ledgers | English |


```sql
-- B3. DROP vs DELETE vs TRUNCATE, shown on a throw-away copy of loan
CREATE TABLE loan_archive AS SELECT * FROM loan;
```

_0 row(s) affected_


```sql
SELECT COUNT(*) AS archive_rows FROM loan_archive;          -- 25
```

| archive_rows |
|---|
| 25 |


```sql
DELETE FROM loan_archive WHERE status = 'Returned';          -- DELETE with WHERE: removes some rows
```

_12 row(s) affected_


```sql
SELECT COUNT(*) AS archive_rows FROM loan_archive;          -- 13
```

| archive_rows |
|---|
| 13 |


```sql
DELETE FROM loan_archive;                                    -- "TRUNCATE" in SQLite: DELETE without WHERE
```

_13 row(s) affected_


```sql
SELECT COUNT(*) AS archive_rows FROM loan_archive;          -- 0, but the table still exists
```

| archive_rows |
|---|
| 0 |


```sql
DROP TABLE loan_archive;                                     -- DROP: the table itself is gone
```

_0 row(s) affected_


```sql
SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'loan_archive';   -- no rows
```

| name |
|---|


```sql
-- B4. GRANT / REVOKE (DCL) - SQLite has no user accounts, so these are for a
--     server database such as PostgreSQL or MySQL and are not run here:
--   CREATE USER volunteer_user WITH PASSWORD '<set-by-dba>';
--   GRANT SELECT ON book TO volunteer_user;
--   REVOKE INSERT, UPDATE, DELETE ON book FROM volunteer_user;
-- B5. Transactions (TCL)
-- ROLLBACK: the new loan is undone
BEGIN TRANSACTION;
```

_0 row(s) affected_


```sql
INSERT INTO loan (loan_id, book_id, member_id, issue_date, due_date)
VALUES (26, 4, 20, '2026-12-18', '2027-01-01');
```

_1 row(s) affected_


```sql
SELECT loan_id, book_id, member_id, status FROM loan WHERE loan_id = 26;   -- 1 row inside the transaction
```

| loan_id | book_id | member_id | status |
|---|---|---|---|
| 26 | 4 | 20 | Issued |


```sql
ROLLBACK;
```

_0 row(s) affected_


```sql
SELECT COUNT(*) AS loan_26_rows FROM loan WHERE loan_id = 26;               -- 0: the row is gone
```

| loan_26_rows |
|---|
| 0 |


```sql
-- COMMIT: the new loan is kept
BEGIN TRANSACTION;
```

_0 row(s) affected_


```sql
INSERT INTO loan (loan_id, book_id, member_id, issue_date, due_date)
VALUES (26, 4, 20, '2026-12-18', '2027-01-01');
```

_1 row(s) affected_


```sql
COMMIT;
```

_0 row(s) affected_


```sql
SELECT loan_id, book_id, member_id, issue_date, due_date, status FROM loan WHERE loan_id = 26;   -- 1 row, saved
```

| loan_id | book_id | member_id | issue_date | due_date | status |
|---|---|---|---|---|---|
| 26 | 4 | 20 | 2026-12-18 | 2027-01-01 | Issued |


## PART C - Queries and data manipulation

```sql
-- C1. All Fiction books, most expensive first
SELECT title, genre, price
FROM book
WHERE genre = 'Fiction'
ORDER BY price DESC;
```

| title | genre | price |
|---|---|---|
| The Glass Cartographer | Fiction | 499.0 |
| Echoes of the Old Bazaar | Fiction | 425.0 |
| The Monsoon Archive | Fiction | 399.0 |
| Midnight at Platform Six | Fiction | 199.0 |


```sql
-- C2. Distinct genres and distinct branch cities
SELECT DISTINCT genre FROM book ORDER BY genre;
```

| genre |
|---|
| Biography |
| Children |
| Fiction |
| History |
| Non-Fiction |
| Science |
| Technology |


```sql
SELECT DISTINCT city FROM branch ORDER BY city;
```

| city |
|---|
| Bengaluru |
| Hyderabad |
| Pune |


```sql
-- C3. Books priced between 300 and 800 whose title contains the word "the"
SELECT title, price
FROM book
WHERE price BETWEEN 300 AND 800
  AND title LIKE '%the%'
ORDER BY price;
```

| title | price |
|---|---|
| Coding the Commons | 349.0 |
| The Monsoon Archive | 399.0 |
| The Algorithm Garden | 399.0 |
| Echoes of the Old Bazaar | 425.0 |
| The Glass Cartographer | 499.0 |
| Northern Lights Field Notes | 575.0 |
| The Quiet Orbit | 625.0 |
| Forts of the Deccan | 799.0 |


```sql
-- C4. Premium members whose membership ends this year
SELECT member_name, membership_type, membership_end
FROM member
WHERE membership_type IN ('Premium')
  AND strftime('%Y', membership_end) = strftime('%Y', 'now');
```

| member_name | membership_type | membership_end |
|---|---|---|
| Farhan Siddiqui | Premium | 2026-12-31 |
| Tanvi Shetty | Premium | 2026-12-31 |


```sql
-- C5. Loans not returned and past the due date
SELECT loan_id, book_id, member_id, issue_date, due_date, status
FROM loan
WHERE return_date IS NULL
  AND due_date < date('now')
ORDER BY due_date;
```

| loan_id | book_id | member_id | issue_date | due_date | status |
|---|---|---|---|---|---|
| 23 | 8 | 10 | 2026-11-15 | 2026-11-29 | Issued |
| 25 | 6 | 8 | 2026-11-18 | 2026-12-02 | Issued |
| 22 | 7 | 5 | 2026-11-25 | 2026-12-09 | Issued |
| 21 | 2 | 1 | 2026-11-20 | 2026-12-11 | Issued |
| 24 | 13 | 4 | 2026-11-20 | 2026-12-11 | Issued |


```sql
-- C6. Mark those loans as Overdue
UPDATE loan
SET status = 'Overdue'
WHERE return_date IS NULL
  AND due_date < date('now')
  AND status = 'Issued';
```

_5 row(s) affected_


```sql
SELECT loan_id, due_date, status FROM loan WHERE status = 'Overdue' ORDER BY loan_id;
```

| loan_id | due_date | status |
|---|---|---|
| 21 | 2026-12-11 | Overdue |
| 22 | 2026-12-09 | Overdue |
| 23 | 2026-11-29 | Overdue |
| 24 | 2026-12-11 | Overdue |
| 25 | 2026-12-02 | Overdue |


```sql
-- C7. Extend one member's membership by one year
SELECT member_id, member_name, membership_end FROM member WHERE member_id = 13;
```

| member_id | member_name | membership_end |
|---|---|---|
| 13 | Tanvi Shetty | 2026-12-31 |


```sql
UPDATE member
SET membership_end = date(membership_end, '+1 year')
WHERE member_id = 13;
```

_1 row(s) affected_


```sql
SELECT member_id, member_name, membership_end FROM member WHERE member_id = 13;
```

| member_id | member_name | membership_end |
|---|---|---|
| 13 | Tanvi Shetty | 2027-12-31 |


```sql
-- C8. Delete a member who has no loans
SELECT m.member_id, m.member_name, COUNT(l.loan_id) AS loans
FROM member m
LEFT JOIN loan l ON l.member_id = m.member_id
WHERE m.member_id = 18
GROUP BY m.member_id;
```

| member_id | member_name | loans |
|---|---|---|
| 18 | Omkar Patil | 0 |


```sql
DELETE FROM member
WHERE member_id = 18
  AND NOT EXISTS (SELECT 1 FROM loan WHERE loan.member_id = member.member_id);
```

_1 row(s) affected_


```sql
SELECT COUNT(*) AS member_18_rows FROM member WHERE member_id = 18;   -- 0
```

| member_18_rows |
|---|
| 0 |


```sql
-- EXPECTED ERROR: FOREIGN KEY constraint failed (member 1 still has loans)
DELETE FROM member WHERE member_id = 1;
```

**Error:** `FOREIGN KEY constraint failed`


## PART D - SQL functions and joins

```sql
-- D1. Total number of books, and books per genre
SELECT COUNT(*) AS total_books FROM book;
```

| total_books |
|---|
| 15 |


```sql
SELECT genre, COUNT(*) AS books
FROM book
GROUP BY genre
ORDER BY books DESC, genre;
```

| genre | books |
|---|---|
| Fiction | 4 |
| Science | 3 |
| Children | 2 |
| History | 2 |
| Non-Fiction | 2 |
| Biography | 1 |
| Technology | 1 |


```sql
-- D2. Total stock value per branch (price x total copies)
SELECT br.branch_name, SUM(b.price * b.total_copies) AS stock_value
FROM branch br
JOIN book b ON b.branch_id = br.branch_id
GROUP BY br.branch_id
ORDER BY stock_value DESC;
```

| branch_name | stock_value |
|---|---|
| Central Branch | 6832.0 |
| Riverside Branch | 4891.0 |
| Lakeside Branch | 4146.0 |


```sql
-- D3. Average, cheapest and most expensive price per genre
SELECT genre,
       ROUND(AVG(price), 2) AS avg_price,
       MIN(price)           AS min_price,
       MAX(price)           AS max_price
FROM book
GROUP BY genre
ORDER BY genre;
```

| genre | avg_price | min_price | max_price |
|---|---|---|---|
| Biography | 699.0 | 699.0 | 699.0 |
| Children | 274.0 | 249.0 | 299.0 |
| Fiction | 380.5 | 199.0 | 499.0 |
| History | 674.0 | 549.0 | 799.0 |
| Non-Fiction | 374.5 | 299.0 | 450.0 |
| Science | 533.0 | 399.0 | 625.0 |
| Technology | 349.0 | 349.0 | 349.0 |


```sql
-- D4. Genres with more than 3 books
SELECT genre, COUNT(*) AS books
FROM book
GROUP BY genre
HAVING COUNT(*) > 3;
```

| genre | books |
|---|---|
| Fiction | 4 |


```sql
-- D5. INNER JOIN: book, author and branch
SELECT b.title, a.author_name, br.branch_name
FROM book b
INNER JOIN author a  ON a.author_id  = b.author_id
INNER JOIN branch br ON br.branch_id = b.branch_id
ORDER BY b.title;
```

| title | author_name | branch_name |
|---|---|---|
| A Life in Ledgers | Tomas Lindqvist | Central Branch |
| Coding the Commons | Tomas Lindqvist | Central Branch |
| Echoes of the Old Bazaar | Arjun Rao | Riverside Branch |
| Forts of the Deccan | Arjun Rao | Lakeside Branch |
| Little Lantern Tales | Grace Okafor | Riverside Branch |
| Midnight at Platform Six | Meera Kulkarni | Riverside Branch |
| Northern Lights Field Notes | Tomas Lindqvist | Riverside Branch |
| Practical Data Habits | Grace Okafor | Central Branch |
| Rivers of Brass | Arjun Rao | Central Branch |
| Salt and Cardamom | Meera Kulkarni | Lakeside Branch |
| The Algorithm Garden | Elena Whitfield | Lakeside Branch |
| The Glass Cartographer | Elena Whitfield | Riverside Branch |
| The Monsoon Archive | Meera Kulkarni | Central Branch |
| The Paper Kite Club | Grace Okafor | Central Branch |
| The Quiet Orbit | Elena Whitfield | Lakeside Branch |


```sql
-- D6. INNER JOIN across three tables: every loan with member and book
SELECT m.member_name, b.title, l.issue_date, l.due_date
FROM loan l
INNER JOIN member m ON m.member_id = l.member_id
INNER JOIN book b   ON b.book_id   = l.book_id
ORDER BY l.issue_date;
```

| member_name | title | issue_date | due_date |
|---|---|---|---|
| Aarav Mehta | The Monsoon Archive | 2026-09-01 | 2026-09-22 |
| Priya Nair | Rivers of Brass | 2026-09-05 | 2026-09-19 |
| Rohan Deshpande | The Quiet Orbit | 2026-09-10 | 2026-09-24 |
| Sneha Iyer | A Life in Ledgers | 2026-09-15 | 2026-10-06 |
| Kabir Malhotra | Salt and Cardamom | 2026-10-01 | 2026-10-15 |
| Ananya Joshi | The Glass Cartographer | 2026-10-03 | 2026-10-17 |
| Farhan Siddiqui | Coding the Commons | 2026-10-05 | 2026-10-26 |
| Ishita Banerjee | Forts of the Deccan | 2026-10-10 | 2026-10-24 |
| Vihaan Reddy | The Paper Kite Club | 2026-10-12 | 2026-11-02 |
| Meghna Pillai | The Algorithm Garden | 2026-10-20 | 2026-11-03 |
| Diya Kapoor | Little Lantern Tales | 2026-11-01 | 2026-11-15 |
| Tanvi Shetty | Northern Lights Field Notes | 2026-11-05 | 2026-11-26 |
| Meghna Pillai | Forts of the Deccan | 2026-11-15 | 2026-11-29 |
| Ishita Banerjee | Salt and Cardamom | 2026-11-18 | 2026-12-02 |
| Aarav Mehta | Rivers of Brass | 2026-11-20 | 2026-12-11 |
| Sneha Iyer | The Algorithm Garden | 2026-11-20 | 2026-12-11 |
| Kabir Malhotra | The Glass Cartographer | 2026-11-25 | 2026-12-09 |
| Arnav Gupta | The Paper Kite Club | 2026-12-05 | 2026-12-19 |
| Zoya Qureshi | The Quiet Orbit | 2026-12-08 | 2026-12-22 |
| Daniel Fernandes | The Monsoon Archive | 2026-12-10 | 2026-12-24 |
| Rohan Deshpande | Midnight at Platform Six | 2026-12-11 | 2026-12-25 |
| Nikhil Chawla | A Life in Ledgers | 2026-12-12 | 2027-01-02 |
| Ananya Joshi | Little Lantern Tales | 2026-12-14 | 2026-12-28 |
| Leah D'Souza | Coding the Commons | 2026-12-15 | 2027-01-05 |
| Priya Nair | Echoes of the Old Bazaar | 2026-12-16 | 2026-12-30 |
| Karan Bhatia | Little Lantern Tales | 2026-12-18 | 2027-01-01 |


```sql
-- D7. LEFT JOIN: books that have never been borrowed
SELECT b.title
FROM book b
LEFT JOIN loan l ON l.book_id = b.book_id
WHERE l.loan_id IS NULL;
```

| title |
|---|
| Practical Data Habits |


```sql
-- D8. LEFT JOIN: members who have never borrowed a book
SELECT m.member_name
FROM member m
LEFT JOIN loan l ON l.member_id = m.member_id
WHERE l.loan_id IS NULL;
```

| member_name |
|---|
| Riya Sen |


```sql
-- D9. Loans per member, highest first, only members with 2 or more loans
SELECT m.member_name, COUNT(l.loan_id) AS loans
FROM member m
JOIN loan l ON l.member_id = m.member_id
GROUP BY m.member_id
HAVING COUNT(l.loan_id) >= 2
ORDER BY loans DESC, m.member_name;
```

| member_name | loans |
|---|---|
| Aarav Mehta | 2 |
| Ananya Joshi | 2 |
| Ishita Banerjee | 2 |
| Kabir Malhotra | 2 |
| Meghna Pillai | 2 |
| Priya Nair | 2 |
| Rohan Deshpande | 2 |
| Sneha Iyer | 2 |


```sql
-- D10. Fine due per overdue loan: days late x rate (Standard Rs 5, Premium Rs 2)
SELECT l.loan_id,
       m.member_name,
       m.membership_type,
       l.due_date,
       CAST(julianday(date('now')) - julianday(l.due_date) AS INTEGER) AS days_late,
       CASE m.membership_type WHEN 'Premium' THEN 2 ELSE 5 END       AS rate_per_day,
       CAST(julianday(date('now')) - julianday(l.due_date) AS INTEGER)
         * CASE m.membership_type WHEN 'Premium' THEN 2 ELSE 5 END   AS fine_due
FROM loan l
JOIN member m ON m.member_id = l.member_id
WHERE l.return_date IS NULL
  AND l.due_date < date('now')
ORDER BY fine_due DESC;
```

| loan_id | member_name | membership_type | due_date | days_late | rate_per_day | fine_due |
|---|---|---|---|---|---|---|
| 23 | Meghna Pillai | Standard | 2026-11-29 | 19 | 5 | 95 |
| 25 | Ishita Banerjee | Standard | 2026-12-02 | 16 | 5 | 80 |
| 22 | Kabir Malhotra | Standard | 2026-12-09 | 9 | 5 | 45 |
| 21 | Aarav Mehta | Premium | 2026-12-11 | 7 | 2 | 14 |
| 24 | Sneha Iyer | Premium | 2026-12-11 | 7 | 2 | 14 |
