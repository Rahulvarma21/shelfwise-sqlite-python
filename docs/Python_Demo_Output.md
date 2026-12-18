# Python demo output

Python 3.10+ is required (no third-party packages).

## Part F – `library.py`

Run: `python library.py`

```text
1. Objects created
  PrintedBook B105: A Life in Ledgers
  EBook B114: Midnight at Platform Six
  Magazine M001: ShelfWise Monthly
  Member M01: Aarav Mehta (Premium, aarav.mehta@example.com)

2. Encapsulation - issuing copies
  Available copies of 'A Life in Ledgers': 1
  Issued 'A Life in Ledgers'. Copies left: 0
  Cannot issue 'A Life in Ledgers': no copies available.
  Available copies now: 0
  Returned 'A Life in Ledgers'. Copies left: 1

3. Encapsulation - email setter
  Rejected email 'aarav.mehta.example.com': it must contain '@'.
  Email is still: aarav.mehta@example.com
  Email updated to: aarav.m@example.com

4. Polymorphism - one loop, 5 days late
  Standard member:
    PrintedBook  A Life in Ledgers          loan days = 14   fine = Rs 25
    EBook        Midnight at Platform Six   loan days = 14   fine = Rs 0
    Magazine     ShelfWise Monthly          loan days =  7   fine = Rs 5
  Premium member:
    PrintedBook  A Life in Ledgers          loan days = 21   fine = Rs 10
    EBook        Midnight at Platform Six   loan days = 14   fine = Rs 0
    Magazine     ShelfWise Monthly          loan days =  7   fine = Rs 5

5. Abstraction - LibraryItem cannot be created directly
  TypeError: Can't instantiate abstract class LibraryItem without an implementation for abstract methods 'calculate_fine', 'get_loan_days'
```

### Where each principle is

| Principle | In `library.py` | Shown in output |
|---|---|---|
| **Abstraction** | `LibraryItem(ABC)` with `title`, `item_id` and abstract `get_loan_days()` / `calculate_fine()` | Section 5: `LibraryItem` cannot be instantiated |
| **Inheritance** | `PrintedBook`, `EBook`, `Magazine` extend `LibraryItem` and call `super().__init__()`; each adds `copies` / `file_format` / `issue_number` | Section 1: objects created |
| **Encapsulation** | `PrintedBook.__available_copies` with `issue_copy()`, `return_copy()`, `get_available_copies()`; `Member.__email` with a property getter and a setter that requires `@` | Sections 2 and 3: refused issue at 0 copies; bad email rejected |
| **Polymorphism** | Each subclass overrides `get_loan_days()` and `calculate_fine()`; one loop calls them on a list of mixed items | Section 4: 5 days late gives Rs 25 / 10 (printed), Rs 0 (e-book), Rs 5 (magazine) |

## Part E – `oop_intro.py`

Run: `python oop_intro.py`

```text
Procedural version
  Standard, 9 days late : 45
  Premium,  7 days late : 14

Object-oriented version
  Loan 22 (Kabir Malhotra, Standard): 9 days late, fine Rs 45
  Loan 21 (Aarav Mehta, Premium): 7 days late, fine Rs 14

Three Member objects
  M01 | Aarav Mehta      | aarav.mehta@example.com     | Premium  | ends 2027-03-31 | Active | 21 loan days
  M02 | Priya Nair       | priya.nair@example.com      | Standard | ends 2027-01-14 | Active | 14 loan days
  M17 | Riya Sen         | riya.sen@example.com        | Standard | ends 2026-09-30 | Expired | 14 loan days
```