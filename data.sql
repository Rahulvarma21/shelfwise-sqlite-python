-- ShelfWise Community Library - sample data (SQLite)
-- Run after schema.sql. All names, emails and phone numbers are fictional.

PRAGMA foreign_keys = ON;

INSERT INTO branch (branch_id, branch_name, city, phone, opening_year) VALUES
    (1, 'Central Branch',   'Pune',      '+91 20 4000 1001', 1998),
    (2, 'Lakeside Branch',  'Bengaluru', '+91 80 4000 2002', 2009),
    (3, 'Riverside Branch', 'Hyderabad', '+91 40 4000 3003', 2016);

INSERT INTO author (author_id, author_name, country, email) VALUES
    (1, 'Meera Kulkarni',  'India',          'meera.kulkarni@example.com'),
    (2, 'Arjun Rao',       'India',          'arjun.rao@example.com'),
    (3, 'Elena Whitfield', 'United Kingdom', 'elena.whitfield@example.com'),
    (4, 'Tomas Lindqvist', 'Sweden',         'tomas.lindqvist@example.com'),
    (5, 'Grace Okafor',    'Nigeria',        'grace.okafor@example.com');

INSERT INTO book (book_id, title, isbn, genre, book_type, price, published_date, total_copies, branch_id, author_id) VALUES
    (1,  'The Monsoon Archive',         '9789990000101', 'Fiction',     'Print',  399, '2019-06-14', 3, 1, 1),
    (2,  'Rivers of Brass',             '9789990000102', 'History',     'Print',  549, '2017-03-02', 2, 1, 2),
    (3,  'The Quiet Orbit',             '9789990000103', 'Science',     'Print',  625, '2021-09-20', 2, 2, 3),
    (4,  'Little Lantern Tales',        '9789990000104', 'Children',    'Print',  249, '2020-11-05', 4, 3, 5),
    (5,  'A Life in Ledgers',           '9789990000105', 'Biography',   'Print',  699, '2015-01-30', 1, 1, 4),
    (6,  'Salt and Cardamom',           '9789990000106', 'Non-Fiction', 'Print',  450, '2022-04-18', 2, 2, 1),
    (7,  'The Glass Cartographer',      '9789990000107', 'Fiction',     'Print',  499, '2018-08-08', 3, 3, 3),
    (8,  'Forts of the Deccan',         '9789990000108', 'History',     'Print',  799, '2016-12-01', 1, 2, 2),
    (9,  'The Paper Kite Club',         '9789990000109', 'Children',    'Print',  299, '2023-02-14', 3, 1, 5),
    (10, 'Northern Lights Field Notes', '9789990000110', 'Science',     'Print',  575, '2020-05-22', 2, 3, 4),
    (11, 'Echoes of the Old Bazaar',    '9789990000111', 'Fiction',     'Print',  425, '2024-07-11', 2, 3, 2),
    (12, 'Coding the Commons',          '9789990000112', 'Technology',  'E-Book', 349, '2023-10-03', 5, 1, 4),
    (13, 'The Algorithm Garden',        '9789990000113', 'Science',     'E-Book', 399, '2022-01-19', 3, 2, 3),
    (14, 'Midnight at Platform Six',    '9789990000114', 'Fiction',     'E-Book', 199, '2025-03-27', 2, 3, 1),
    (15, 'Practical Data Habits',       '9789990000115', 'Non-Fiction', 'E-Book', 299, '2024-09-09', 4, 1, 5);

INSERT INTO member (member_id, member_name, email, phone, date_of_birth, membership_type, membership_start, membership_end, guardian_name, guardian_phone) VALUES
    (1,  'Aarav Mehta',      'aarav.mehta@example.com',      '+91 98000 10001', '1988-02-11', 'Premium',  '2026-04-01', '2027-03-31', NULL, NULL),
    (2,  'Priya Nair',       'priya.nair@example.com',       '+91 98000 10002', '1995-06-23', 'Standard', '2026-01-15', '2027-01-14', NULL, NULL),
    (3,  'Rohan Deshpande',  'rohan.deshpande@example.com',  '+91 98000 10003', '1979-11-02', 'Standard', '2026-06-01', '2027-05-31', NULL, NULL),
    (4,  'Sneha Iyer',       'sneha.iyer@example.com',       '+91 98000 10004', '1992-08-17', 'Premium',  '2026-09-01', '2027-08-31', NULL, NULL),
    (5,  'Kabir Malhotra',   'kabir.malhotra@example.com',   '+91 98000 10005', '2001-04-05', 'Standard', '2026-03-10', '2027-03-09', NULL, NULL),
    (6,  'Ananya Joshi',     'ananya.joshi@example.com',     '+91 98000 10006', '2015-03-10', 'Standard', '2026-05-01', '2027-04-30', 'Sunil Joshi',   '+91 90000 20006'),
    (7,  'Vihaan Reddy',     'vihaan.reddy@example.com',     '+91 98000 10007', '2016-07-22', 'Premium',  '2026-07-01', '2027-06-30', 'Lakshmi Reddy', '+91 90000 20007'),
    (8,  'Ishita Banerjee',  'ishita.banerjee@example.com',  '+91 98000 10008', '1985-12-29', 'Standard', '2026-02-01', '2027-01-31', NULL, NULL),
    (9,  'Farhan Siddiqui',  'farhan.siddiqui@example.com',  '+91 98000 10009', '1970-05-14', 'Premium',  '2026-06-01', '2026-12-31', NULL, NULL),
    (10, 'Meghna Pillai',    'meghna.pillai@example.com',    '+91 98000 10010', '1999-09-09', 'Standard', '2026-08-15', '2027-08-14', NULL, NULL),
    (11, 'Diya Kapoor',      'diya.kapoor@example.com',      '+91 98000 10011', '2017-01-05', 'Standard', '2026-06-10', '2027-06-09', 'Neha Kapoor',   '+91 90000 20011'),
    (12, 'Arnav Gupta',      'arnav.gupta@example.com',      '+91 98000 10012', '2018-09-30', 'Standard', '2026-11-01', '2027-10-31', 'Vikram Gupta',  '+91 90000 20012'),
    (13, 'Tanvi Shetty',     'tanvi.shetty@example.com',     '+91 98000 10013', '1990-03-03', 'Premium',  '2026-01-01', '2026-12-31', NULL, NULL),
    (14, 'Daniel Fernandes', 'daniel.fernandes@example.com', '+91 98000 10014', '1983-07-19', 'Standard', '2026-04-20', '2027-04-19', NULL, NULL),
    (15, 'Zoya Qureshi',     'zoya.qureshi@example.com',     '+91 98000 10015', '2004-10-27', 'Standard', '2026-09-15', '2027-09-14', NULL, NULL),
    (16, 'Nikhil Chawla',    'nikhil.chawla@example.com',    '+91 98000 10016', '1966-01-08', 'Premium',  '2026-05-15', '2027-05-14', NULL, NULL),
    (17, 'Riya Sen',         'riya.sen@example.com',         '+91 98000 10017', '1997-02-21', 'Standard', '2025-10-01', '2026-09-30', NULL, NULL),
    (18, 'Omkar Patil',      'omkar.patil@example.com',      '+91 98000 10018', '1975-06-06', 'Standard', '2025-12-01', '2026-11-30', NULL, NULL),
    (19, 'Leah D''Souza',    'leah.dsouza@example.com',      '+91 98000 10019', '1993-11-12', 'Premium',  '2026-03-01', '2027-02-28', NULL, NULL),
    (20, 'Karan Bhatia',     'karan.bhatia@example.com',     '+91 98000 10020', '1989-08-25', 'Standard', '2026-12-01', '2027-11-30', NULL, NULL);

-- Returned loans
INSERT INTO loan (loan_id, book_id, member_id, issue_date, due_date, return_date, status) VALUES
    (1,  1,  1,  '2026-09-01', '2026-09-22', '2026-09-14', 'Returned'),
    (2,  2,  2,  '2026-09-05', '2026-09-19', '2026-09-20', 'Returned'),
    (3,  3,  3,  '2026-09-10', '2026-09-24', '2026-09-22', 'Returned'),
    (4,  5,  4,  '2026-09-15', '2026-10-06', '2026-09-28', 'Returned'),
    (5,  6,  5,  '2026-10-01', '2026-10-15', '2026-10-14', 'Returned'),
    (6,  7,  6,  '2026-10-03', '2026-10-17', '2026-10-16', 'Returned'),
    (7,  8,  8,  '2026-10-10', '2026-10-24', '2026-10-30', 'Returned'),
    (8,  9,  7,  '2026-10-12', '2026-11-02', '2026-10-25', 'Returned'),
    (9,  12, 9,  '2026-10-05', '2026-10-26', '2026-10-18', 'Returned'),
    (10, 13, 10, '2026-10-20', '2026-11-03', '2026-11-01', 'Returned'),
    (11, 4,  11, '2026-11-01', '2026-11-15', '2026-11-12', 'Returned'),
    (12, 10, 13, '2026-11-05', '2026-11-26', '2026-11-18', 'Returned');

-- Open loans: status is left out so the DEFAULT 'Issued' is used.
-- Loans 21-25 are already past their due date; queries.sql (Part C 5-6) finds them and marks them Overdue.
INSERT INTO loan (loan_id, book_id, member_id, issue_date, due_date) VALUES
    (13, 1,  14, '2026-12-10', '2026-12-24'),
    (14, 3,  15, '2026-12-08', '2026-12-22'),
    (15, 5,  16, '2026-12-12', '2027-01-02'),
    (16, 9,  12, '2026-12-05', '2026-12-19'),
    (17, 12, 19, '2026-12-15', '2027-01-05'),
    (18, 4,  6,  '2026-12-14', '2026-12-28'),
    (19, 11, 2,  '2026-12-16', '2026-12-30'),
    (20, 14, 3,  '2026-12-11', '2026-12-25'),
    (21, 2,  1,  '2026-11-20', '2026-12-11'),
    (22, 7,  5,  '2026-11-25', '2026-12-09'),
    (23, 8,  10, '2026-11-15', '2026-11-29'),
    (24, 13, 4,  '2026-11-20', '2026-12-11'),
    (25, 6,  8,  '2026-11-18', '2026-12-02');
