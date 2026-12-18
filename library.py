"""ShelfWise Community Library - object model (Question 2, Part F).

Shows the four OOP principles on the ShelfWise items and members.
Run:  python library.py
"""

from abc import ABC, abstractmethod


# ---------------------------------------------------------------------------
# Abstraction
# ---------------------------------------------------------------------------
class LibraryItem(ABC):
    """Anything ShelfWise can lend. Subclasses decide loan days and fines."""

    def __init__(self, item_id: str, title: str):
        self.item_id = item_id
        self.title = title

    @abstractmethod
    def get_loan_days(self, member_type: str) -> int:
        """Number of days the item may be borrowed for this member type."""

    @abstractmethod
    def calculate_fine(self, days_late: int, member_type: str) -> int:
        """Late fine in rupees."""

    def __str__(self) -> str:
        return f"{type(self).__name__} {self.item_id}: {self.title}"


# ---------------------------------------------------------------------------
# Inheritance + Encapsulation + Polymorphism
# ---------------------------------------------------------------------------
class PrintedBook(LibraryItem):
    """A physical book with a limited number of copies."""

    LOAN_DAYS = {"Standard": 14, "Premium": 21}
    FINE_PER_DAY = {"Standard": 5, "Premium": 2}

    def __init__(self, item_id: str, title: str, copies: int):
        super().__init__(item_id, title)
        if copies < 1:
            raise ValueError("A printed book needs at least one copy.")
        self.copies = copies
        self.__available_copies = copies

    def get_available_copies(self) -> int:
        return self.__available_copies

    def issue_copy(self) -> bool:
        if self.__available_copies == 0:
            print(f"  Cannot issue '{self.title}': no copies available.")
            return False
        self.__available_copies -= 1
        print(f"  Issued '{self.title}'. Copies left: {self.__available_copies}")
        return True

    def return_copy(self) -> bool:
        if self.__available_copies == self.copies:
            print(f"  All copies of '{self.title}' are already on the shelf.")
            return False
        self.__available_copies += 1
        print(f"  Returned '{self.title}'. Copies left: {self.__available_copies}")
        return True

    def get_loan_days(self, member_type: str) -> int:
        return self.LOAN_DAYS[member_type]

    def calculate_fine(self, days_late: int, member_type: str) -> int:
        return max(days_late, 0) * self.FINE_PER_DAY[member_type]


class EBook(LibraryItem):
    """A digital licence that expires on its own, so it never earns a fine."""

    def __init__(self, item_id: str, title: str, file_format: str):
        super().__init__(item_id, title)
        if file_format not in ("PDF", "EPUB"):
            raise ValueError("File format must be PDF or EPUB.")
        self.file_format = file_format

    def get_loan_days(self, member_type: str) -> int:
        return 14

    def calculate_fine(self, days_late: int, member_type: str) -> int:
        return 0


class Magazine(LibraryItem):
    """A magazine issue: 7 days for everyone, Rs 1 per day late."""

    def __init__(self, item_id: str, title: str, issue_number: int):
        super().__init__(item_id, title)
        self.issue_number = issue_number

    def get_loan_days(self, member_type: str) -> int:
        return 7

    def calculate_fine(self, days_late: int, member_type: str) -> int:
        return max(days_late, 0) * 1


class Member:
    """A library member. The email is private and only changed through the setter."""

    def __init__(self, member_id: str, name: str, email: str, membership_type: str):
        if membership_type not in ("Standard", "Premium"):
            raise ValueError("Membership type must be Standard or Premium.")
        self.member_id = member_id
        self.name = name
        self.membership_type = membership_type
        self.__email = None
        self.email = email

    @property
    def email(self) -> str:
        return self.__email

    @email.setter
    def email(self, value: str) -> None:
        if "@" not in value:
            print(f"  Rejected email '{value}': it must contain '@'.")
            return
        self.__email = value

    def __str__(self) -> str:
        return f"Member {self.member_id}: {self.name} ({self.membership_type}, {self.email})"


# ---------------------------------------------------------------------------
# Demo
# ---------------------------------------------------------------------------
if __name__ == "__main__":
    print("1. Objects created")
    book = PrintedBook("B105", "A Life in Ledgers", copies=1)
    ebook = EBook("B114", "Midnight at Platform Six", file_format="EPUB")
    magazine = Magazine("M001", "ShelfWise Monthly", issue_number=42)
    member = Member("M01", "Aarav Mehta", "aarav.mehta@example.com", "Premium")
    for obj in (book, ebook, magazine, member):
        print(" ", obj)

    print("\n2. Encapsulation - issuing copies")
    print(f"  Available copies of '{book.title}': {book.get_available_copies()}")
    book.issue_copy()
    book.issue_copy()
    print(f"  Available copies now: {book.get_available_copies()}")
    book.return_copy()

    print("\n3. Encapsulation - email setter")
    member.email = "aarav.mehta.example.com"
    print(f"  Email is still: {member.email}")
    member.email = "aarav.m@example.com"
    print(f"  Email updated to: {member.email}")

    print("\n4. Polymorphism - one loop, 5 days late")
    days_late = 5
    for member_type in ("Standard", "Premium"):
        print(f"  {member_type} member:")
        for item in [book, ebook, magazine]:
            print(f"    {type(item).__name__:<12} {item.title:<26} "
                  f"loan days = {item.get_loan_days(member_type):>2}   "
                  f"fine = Rs {item.calculate_fine(days_late, member_type)}")

    print("\n5. Abstraction - LibraryItem cannot be created directly")
    try:
        LibraryItem("X1", "Generic item")
    except TypeError as error:
        print(f"  TypeError: {error}")
