USE StudentMarksLab;
GO

SET FORCEPLAN OFF;

-- SECTION 1: SELECT QUERIES

-- 1
SELECT * FROM dbo.Students
ORDER BY Marks DESC;

-- 2
SELECT StudentName, Marks
FROM dbo.Students
WHERE Marks >= 85;


-- SECTION 2: JOIN STUDENTS AND COURSES

-- 1
SELECT S.StudentName, C.CourseName, S.Marks
FROM dbo.Students S
INNER JOIN dbo.Courses C ON S.CourseId = C.CourseId;

-- 2
SELECT S.StudentName, C.CourseName, S.Marks
FROM dbo.Students S
JOIN dbo.Courses C ON S.CourseId = C.CourseId
WHERE C.CourseName = 'Python';

-- 3
SELECT S.StudentName, C.CourseName, S.Marks
FROM dbo.Students S
JOIN dbo.Courses C ON S.CourseId = C.CourseId
WHERE S.Marks >= 90;

-- 4
SELECT C.CourseName, S.StudentName, S.Marks
FROM dbo.Courses C
LEFT JOIN dbo.Students S ON C.CourseId = S.CourseId;

-- 5
SELECT C.CourseName
FROM dbo.Courses C
LEFT JOIN dbo.Students S ON C.CourseId = S.CourseId
WHERE S.StudentId IS NULL;

-- 6
SELECT C.CourseName, COUNT(S.StudentId) AS TotalStudents
FROM dbo.Courses C
LEFT JOIN dbo.Students S ON C.CourseId = S.CourseId
GROUP BY C.CourseId, C.CourseName;


-- SECTION 3: SUBQUERIES

-- 1
SELECT StudentName, Marks
FROM dbo.Students
WHERE Marks = (SELECT MAX(Marks) FROM dbo.Students);

-- 2
SELECT StudentName, Marks
FROM dbo.Students
WHERE Marks = (SELECT MIN(Marks) FROM dbo.Students);

-- 3
SELECT StudentName, Marks
FROM dbo.Students
WHERE Marks > (
    SELECT AVG(CAST(Marks AS DECIMAL(10,2)))
    FROM dbo.Students
);

-- 4
SELECT * FROM dbo.Students
WHERE CourseId = (
    SELECT CourseId FROM dbo.Courses
    WHERE CourseName = 'Java'
);

-- 5
SELECT MAX(Marks) AS SecondHighest
FROM dbo.Students
WHERE Marks < (SELECT MAX(Marks) FROM dbo.Students);


-- SECTION 4: RANKING FUNCTIONS

-- 1
SELECT StudentName, Marks,
ROW_NUMBER() OVER (ORDER BY Marks DESC, StudentId) AS RowNum,
RANK() OVER (ORDER BY Marks DESC) AS RankNum
FROM dbo.Students
WHERE CourseId = 1
ORDER BY Marks DESC, StudentId;

-- 2 AND 3
SELECT StudentName, Marks,
ROW_NUMBER() OVER (ORDER BY Marks DESC, StudentId) AS RowNum,
RANK() OVER (ORDER BY Marks DESC) AS RankNum,
DENSE_RANK() OVER (ORDER BY Marks DESC) AS DenseRankNum
FROM dbo.Students
WHERE CourseId = 1
ORDER BY Marks DESC, StudentId;

-- 4
-- Kabir: RANK = 4, DENSE_RANK = 3
-- RANK skips positions after ties.
-- DENSE_RANK does not skip positions.

-- 5
SELECT StudentName, Marks,
ROW_NUMBER() OVER (ORDER BY Marks DESC, StudentId) AS RowNum,
RANK() OVER (ORDER BY Marks DESC) AS RankNum,
DENSE_RANK() OVER (ORDER BY Marks DESC) AS DenseRankNum
FROM dbo.Students
WHERE CourseId = 2
ORDER BY Marks DESC, StudentId;

-- Arun and Zoya have the same rank: 2.


-- SECTION 5: INDEX, SCAN AND SEEK

-- Check and create index

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_StudentId'
    AND object_id = OBJECT_ID('dbo.Students')
)
BEGIN
    CREATE UNIQUE CLUSTERED INDEX IX_StudentId
    ON dbo.Students(StudentId);
END;
GO

-- Check existing indexes

EXEC sp_helpindex 'dbo.Students';
GO

SET FORCEPLAN OFF;

-- Press Ctrl + M to enable the actual execution plan.

-- 1. FORCESCAN

SELECT * FROM dbo.Students WITH (FORCESCAN)
WHERE StudentId = 4;
GO

-- 2. FORCESEEK

SELECT * FROM dbo.Students WITH (FORCESEEK)
WHERE StudentId = 4;
GO

-- Expected results:
-- StudentId: 4
-- StudentName: Kabir
-- CourseId: 1
-- Marks: 80

-- Expected execution plan:
-- FORCESCAN: Clustered Index Scan, 12 rows read, 1 returned.
-- FORCESEEK: Clustered Index Seek, 1 row read, 1 returned.
-- Verify using the actual execution plan.