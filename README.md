# ShelfWise Community Library – Database & Python Back-Office

Question 2 of the ShelfWise mini project: a relational database (SQLite) and a Python object model for a community library with three branches that lends printed books and e-books to members.

All data is fictional.

## Repository contents

| File | Purpose |
|---|---|
| [`schema.sql`](schema.sql) | Creates the five tables – `branch`, `author`, `book`, `member`, `loan` – with all keys and constraints |
| [`data.sql`](data.sql) | Sample data: 3 branches, 5 authors, 15 books, 20 members, 25 loans |
| [`queries.sql`](queries.sql) | Part B demos (constraint failures, ALTER, DROP/DELETE, GRANT/REVOKE, transactions), Part C queries and updates, Part D functions and joins |
| [`oop_intro.py`](oop_intro.py) | Part E – procedural vs OOP late-fine calculation, three `Member` objects |
| [`library.py`](library.py) | Part F – abstraction, inheritance, encapsulation and polymorphism, with a demo |
| [`docs/`](docs/) | Written answers, query output, screenshots, Python output and AI usage note |

### docs/

| Document | Contents |
|---|---|
| [Part A – Database concepts](docs/Part_A_Database_Concepts.md) | Database, DBMS vs RDBMS, keys, relationships, ER diagram |
| [Part B – Constraints & commands](docs/Part_B_Constraints_and_Commands.md) | Constraint list, failing inserts, ALTER, DROP vs DELETE vs TRUNCATE, command-type table, GRANT/REVOKE, transactions |
| [Query output](docs/Query_Output.md) | Every statement in `queries.sql` with its result |
| [Screenshots](docs/screenshots/) | DB Browser for SQLite screenshots of the query results |
| [Part E – OOP](docs/Part_E_OOP.md) | Procedural vs OOP, the two fine versions, ShelfWise class map |
| [Python demo output](docs/Python_Demo_Output.md) | Output of `library.py` and `oop_intro.py` |
| [AI usage note](docs/AI_Usage.md) | What was AI-assisted, the prompts, and what I checked |

## Data model

```mermaid
erDiagram
    BRANCH ||--o{ BOOK : holds
    AUTHOR |o--o{ BOOK : writes
    BOOK   ||--o{ LOAN : "is borrowed in"
    MEMBER ||--o{ LOAN : borrows
```

`loan` is the junction table that turns the many-to-many between members and books into two one-to-many relationships.

## How to run

### SQL (DB Browser for SQLite)

1. **New Database** → save as `shelfwise.db` (this file is not committed).
2. Check that **Edit → Preferences → Database → Foreign keys** is ticked.
3. **Execute SQL** tab → open `schema.sql` → **Execute all** (F5) → **Write Changes** (Ctrl+S).
4. Open `data.sql` → **Execute all** → **Write Changes**.
5. Open `queries.sql` and run it **one section at a time**: select the statements and press **Ctrl+Return**.
   - Statements marked `EXPECTED ERROR` fail on purpose. Run each one on its own (**Shift+F5**, execute current line) to see the error. *Execute all* stops at the first error.
   - Before the transaction section (B5), click **Write Changes** so DB Browser has no pending changes.

The same files also run with the `sqlite3` command-line tool:

```
sqlite3 shelfwise.db < schema.sql
sqlite3 shelfwise.db < data.sql
sqlite3 shelfwise.db < queries.sql
```

To start again from clean data, re-run `schema.sql` and `data.sql`. `schema.sql` drops and recreates the tables.

Queries that use `date('now')` (C4, C5, C6, D10) depend on the day they are run. The results in `docs/` were produced on 2026-12-18.

### Python

Python 3.10 or newer, standard library only:

```
python oop_intro.py
python library.py
```

## Business rules covered

- A branch holds many books; each book belongs to exactly one branch (`book.branch_id NOT NULL`).
- An author writes many books; a book has one main author (`book.author_id`).
- Members borrow many books over time through `loan`.
- ISBN is unique and exactly 13 digits (`UNIQUE` + `CHECK`).
- Standard: 14 days, Rs 5/day late. Premium: 21 days, Rs 2/day late (query D10, `PrintedBook`, `Loan`).
- A book can only be issued when a copy is available (`PrintedBook.issue_copy()`).
- Deleting a member who has loans is blocked by the foreign key (query C8).
