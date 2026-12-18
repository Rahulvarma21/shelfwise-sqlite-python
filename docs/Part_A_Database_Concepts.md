# Part A – Database Fundamentals & Concepts

## A.1 Key terms

| Term | Meaning | ShelfWise example |
|---|---|---|
| **Database** | An organised, persistent collection of related data that can be stored, searched and updated. | `shelfwise.db` holding branches, authors, books, members and loans. |
| **DBMS** | Database Management System – software that stores data and lets users create, read, update and delete it, with security, backup and concurrency control. Data need not be related (e.g. file or key-value stores). | SQLite, MongoDB, Redis. |
| **RDBMS** | A DBMS that stores data in **tables** with relationships enforced by **keys**, and is queried with SQL. It adds integrity rules (primary keys, foreign keys, constraints) and transactions (ACID). | SQLite, PostgreSQL, MySQL, Oracle. |
| **Table** | One entity type, stored as rows and columns. | `book`, `member`, `loan`. |
| **Row (record)** | One instance of the entity. | The row for *The Monsoon Archive*. |
| **Column (field)** | One attribute, with a data type, shared by every row. | `isbn`, `price`, `due_date`. |

**DBMS vs RDBMS in one line:** every RDBMS is a DBMS, but an RDBMS also guarantees the relationships between tables (a loan cannot point to a member who does not exist), which ShelfWise needs.

## A.2 Keys

| Table | Primary key | Foreign keys | Unique keys | Candidate keys |
|---|---|---|---|---|
| `branch` | `branch_id` | – | `branch_name` | `branch_id`, `branch_name` |
| `author` | `author_id` | – | `email` | `author_id`, `email` |
| `book` | `book_id` | `branch_id` → `branch`, `author_id` → `author` | `isbn` | `book_id`, `isbn` |
| `member` | `member_id` | – | `email` | `member_id`, `email` |
| `loan` | `loan_id` | `book_id` → `book`, `member_id` → `member` | – | `loan_id`; also (`book_id`, `member_id`, `issue_date`) |

- **Primary key:** the one column chosen to identify a row. A surrogate integer is used everywhere, so it never changes even if an ISBN or email is corrected.
- **Foreign key:** a column that must match a primary key in another table. It is how the relationships below are enforced.
- **Unique key:** a column that must not repeat but is not the primary key – ISBN and member email.
- **Candidate key:** any column (or set of columns) that could serve as the primary key. ISBN could identify a book and email could identify a member, but they are kept as unique keys instead.

## A.3 Relationships

| Relationship | Type | How it is stored |
|---|---|---|
| Branch → Book | **One-to-many** | `book.branch_id` (NOT NULL – every book belongs to exactly one branch) |
| Author → Book | **One-to-many** | `book.author_id` (nullable – one main author; the book stays if the author is removed) |
| Member ↔ Book | **Many-to-many** | Through the `loan` table |
| Member → Loan | One-to-many | `loan.member_id` |
| Book → Loan | One-to-many | `loan.book_id` |

There is no one-to-one relationship in this design. (An example would be a member and a single library card.)

**How Loan handles many-to-many:** a relational table cannot hold a list of books inside a member row, or a list of members inside a book row. The `loan` table is a **junction (associative) table**: each row links one member to one book through two foreign keys. One member can therefore appear in many loan rows, and one book can too. This splits the many-to-many into two one-to-many relationships. The junction table also stores facts that belong to the borrowing itself – issue date, due date, return date and status – which fit in neither the member nor the book table.

```mermaid
erDiagram
    BRANCH ||--o{ BOOK : holds
    AUTHOR |o--o{ BOOK : writes
    BOOK   ||--o{ LOAN : "is borrowed in"
    MEMBER ||--o{ LOAN : borrows
```
