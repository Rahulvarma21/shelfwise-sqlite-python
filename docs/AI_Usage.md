# AI usage note

AI tool used: **Claude Code** (VS Code extension), as allowed by the assessment. Every AI-assisted part is listed below with the prompt used and what I checked or changed.

| # | Part | Prompt used | What the AI produced | What I checked / changed |
|---|---|---|---|---|
| 1 | Set-up | "Yes, start Question 2" (plus choices: DB Browser for SQLite; local git repo) | Repository layout and README | Compared the repo layout and README with the spec |
| 2 | Part B | Same session | `schema.sql`: 5 tables with PRIMARY/FOREIGN/UNIQUE keys, NOT NULL, CHECK and DEFAULT constraints | Ran schema.sql in DB Browser and checked the tables and constraints |
| 3 | Part C data | Same session | `data.sql`: fictional data reused from my Question 1 Salesforce data (3 branches, 5 authors, 15 books, 20 members, 25 loans) | Checked that data.sql matches my Q1 data and covers every query |
| 4 | Parts B–D | Same session | `queries.sql`: failing inserts, ALTER TABLE, DROP/DELETE demo, GRANT/REVOKE, transactions, queries C1–C8 and D1–D10; every statement was test-run and the output saved in `Query_Output.md` | Ran the queries in DB Browser, compared them with Query_Output.md, and took screenshots for B1–B3, C1–C8a and D1–D10 |
| 5 | Parts A, B | Same session | `Part_A_Database_Concepts.md`, `Part_B_Constraints_and_Commands.md` (explanations and command-type table) | Read the Part A/B explanations and the command-type table |
| 6 | Parts E, F | Same session | `oop_intro.py`, `library.py`, `Part_E_OOP.md`, `Python_Demo_Output.md` | Ran oop_intro.py and library.py and checked the output |
