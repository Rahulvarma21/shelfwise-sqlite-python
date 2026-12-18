-- ShelfWise Community Library - queries (SQLite)
-- Run after schema.sql and data.sql, section by section, in order.
-- Statements marked "EXPECTED ERROR" fail on purpose: run them one at a time.
-- Dates are compared with date('now'), so overdue results depend on the day you run them.

PRAGMA foreign_keys = ON;


-- =====================================================================
-- PART B - Constraints and SQL command types
-- =====================================================================

-- B1. Three inserts that fail because of a constraint

-- EXPECTED ERROR: UNIQUE constraint failed: book.isbn
INSERT INTO book (title, isbn, genre, price, total_copies, branch_id, author_id)
VALUES ('Duplicate Monsoon', '9789990000101', 'Fiction', 350, 1, 1, 1);

-- EXPECTED ERROR: CHECK constraint failed: price > 0
INSERT INTO book (title, isbn, genre, price, total_copies, branch_id, author_id)
VALUES ('Free Book', '9789990000199', 'Fiction', 0, 1, 1, 1);

-- EXPECTED ERROR: FOREIGN KEY constraint failed (member 99 does not exist)
INSERT INTO loan (book_id, member_id, issue_date, due_date)
VALUES (1, 99, '2026-12-18', '2027-01-01');


-- B2. ALTER TABLE: add a column
ALTER TABLE book ADD COLUMN language TEXT NOT NULL DEFAULT 'English';

SELECT book_id, title, language FROM book LIMIT 5;


-- B3. DROP vs DELETE vs TRUNCATE, shown on a throw-away copy of loan
CREATE TABLE loan_archive AS SELECT * FROM loan;
SELECT COUNT(*) AS archive_rows FROM loan_archive;          -- 25

DELETE FROM loan_archive WHERE status = 'Returned';          -- DELETE with WHERE: removes some rows
SELECT COUNT(*) AS archive_rows FROM loan_archive;          -- 13

DELETE FROM loan_archive;                                    -- "TRUNCATE" in SQLite: DELETE without WHERE
SELECT COUNT(*) AS archive_rows FROM loan_archive;          -- 0, but the table still exists

DROP TABLE loan_archive;                                     -- DROP: the table itself is gone
SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'loan_archive';   -- no rows


-- B4. GRANT / REVOKE (DCL) - SQLite has no user accounts, so these are for a
--     server database such as PostgreSQL or MySQL and are not run here:
--
--   CREATE USER volunteer_user WITH PASSWORD '<set-by-dba>';
--   GRANT SELECT ON book TO volunteer_user;
--   REVOKE INSERT, UPDATE, DELETE ON book FROM volunteer_user;


-- B5. Transactions (TCL)

-- ROLLBACK: the new loan is undone
BEGIN TRANSACTION;
INSERT INTO loan (loan_id, book_id, member_id, issue_date, due_date)
VALUES (26, 4, 20, '2026-12-18', '2027-01-01');
SELECT loan_id, book_id, member_id, status FROM loan WHERE loan_id = 26;   -- 1 row inside the transaction
ROLLBACK;
SELECT COUNT(*) AS loan_26_rows FROM loan WHERE loan_id = 26;               -- 0: the row is gone

-- COMMIT: the new loan is kept
BEGIN TRANSACTION;
INSERT INTO loan (loan_id, book_id, member_id, issue_date, due_date)
VALUES (26, 4, 20, '2026-12-18', '2027-01-01');
COMMIT;
SELECT loan_id, book_id, member_id, issue_date, due_date, status FROM loan WHERE loan_id = 26;   -- 1 row, saved


-- =====================================================================
-- PART C - Queries and data manipulation
-- =====================================================================

-- C1. All Fiction books, most expensive first
SELECT title, genre, price
FROM book
WHERE genre = 'Fiction'
ORDER BY price DESC;

-- C2. Distinct genres and distinct branch cities
SELECT DISTINCT genre FROM book ORDER BY genre;

SELECT DISTINCT city FROM branch ORDER BY city;

-- C3. Books priced between 300 and 800 whose title contains the word "the"
SELECT title, price
FROM book
WHERE price BETWEEN 300 AND 800
  AND title LIKE '%the%'
ORDER BY price;

-- C4. Premium members whose membership ends this year
SELECT member_name, membership_type, membership_end
FROM member
WHERE membership_type IN ('Premium')
  AND strftime('%Y', membership_end) = strftime('%Y', 'now');

-- C5. Loans not returned and past the due date
SELECT loan_id, book_id, member_id, issue_date, due_date, status
FROM loan
WHERE return_date IS NULL
  AND due_date < date('now')
ORDER BY due_date;

-- C6. Mark those loans as Overdue
UPDATE loan
SET status = 'Overdue'
WHERE return_date IS NULL
  AND due_date < date('now')
  AND status = 'Issued';

SELECT loan_id, due_date, status FROM loan WHERE status = 'Overdue' ORDER BY loan_id;

-- C7. Extend one member's membership by one year
SELECT member_id, member_name, membership_end FROM member WHERE member_id = 13;

UPDATE member
SET membership_end = date(membership_end, '+1 year')
WHERE member_id = 13;

SELECT member_id, member_name, membership_end FROM member WHERE member_id = 13;

-- C8. Delete a member who has no loans
SELECT m.member_id, m.member_name, COUNT(l.loan_id) AS loans
FROM member m
LEFT JOIN loan l ON l.member_id = m.member_id
WHERE m.member_id = 18
GROUP BY m.member_id;

DELETE FROM member
WHERE member_id = 18
  AND NOT EXISTS (SELECT 1 FROM loan WHERE loan.member_id = member.member_id);

SELECT COUNT(*) AS member_18_rows FROM member WHERE member_id = 18;   -- 0

-- EXPECTED ERROR: FOREIGN KEY constraint failed (member 1 still has loans)
DELETE FROM member WHERE member_id = 1;


-- =====================================================================
-- PART D - SQL functions and joins
-- =====================================================================

-- D1. Total number of books, and books per genre
SELECT COUNT(*) AS total_books FROM book;

SELECT genre, COUNT(*) AS books
FROM book
GROUP BY genre
ORDER BY books DESC, genre;

-- D2. Total stock value per branch (price x total copies)
SELECT br.branch_name, SUM(b.price * b.total_copies) AS stock_value
FROM branch br
JOIN book b ON b.branch_id = br.branch_id
GROUP BY br.branch_id
ORDER BY stock_value DESC;

-- D3. Average, cheapest and most expensive price per genre
SELECT genre,
       ROUND(AVG(price), 2) AS avg_price,
       MIN(price)           AS min_price,
       MAX(price)           AS max_price
FROM book
GROUP BY genre
ORDER BY genre;

-- D4. Genres with more than 3 books
SELECT genre, COUNT(*) AS books
FROM book
GROUP BY genre
HAVING COUNT(*) > 3;

-- D5. INNER JOIN: book, author and branch
SELECT b.title, a.author_name, br.branch_name
FROM book b
INNER JOIN author a  ON a.author_id  = b.author_id
INNER JOIN branch br ON br.branch_id = b.branch_id
ORDER BY b.title;

-- D6. INNER JOIN across three tables: every loan with member and book
SELECT m.member_name, b.title, l.issue_date, l.due_date
FROM loan l
INNER JOIN member m ON m.member_id = l.member_id
INNER JOIN book b   ON b.book_id   = l.book_id
ORDER BY l.issue_date;

-- D7. LEFT JOIN: books that have never been borrowed
SELECT b.title
FROM book b
LEFT JOIN loan l ON l.book_id = b.book_id
WHERE l.loan_id IS NULL;

-- D8. LEFT JOIN: members who have never borrowed a book
SELECT m.member_name
FROM member m
LEFT JOIN loan l ON l.member_id = m.member_id
WHERE l.loan_id IS NULL;

-- D9. Loans per member, highest first, only members with 2 or more loans
SELECT m.member_name, COUNT(l.loan_id) AS loans
FROM member m
JOIN loan l ON l.member_id = m.member_id
GROUP BY m.member_id
HAVING COUNT(l.loan_id) >= 2
ORDER BY loans DESC, m.member_name;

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
