-- ShelfWise Community Library - schema (SQLite)
-- Run first. Creates the five tables with all keys and constraints.

PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS loan;
DROP TABLE IF EXISTS book;
DROP TABLE IF EXISTS member;
DROP TABLE IF EXISTS author;
DROP TABLE IF EXISTS branch;

-- A branch holds many books.
CREATE TABLE branch (
    branch_id     INTEGER PRIMARY KEY,
    branch_name   TEXT    NOT NULL UNIQUE,
    city          TEXT    NOT NULL,
    phone         TEXT,
    opening_year  INTEGER CHECK (opening_year BETWEEN 1900 AND 2100)
);

-- An author can write many books.
CREATE TABLE author (
    author_id     INTEGER PRIMARY KEY,
    author_name   TEXT    NOT NULL,
    country       TEXT,
    email         TEXT    UNIQUE
);

-- Each book belongs to exactly one branch and has one main author.
CREATE TABLE book (
    book_id         INTEGER PRIMARY KEY,
    title           TEXT    NOT NULL,
    isbn            TEXT    NOT NULL UNIQUE
                            CHECK (length(isbn) = 13 AND isbn NOT GLOB '*[^0-9]*'),
    genre           TEXT    NOT NULL,
    book_type       TEXT    NOT NULL DEFAULT 'Print'
                            CHECK (book_type IN ('Print', 'E-Book')),
    price           REAL    NOT NULL CHECK (price > 0),
    published_date  TEXT,
    total_copies    INTEGER NOT NULL CHECK (total_copies >= 1),
    branch_id       INTEGER NOT NULL REFERENCES branch (branch_id),
    author_id       INTEGER REFERENCES author (author_id) ON DELETE SET NULL
);

CREATE TABLE member (
    member_id         INTEGER PRIMARY KEY,
    member_name       TEXT NOT NULL,
    email             TEXT NOT NULL UNIQUE,
    phone             TEXT,
    date_of_birth     TEXT NOT NULL,
    membership_type   TEXT NOT NULL CHECK (membership_type IN ('Standard', 'Premium')),
    membership_start  TEXT NOT NULL,
    membership_end    TEXT NOT NULL,
    guardian_name     TEXT,
    guardian_phone    TEXT,
    CHECK (membership_end > membership_start)
);

-- Loan resolves the many-to-many between member and book.
CREATE TABLE loan (
    loan_id      INTEGER PRIMARY KEY,
    book_id      INTEGER NOT NULL REFERENCES book (book_id),
    member_id    INTEGER NOT NULL REFERENCES member (member_id),
    issue_date   TEXT    NOT NULL,
    due_date     TEXT    NOT NULL,
    return_date  TEXT,
    status       TEXT    NOT NULL DEFAULT 'Issued'
                         CHECK (status IN ('Issued', 'Returned', 'Overdue')),
    CHECK (due_date > issue_date),
    CHECK (return_date IS NULL OR return_date >= issue_date)
);

CREATE INDEX idx_book_branch  ON book (branch_id);
CREATE INDEX idx_book_author  ON book (author_id);
CREATE INDEX idx_loan_book    ON loan (book_id);
CREATE INDEX idx_loan_member  ON loan (member_id);
