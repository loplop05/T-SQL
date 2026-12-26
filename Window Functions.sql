-- =============================================
-- 1. ROW_NUMBER()
-- Assigns a unique sequential number to each row.
-- Even if two students have the same grade,
-- each student gets a different number.
-- =============================================

SELECT
    StudentID,
    Name,
    Subject,
    Grade,
    ROW_NUMBER() OVER (ORDER BY Grade DESC) AS RowNum
FROM Students
ORDER BY Grade DESC;


-- =============================================
-- 2. RANK()
-- Assigns a ranking based on the specified order.
-- Students with the same grade get the same rank.
-- The next rank will be skipped.
-- Example: 1, 2, 2, 4
-- =============================================

SELECT
    StudentID,
    Name,
    Subject,
    Grade,
    RANK() OVER (ORDER BY Grade DESC) AS RowNum
FROM Students
ORDER BY Grade DESC;


-- =============================================
-- 3. DENSE_RANK()
-- Similar to RANK(), but does not skip ranks.
-- Students with the same grade get the same rank.
-- Example: 1, 2, 2, 3
-- =============================================

SELECT
    StudentID,
    Name,
    Grade,
    DENSE_RANK() OVER (ORDER BY Grade DESC) AS GradeRank
FROM Students;


-- =============================================
-- 4. DENSE_RANK() WITH PARTITION BY
-- PARTITION BY divides rows into groups.
-- Each subject gets its own ranking.
-- Ranking starts again from 1 for every subject.
-- =============================================

SELECT
    StudentID,
    Name,
    Grade,
    SUBJECT,
    DENSE_RANK() OVER (
        PARTITION BY SUBJECT
        ORDER BY Grade DESC
    ) AS GradeRank
FROM Students;


-- =============================================
-- 5. AVG() AND SUM() WITH OVER()
-- AVG() calculates the average grade.
-- SUM() calculates the total grades.
-- PARTITION BY groups students by subject.
-- Each row keeps its original data.
-- =============================================

SELECT
    STUDENTID,
    NAME,
    SUBJECT,
    GRADE,
    AVG(GRADE) OVER (PARTITION BY SUBJECT) AS SubjectAvgGrade,
    SUM(GRADE) OVER (PARTITION BY SUBJECT) AS SubjectTotalGrade
FROM Students;


-- =============================================
-- 6. LAG()
-- Returns a value from a previous row.
-- LAG(Grade, 1) means get the Grade
-- from the previous row.
-- =============================================

SELECT
    StudentID,
    Name,
    Grade,
    LAG(Grade, 1) OVER (ORDER BY Grade DESC) AS PrevGrade
FROM Students
ORDER BY Grade DESC;


-- =============================================
-- 7. LEAD()
-- Returns a value from the next row.
-- LEAD(Grade, 1) means get the Grade
-- from the next row.
-- =============================================

SELECT
    StudentID,
    Name,
    Grade,
    LEAD(Grade, 1) OVER (ORDER BY Grade DESC) AS NextGrade
FROM Students
ORDER BY Grade DESC;


-- =============================================
-- 8. LAG() AND LEAD() TOGETHER
-- Compare the current row with previous
-- and next rows.
-- =============================================

SELECT
    StudentID,
    Name,
    Grade,
    LAG(Grade, 1) OVER (ORDER BY Grade DESC) AS PrevGrade,
    LEAD(Grade, 1) OVER (ORDER BY Grade DESC) AS NextGrade
FROM Students
ORDER BY Grade DESC;