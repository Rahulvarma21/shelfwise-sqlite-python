"""ShelfWise - introduction to OOP (Question 2, Part E).

Two versions of "calculate a late fine" and three Member objects.
Run:  python oop_intro.py
"""

from datetime import date


# ---------------------------------------------------------------------------
# Version 1 - procedural: a plain function, data passed in every time
# ---------------------------------------------------------------------------
def calculate_late_fine(days_late, membership_type):
    if days_late <= 0:
        return 0
    if membership_type == "Premium":
        return days_late * 2
    return days_late * 5


# ---------------------------------------------------------------------------
# Version 2 - object-oriented: a Loan keeps its own data and knows its fine
# ---------------------------------------------------------------------------
class Loan:
    FINE_PER_DAY = {"Standard": 5, "Premium": 2}

    def __init__(self, loan_id, book_title, member_name, membership_type, due_date):
        self.loan_id = loan_id
        self.book_title = book_title
        self.member_name = member_name
        self.membership_type = membership_type
        self.due_date = due_date

    def days_late(self, today):
        return max((today - self.due_date).days, 0)

    def calculate_fine(self, today):
        return self.days_late(today) * self.FINE_PER_DAY[self.membership_type]


# ---------------------------------------------------------------------------
# Mapping ShelfWise to classes: Member objects
# ---------------------------------------------------------------------------
class Member:
    def __init__(self, member_id, name, email, membership_type, membership_end):
        self.member_id = member_id
        self.name = name
        self.email = email
        self.membership_type = membership_type
        self.membership_end = membership_end

    def is_active(self, today):
        return self.membership_end >= today

    def loan_days(self):
        return 21 if self.membership_type == "Premium" else 14

    def details(self, today):
        status = "Active" if self.is_active(today) else "Expired"
        return (f"{self.member_id} | {self.name:<16} | {self.email:<27} | "
                f"{self.membership_type:<8} | ends {self.membership_end} | {status} | "
                f"{self.loan_days()} loan days")


if __name__ == "__main__":
    today = date(2026, 12, 18)

    print("Procedural version")
    print("  Standard, 9 days late :", calculate_late_fine(9, "Standard"))
    print("  Premium,  7 days late :", calculate_late_fine(7, "Premium"))

    print("\nObject-oriented version")
    loans = [
        Loan(22, "The Glass Cartographer", "Kabir Malhotra", "Standard", date(2026, 12, 9)),
        Loan(21, "Rivers of Brass", "Aarav Mehta", "Premium", date(2026, 12, 11)),
    ]
    for loan in loans:
        print(f"  Loan {loan.loan_id} ({loan.member_name}, {loan.membership_type}): "
              f"{loan.days_late(today)} days late, fine Rs {loan.calculate_fine(today)}")

    print("\nThree Member objects")
    members = [
        Member("M01", "Aarav Mehta", "aarav.mehta@example.com", "Premium", date(2027, 3, 31)),
        Member("M02", "Priya Nair", "priya.nair@example.com", "Standard", date(2027, 1, 14)),
        Member("M17", "Riya Sen", "riya.sen@example.com", "Standard", date(2026, 9, 30)),
    ]
    for m in members:
        print(" ", m.details(today))
