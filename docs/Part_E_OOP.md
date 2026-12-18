# Part E – Introduction to OOP

Code: [`oop_intro.py`](../oop_intro.py). Output: [`Python_Demo_Output.md`](Python_Demo_Output.md).

## E.1 Procedural vs object-oriented programming

**Procedural programming** writes the program as a sequence of steps grouped into functions. Data lives separately, in variables, lists or dictionaries, and is passed into each function that needs it. It suits short scripts and calculations: easy to read top to bottom, but as the program grows, many functions depend on the same data layout. A change to that layout means finding and editing every function that uses it.

**Object-oriented programming** groups the data and the functions that work on it into **objects**. A **class** is the template, and each object is one instance with its own attribute values. Objects are asked to do things through their **methods** (`loan.calculate_fine(today)`) instead of having their data handed to outside functions. Each object protects its own data, and new kinds of objects can reuse or override existing behaviour. That makes larger systems easier to change and extend.

## E.2 "Calculate a late fine" – two versions

**Procedural** – a plain function. The caller must supply every piece of data each time:

```python
def calculate_late_fine(days_late, membership_type):
    if days_late <= 0:
        return 0
    if membership_type == "Premium":
        return days_late * 2
    return days_late * 5
```

**Object-oriented** – a `Loan` keeps its own data and works out its own fine:

```python
class Loan:
    FINE_PER_DAY = {"Standard": 5, "Premium": 2}

    def __init__(self, loan_id, book_title, member_name, membership_type, due_date):
        ...

    def days_late(self, today):
        return max((today - self.due_date).days, 0)

    def calculate_fine(self, today):
        return self.days_late(today) * self.FINE_PER_DAY[self.membership_type]
```

Both give the same results: Kabir (Standard, 9 days late) owes Rs 45, and Aarav (Premium, 7 days late) owes Rs 14.

**Which is easier to extend when a new member type is added?** The OOP version. Adding, for example, a *Student* type at Rs 1 per day is one new entry in `FINE_PER_DAY` (`"Student": 1`), and every loan picks it up. Nothing that calls `calculate_fine()` changes. In the procedural version, the `if` chain has to be edited, and so does every other function that branches on membership type (loan days, renewal limits…). It is easy to miss one. If types later need different *behaviour*, not just a different rate, OOP lets each type become a subclass that overrides one method. Part F does this with `PrintedBook`, `EBook` and `Magazine`.

## E.3 Mapping ShelfWise to classes

| Real-world thing | Class | Attributes | Methods |
|---|---|---|---|
| Branch | `Branch` | `branch_id`, `name`, `city`, `phone`, `opening_year`, `books` | `add_book()`, `total_titles()` |
| Author | `Author` | `author_id`, `name`, `country`, `email` | `books_written()` |
| Book / library item | `LibraryItem` → `PrintedBook`, `EBook`, `Magazine` | `item_id`, `title`, `isbn`, `genre`, `price`, copies / file format / issue number | `get_loan_days()`, `calculate_fine()`, `issue_copy()`, `return_copy()` |
| Member | `Member` | `member_id`, `name`, `email`, `membership_type`, `membership_end`, guardian details | `is_active()`, `loan_days()`, `details()` |
| Loan | `Loan` | `loan_id`, `book`, `member`, `issue_date`, `due_date`, `return_date`, `status` | `days_late()`, `calculate_fine()`, `mark_returned()` |

The classes mirror the database tables: a table becomes a class, a column becomes an attribute, and a row becomes an object. The business rules become methods.

## E.4 Three Member objects

```python
members = [
    Member("M01", "Aarav Mehta", "aarav.mehta@example.com", "Premium",  date(2027, 3, 31)),
    Member("M02", "Priya Nair",  "priya.nair@example.com",  "Standard", date(2027, 1, 14)),
    Member("M17", "Riya Sen",    "riya.sen@example.com",    "Standard", date(2026, 9, 30)),
]
for m in members:
    print(m.details(today))
```

```
M01 | Aarav Mehta      | aarav.mehta@example.com     | Premium  | ends 2027-03-31 | Active | 21 loan days
M02 | Priya Nair       | priya.nair@example.com      | Standard | ends 2027-01-14 | Active | 14 loan days
M17 | Riya Sen         | riya.sen@example.com        | Standard | ends 2026-09-30 | Expired | 14 loan days
```
