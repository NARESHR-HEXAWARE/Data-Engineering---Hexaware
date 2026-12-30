CREATE DATABASE LibraryDB;
GO
USE LibraryDB;
GO



CREATE TABLE Authors (
    AuthorId INT PRIMARY KEY IDENTITY(1,1),
    AuthorName VARCHAR(100) NOT NULL,
    Country VARCHAR(50) NOT NULL
);

CREATE TABLE Books (
    BookId INT PRIMARY KEY IDENTITY(1,1),
    BookTitle VARCHAR(150) NOT NULL,
    AuthorId INT NOT NULL REFERENCES Authors(AuthorId),
    Category VARCHAR(50) NOT NULL,
    Price DECIMAL(10,2) NOT NULL CHECK (Price > 0),
    AvailableCopies INT NOT NULL CHECK (AvailableCopies >= 0)
);

CREATE TABLE Members (
    MemberId INT PRIMARY KEY IDENTITY(1,1),
    MemberName VARCHAR(100) NOT NULL,
    Email VARCHAR(100) UNIQUE NOT NULL,
    City VARCHAR(50) NOT NULL,
    JoiningDate DATE DEFAULT GETDATE(),
    IsActive BIT DEFAULT 1
);

CREATE TABLE Borrowings (
    BorrowId INT PRIMARY KEY IDENTITY(1,1),
    MemberId INT NOT NULL REFERENCES Members(MemberId),
    BookId INT NOT NULL REFERENCES Books(BookId),
    BorrowDate DATE NOT NULL,
    DueDate DATE NOT NULL,
    ReturnDate DATE NULL,
    FineAmount DECIMAL(10,2) DEFAULT 0 CHECK (FineAmount >= 0)
);
GO


INSERT INTO Authors (AuthorName, Country) VALUES
('James Clear', 'USA'),
('Robert Martin', 'USA'),
('A P J Abdul Kalam', 'India'),
('J K Rowling', 'UK'),
('Morgan Housel', 'USA'),
('Chetan Bhagat', 'India'),
('Paulo Coelho', 'Brazil'),
('George Orwell', 'UK');

INSERT INTO Books (BookTitle, AuthorId, Category, Price, AvailableCopies) VALUES
('Atomic Habits', 1, 'Self Help', 550, 10),
('Clean Code', 2, 'Programming', 850, 5),
('Clean Architecture', 2, 'Programming', 950, 3),
('Wings of Fire', 3, 'Biography', 350, 12),
('Ignited Minds', 3, 'Motivation', 300, 8),
('Harry Potter 1', 4, 'Fiction', 650, 6),
('Harry Potter 2', 4, 'Fiction', 700, 4),
('Psychology of Money', 5, 'Finance', 450, 15),
('Five Point Someone', 6, 'Fiction', 250, 7),
('Two States', 6, 'Fiction', 300, 0),
('The Alchemist', 7, 'Fiction', 400, 9),
('The Pilgrimage', 7, 'Fiction', 500, 2);

INSERT INTO Members (MemberName, Email, City, JoiningDate) VALUES
('Rahul', 'rahul@example.com', 'Hyderabad', '2025-01-10'),
('Ayesha', 'ayesha@example.com', 'Chennai', '2025-02-15'),
('Vikram', 'vikram@example.com', 'Mumbai', '2025-03-20'),
('Sneha', 'sneha@example.com', 'Hyderabad', '2025-04-12'),
('Arjun', 'arjun@example.com', 'Bangalore', '2025-05-18'),
('Fatima', 'fatima@example.com', 'Pune', '2025-06-25'),
('Kiran', 'kiran@example.com', 'Hyderabad', '2025-07-14'),
('Divya', 'divya@example.com', 'Chennai', '2025-08-30'),
('Imran', 'imran@example.com', 'Mumbai', '2025-09-11'),
('Neha', 'neha@example.com', 'Delhi', '2025-10-22');

INSERT INTO Borrowings (MemberId, BookId, BorrowDate, DueDate, ReturnDate, FineAmount) VALUES
(1, 1, '2026-01-01', '2026-01-15', '2026-01-14', 0),
(2, 2, '2026-01-03', '2026-01-17', '2026-01-20', 30),
(3, 4, '2026-01-05', '2026-01-19', NULL, 0),
(4, 3, '2026-01-07', '2026-01-21', '2026-01-25', 40),
(1, 5, '2026-02-01', '2026-02-15', '2026-02-12', 0),
(5, 6, '2026-02-03', '2026-02-17', NULL, 0),
(6, 7, '2026-02-05', '2026-02-19', '2026-02-22', 30),
(7, 8, '2026-02-07', '2026-02-21', '2026-02-20', 0),
(2, 1, '2026-03-01', '2026-03-15', NULL, 0),
(3, 9, '2026-03-03', '2026-03-17', '2026-03-20', 30),
(4, 2, '2026-03-05', '2026-03-19', NULL, 0),
(8, 4, '2026-03-07', '2026-03-21', '2026-03-21', 0),
(1, 8, '2026-04-01', '2026-04-15', '2026-04-20', 50),
(5, 3, '2026-04-03', '2026-04-17', NULL, 0),
(6, 11, '2026-04-05', '2026-04-19', '2026-04-18', 0);
GO



SELECT COUNT(*) AS TotalAuthors FROM Authors;

SELECT COUNT(*) AS TotalBooks FROM Books;

SELECT COUNT(*) AS TotalMembers FROM Members;

SELECT COUNT(*) AS TotalBorrowings FROM Borrowings;

SELECT COUNT(*) AS UnreturnedBooks
FROM Borrowings WHERE ReturnDate IS NULL;

SELECT COUNT(*) AS MembersNeverBorrowed
FROM Members
WHERE MemberId NOT IN (SELECT MemberId FROM Borrowings);

SELECT COUNT(*) AS BooksNeverBorrowed
FROM Books
WHERE BookId NOT IN (SELECT BookId FROM Borrowings);

SELECT COUNT(*) AS AuthorsWithoutBooks
FROM Authors
WHERE AuthorId NOT IN (SELECT AuthorId FROM Books);

SELECT SUM(FineAmount) AS TotalFines FROM Borrowings;

SELECT COUNT(*) AS TotalCombinations
FROM Members CROSS JOIN Books;

SELECT COUNT(DISTINCT Category) AS TotalCategories FROM Books;




SELECT * FROM Authors;

SELECT BookTitle, Price FROM Books;

SELECT * FROM Books WHERE Category = 'Fiction';

-- 4
SELECT * FROM Books WHERE Price > 500;

-- 5
SELECT * FROM Books WHERE Price BETWEEN 300 AND 700;

-- 6
SELECT * FROM Members WHERE City = 'Hyderabad';

-- 7
SELECT * FROM Members WHERE City IN ('Hyderabad', 'Chennai');

-- 8
SELECT * FROM Members WHERE MemberName LIKE 'A%';

-- 9
SELECT * FROM Books WHERE BookTitle LIKE '%Clean%';

-- 10
SELECT * FROM Books WHERE AvailableCopies < 5;

-- 11
SELECT * FROM Books WHERE AvailableCopies = 0;

-- 12
SELECT TOP 5 * FROM Books ORDER BY Price DESC;

-- 13
SELECT DISTINCT Category FROM Books;

-- 14
SELECT * FROM Books ORDER BY Price DESC;

-- 15
SELECT * FROM Members WHERE JoiningDate > '2025-06-01';

-- 16
SELECT * FROM Borrowings WHERE ReturnDate IS NULL;

-- 17
SELECT * FROM Borrowings WHERE FineAmount > 0;

-- 18
SELECT B.BookTitle, BR.BorrowDate
FROM Books B
JOIN Borrowings BR ON B.BookId = BR.BookId
WHERE BR.BorrowDate BETWEEN '2026-02-01' AND '2026-02-28';


-- INNER JOIN

-- 1
SELECT B.BookTitle, A.AuthorName
FROM Books B
INNER JOIN Authors A ON B.AuthorId = A.AuthorId;

-- 2
SELECT B.BookTitle, A.AuthorName, A.Country
FROM Books B
INNER JOIN Authors A ON B.AuthorId = A.AuthorId;

-- 3
SELECT M.MemberName, B.BookTitle
FROM Members M
JOIN Borrowings BR ON M.MemberId = BR.MemberId
JOIN Books B ON BR.BookId = B.BookId;

-- 4
SELECT M.MemberName, B.BookTitle, BR.BorrowDate
FROM Members M
JOIN Borrowings BR ON M.MemberId = BR.MemberId
JOIN Books B ON BR.BookId = B.BookId;

-- 5
SELECT M.MemberName, B.BookTitle, BR.FineAmount
FROM Members M
JOIN Borrowings BR ON M.MemberId = BR.MemberId
JOIN Books B ON BR.BookId = B.BookId
WHERE BR.FineAmount > 0;

-- 6
SELECT M.MemberName, B.BookTitle
FROM Members M
JOIN Borrowings BR ON M.MemberId = BR.MemberId
JOIN Books B ON BR.BookId = B.BookId
WHERE M.City = 'Hyderabad';

-- 7
SELECT M.MemberName, B.BookTitle
FROM Members M
JOIN Borrowings BR ON M.MemberId = BR.MemberId
JOIN Books B ON BR.BookId = B.BookId
WHERE B.Category = 'Programming';

-- 8
SELECT M.MemberName, B.BookTitle, A.AuthorName, BR.BorrowDate
FROM Members M
JOIN Borrowings BR ON M.MemberId = BR.MemberId
JOIN Books B ON BR.BookId = B.BookId
JOIN Authors A ON B.AuthorId = A.AuthorId;


-- LEFT JOIN

-- 9
SELECT M.MemberName, BR.*
FROM Members M
LEFT JOIN Borrowings BR ON M.MemberId = BR.MemberId;

-- 10
SELECT M.MemberName
FROM Members M
LEFT JOIN Borrowings BR ON M.MemberId = BR.MemberId
WHERE BR.BorrowId IS NULL;

-- 11
SELECT B.BookTitle, BR.*
FROM Books B
LEFT JOIN Borrowings BR ON B.BookId = BR.BookId;

-- 12
SELECT B.BookTitle
FROM Books B
LEFT JOIN Borrowings BR ON B.BookId = BR.BookId
WHERE BR.BorrowId IS NULL;

-- 13
SELECT A.AuthorName
FROM Authors A
LEFT JOIN Books B ON A.AuthorId = B.AuthorId
WHERE B.BookId IS NULL;


-- RIGHT JOIN

-- 14
SELECT A.AuthorName, B.BookTitle
FROM Books B
RIGHT JOIN Authors A ON B.AuthorId = A.AuthorId;

-- 15
SELECT M.MemberName, BR.*
FROM Borrowings BR
RIGHT JOIN Members M ON BR.MemberId = M.MemberId;


-- FULL OUTER JOIN

-- 16
SELECT A.AuthorName, B.BookTitle
FROM Authors A
FULL OUTER JOIN Books B ON A.AuthorId = B.AuthorId;

-- 17
SELECT A.AuthorName, B.BookTitle
FROM Authors A
FULL OUTER JOIN Books B ON A.AuthorId = B.AuthorId
WHERE A.AuthorId IS NULL OR B.BookId IS NULL;


-- SELF JOIN

-- 18
SELECT M1.MemberName AS Member1, M2.MemberName AS Member2, M1.City
FROM Members M1
JOIN Members M2 ON M1.City = M2.City
AND M1.MemberId < M2.MemberId;

-- 19
SELECT B1.BookTitle AS Book1, B2.BookTitle AS Book2
FROM Books B1
JOIN Books B2 ON B1.AuthorId = B2.AuthorId
AND B1.BookId < B2.BookId;


-- CROSS JOIN

-- 20
SELECT M.MemberName, B.BookTitle
FROM Members M CROSS JOIN Books B;


-- AGGREGATE FUNCTIONS, GROUP BY AND HAVING

-- 1
SELECT COUNT(*) AS TotalBooks FROM Books;

-- 2
SELECT SUM(AvailableCopies) AS TotalCopies FROM Books;

-- 3
SELECT MAX(Price) AS HighestPrice FROM Books;

-- 4
SELECT MIN(Price) AS LowestPrice FROM Books;

-- 5
SELECT AVG(Price) AS AveragePrice FROM Books;

-- 6
SELECT SUM(FineAmount) AS TotalFines FROM Borrowings;

-- 7
SELECT City, COUNT(*) AS TotalMembers
FROM Members
GROUP BY City;

-- 8
SELECT Category, COUNT(*) AS TotalBooks
FROM Books
GROUP BY Category;

-- 9
SELECT Category, AVG(Price) AS AveragePrice
FROM Books
GROUP BY Category;

-- 10
SELECT A.AuthorName, COUNT(B.BookId) AS TotalBooks
FROM Authors A
LEFT JOIN Books B ON A.AuthorId = B.AuthorId
GROUP BY A.AuthorId, A.AuthorName;

-- 11
SELECT M.MemberName, COUNT(BR.BorrowId) AS TotalBorrowings
FROM Members M
LEFT JOIN Borrowings BR ON M.MemberId = BR.MemberId
GROUP BY M.MemberId, M.MemberName;

-- 12
SELECT M.MemberName, COUNT(BR.BorrowId) AS TotalBorrowings
FROM Members M
JOIN Borrowings BR ON M.MemberId = BR.MemberId
GROUP BY M.MemberId, M.MemberName
HAVING COUNT(BR.BorrowId) > 1;

-- 13
SELECT Category, COUNT(*) AS TotalBooks
FROM Books
GROUP BY Category
HAVING COUNT(*) > 2;

-- 14
SELECT M.MemberName, ISNULL(SUM(BR.FineAmount), 0) AS TotalFine
FROM Members M
LEFT JOIN Borrowings BR ON M.MemberId = BR.MemberId
GROUP BY M.MemberId, M.MemberName;

-- 15
SELECT TOP 1 WITH TIES B.BookTitle, COUNT(BR.BorrowId) AS BorrowCount
FROM Books B
JOIN Borrowings BR ON B.BookId = BR.BookId
GROUP BY B.BookId, B.BookTitle
ORDER BY COUNT(BR.BorrowId) DESC;

-- 16
SELECT SUM(Price * AvailableCopies) AS InventoryValue
FROM Books;


-- CHALLENGE QUESTIONS

-- 1
SELECT MAX(Price) AS SecondHighestPrice
FROM Books
WHERE Price < (SELECT MAX(Price) FROM Books);

-- 2
SELECT BookTitle, Price
FROM Books
WHERE Price > (SELECT AVG(Price) FROM Books);

-- 3
SELECT BookTitle, Category, Price
FROM Books B
WHERE Price = (
    SELECT MAX(Price)
    FROM Books
    WHERE Category = B.Category
);

-- 4
SELECT M.MemberName, COUNT(DISTINCT B.Category) AS CategoryCount
FROM Members M
JOIN Borrowings BR ON M.MemberId = BR.MemberId
JOIN Books B ON BR.BookId = B.BookId
GROUP BY M.MemberId, M.MemberName
HAVING COUNT(DISTINCT B.Category) > 1;

-- 5
SELECT M.MemberName
FROM Members M
JOIN Borrowings BR ON M.MemberId = BR.MemberId
GROUP BY M.MemberId, M.MemberName
HAVING SUM(ISNULL(BR.FineAmount, 0)) = 0;

-- 6
SELECT M.MemberName, B.BookTitle, BR.DueDate
FROM Borrowings BR
JOIN Books B ON BR.BookId = B.BookId
JOIN Members M ON BR.MemberId = M.MemberId
WHERE BR.ReturnDate IS NULL
AND BR.DueDate < '2026-12-29';

-- 7
SELECT M.MemberName, B.BookTitle, BR.DueDate,
DATEDIFF(DAY, BR.DueDate, '2026-12-29') AS OverdueDays,
DATEDIFF(DAY, BR.DueDate, '2026-12-29') * 10 AS PendingFine
FROM Borrowings BR
JOIN Members M ON BR.MemberId = M.MemberId
JOIN Books B ON BR.BookId = B.BookId
WHERE BR.ReturnDate IS NULL
AND BR.DueDate < '2026-12-29';

-- 8
SELECT TOP 1 WITH TIES A.AuthorName, COUNT(BR.BorrowId) AS BorrowCount
FROM Authors A
JOIN Books B ON A.AuthorId = B.AuthorId
JOIN Borrowings BR ON B.BookId = BR.BookId
GROUP BY A.AuthorId, A.AuthorName
ORDER BY COUNT(BR.BorrowId) DESC;

-- 9
SELECT TOP 3 M.MemberName, COUNT(BR.BorrowId) AS BorrowCount,
ROW_NUMBER() OVER (
    ORDER BY COUNT(BR.BorrowId) DESC, M.MemberId ASC
) AS MemberRank
FROM Members M
LEFT JOIN Borrowings BR ON M.MemberId = BR.MemberId
GROUP BY M.MemberId, M.MemberName
ORDER BY MemberRank;

-- 10
SELECT M.MemberName, M.City, B.BookTitle, A.AuthorName,
BR.BorrowDate, BR.DueDate, BR.ReturnDate, BR.FineAmount,
CASE
    WHEN BR.ReturnDate <= BR.DueDate THEN 'Returned on Time'
    WHEN BR.ReturnDate > BR.DueDate THEN 'Returned Late'
    WHEN BR.ReturnDate IS NULL AND BR.DueDate < '2026-12-29'
        THEN 'Overdue'
    ELSE 'Currently Borrowed'
END AS BorrowStatus
FROM Members M
JOIN Borrowings BR ON M.MemberId = BR.MemberId
JOIN Books B ON BR.BookId = B.BookId
JOIN Authors A ON B.AuthorId = A.AuthorId;
GO


-- INSERT OPERATIONS

-- 1
INSERT INTO Authors (AuthorName, Country)
VALUES ('Robin Sharma', 'Canada');

DECLARE @AuthorId INT = SCOPE_IDENTITY();

-- 2
INSERT INTO Books (BookTitle, AuthorId, Category, Price, AvailableCopies)
VALUES
('The 5 AM Club', @AuthorId, 'Self Help', 600, 10),
('The Monk Who Sold His Ferrari', @AuthorId, 'Self Help', 450, 8);

-- 3
INSERT INTO Members (MemberName, Email, City)
VALUES
('Zaid', 'zaid@example.com', 'Hyderabad'),
('Kavya', 'kavya@example.com', 'Bangalore');

-- 4
-- DueDate interpreted as 2027-01-03.
INSERT INTO Borrowings (MemberId, BookId, BorrowDate, DueDate)
VALUES (
    (SELECT MemberId FROM Members WHERE Email = 'zaid@example.com'),
    (SELECT BookId FROM Books WHERE BookTitle = 'The 5 AM Club'
     AND AuthorId = @AuthorId),
    '2026-12-20',
    '2027-01-03'
);
GO


-- UPDATE OPERATIONS

-- 1
UPDATE Books
SET Price = 650
WHERE BookTitle = 'Atomic Habits';

-- 2
UPDATE Books
SET Price = Price * 1.10
WHERE Category = 'Programming';

-- 3
UPDATE Books
SET Price = Price * 0.95
WHERE Category = 'Fiction';

-- 4
UPDATE Members
SET City = 'Bangalore'
WHERE MemberName = 'Rahul';

-- 5
UPDATE Members
SET IsActive = 0
WHERE MemberName = 'Neha';

-- 6
UPDATE Books
SET AvailableCopies = AvailableCopies + 5
WHERE BookTitle = 'Clean Code';

-- 7
UPDATE Books
SET AvailableCopies = 10
WHERE BookTitle = 'Two States';

-- 8
UPDATE Books
SET AvailableCopies = AvailableCopies - 1
WHERE BookTitle = 'The 5 AM Club';

-- 9
UPDATE Borrowings
SET ReturnDate = '2026-01-25'
WHERE BorrowId = 3;

-- 10
UPDATE Borrowings
SET FineAmount = DATEDIFF(DAY, DueDate, ReturnDate) * 10
WHERE BorrowId = 3 AND ReturnDate > DueDate;


-- DELETE OPERATIONS

-- 1
DELETE FROM Members
WHERE MemberName = 'Kavya';

-- 2
DELETE FROM Members
WHERE IsActive = 0
AND MemberId NOT IN (SELECT MemberId FROM Borrowings);

-- 3
DELETE FROM Books
WHERE BookTitle = 'The Pilgrimage';

-- 4
DELETE FROM Authors
WHERE AuthorId NOT IN (SELECT AuthorId FROM Books);

-- 5
DELETE FROM Borrowings
WHERE ReturnDate < '2026-02-01';

-- 6 (Intentional foreign key error)
DELETE FROM Authors
WHERE AuthorName = 'James Clear';
GO


-- FINAL TABLE DATA

SELECT * FROM Authors;

SELECT * FROM Books;

SELECT * FROM Members;

SELECT * FROM Borrowings;