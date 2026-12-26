-- =============================================
-- 1. View All Students
-- =============================================

SELECT * FROM Students;


-- =============================================
-- 2. Pagination Variables
-- @PageNumber: The page we want to retrieve.
-- @RowsPerPage: Number of records per page.
-- =============================================

DECLARE @PAGENUMBER AS INT,
        @ROWSPERPAGE AS INT;

SET @PAGENUMBER = 2;
SET @ROWSPERPAGE = 3;


-- =============================================
-- 3. Pagination Using OFFSET & FETCH NEXT
-- OFFSET: Number of rows to skip.
-- FETCH NEXT: Number of rows to retrieve.
-- =============================================

SELECT
    StudentID,
    NAME,
    SUBJECT,
    GRADE
FROM Students
ORDER BY STUDENTID
OFFSET (@PAGENUMBER - 1) * (@ROWSPERPAGE) ROWS
FETCH NEXT @ROWSPERPAGE ROWS ONLY;