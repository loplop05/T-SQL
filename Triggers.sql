USE C21_DB1;


-- =========================================================
-- 1. AFTER INSERT TRIGGER
-- =========================================================

-- First, we create a log table to store information
-- about every student inserted into the Students table.
--
-- Why do we need a Log Table?
-- Sometimes we need to keep a history of database operations.
-- For example, if a new student is added, we want to know:
-- 1. Which student was inserted?
-- 2. What was the student's information?
-- 3. When was the student inserted?
--
-- LogID: Automatically generates a unique ID for every log.
-- InsertedDateTime: Automatically stores the current date and time
-- using GETDATE() if no value is provided.

CREATE TABLE StudnetInsertLog (
    LogID INT IDENTITY PRIMARY KEY,
    StudentID INT,
    name NVARCHAR(40),
    subject NVARCHAR(40),
    Grade INT,
    InsertedDateTime DATETIME DEFAULT GETDATE()
);


-- AFTER INSERT TRIGGER:
--
-- A Trigger is a special stored procedure that executes
-- automatically when a specific database event happens.
--
-- AFTER INSERT means:
-- Execute this trigger AFTER a successful INSERT operation
-- on the Students table.
--
-- IMPORTANT:
-- SQL Server provides two special logical tables inside triggers:
--
-- 1. inserted:
--    Contains the NEW records that were inserted.
--
-- 2. deleted:
--    Contains the OLD records that were deleted or updated.
--
-- In this example, we only need inserted because
-- we want to save the newly inserted student information.
--
-- The trigger copies the new student information
-- from inserted into StudnetInsertLog.
--
-- This happens automatically. We do NOT need to call
-- the trigger manually using EXEC.
--
-- IMPORTANT:
-- Triggers work with multiple rows, not just one row.
-- If we insert 10 students in one INSERT statement,
-- inserted will contain all 10 students.

CREATE TRIGGER trg_AfterInsertStudent ON STUDENTS
AFTER INSERT
AS
BEGIN

    INSERT INTO StudnetInsertLog(StudentID, Name, Subject, Grade)

    SELECT StudentID, Name, Subject, Grade
    FROM inserted;

END;


-- TEST THE TRIGGER:
-- When we insert a new student, the trigger executes automatically.
-- We do not insert anything directly into the log table.

INSERT INTO Students (StudentID, Name, Subject, Grade)
VALUES (123, 'Ammar', 'Math', 94);


-- Check whether the trigger saved the inserted student.

SELECT * FROM StudnetInsertLog;



-- =========================================================
-- 2. AFTER UPDATE TRIGGER
-- =========================================================

-- This table stores the history of grade modifications.
--
-- Why do we need it?
-- Imagine a student had a grade of 75,
-- and someone changed it to 90.
--
-- If we only look at the Students table,
-- we will see 90, but we will not know what the old grade was.
--
-- This log table allows us to keep both values:
-- OldGrade = The grade before the update.
-- NewGrade = The grade after the update.
-- UpdatedDateTime = When the update happened.

CREATE TABLE StudentUpdateLog (
    LogID INT IDENTITY PRIMARY KEY,
    StudentID INT,
    OldGrade INT,
    NewGrade INT,
    UpdatedDateTime DATETIME DEFAULT GETDATE()
);


-- AFTER UPDATE TRIGGER:
--
-- This trigger executes automatically AFTER an UPDATE
-- operation on the Students table.
--
-- The most important concept here is the difference
-- between inserted and deleted during an UPDATE.
--
-- When an UPDATE happens, SQL Server provides:
--
-- inserted:
-- Contains the NEW values after the update.
--
-- deleted:
-- Contains the OLD values before the update.
--
-- Example:
-- Before UPDATE: Grade = 75
-- After UPDATE:  Grade = 90
--
-- deleted.Grade  = 75
-- inserted.Grade = 90
--
-- IF UPDATE(Grade):
-- Checks whether the Grade column was included
-- in the UPDATE statement.
--
-- IMPORTANT:
-- UPDATE(Grade) does NOT check whether the actual value changed.
-- It checks whether the column was targeted by the UPDATE statement.
--
-- INNER JOIN:
-- We join inserted and deleted using StudentID
-- to match the old record with its corresponding new record.
--
-- Finally, we insert both values into StudentUpdateLog.

CREATE TRIGGER trg_AfterUpdateStudent ON Students
AFTER UPDATE
AS
BEGIN

    IF UPDATE(Grade)
    BEGIN

        INSERT INTO StudentUpdateLog(StudentID, OldGrade, NewGrade)

        SELECT
            i.StudentID,
            d.Grade AS OldGrade,
            i.Grade AS NewGrade

        FROM inserted i

        INNER JOIN deleted d
            ON i.StudentID = d.StudentID;

    END

END;


-- TEST THE TRIGGER:
-- First, check the current student grade.

SELECT * FROM Students
WHERE StudentID = 1;


-- Update the student's grade.
-- The trigger will automatically capture the old and new grades.

UPDATE Students
SET Grade = 88
WHERE StudentID = 1;


-- Check the update history.
-- You should see the old grade and the new grade.

SELECT * FROM StudentUpdateLog;



-- =========================================================
-- 3. AFTER DELETE TRIGGER
-- =========================================================

-- This table stores information about deleted students.
--
-- Why do we need it?
-- Normally, when we DELETE a record,
-- the record is removed from the original table.
--
-- Sometimes we still need to know:
-- 1. Which student was deleted?
-- 2. What was the student's information?
-- 3. When was the student deleted?
--
-- Instead of losing this information,
-- we save a copy inside StudentDeleteLog.

CREATE TABLE StudentDeleteLog (
    LogID INT IDENTITY PRIMARY KEY,
    StudentID INT,
    Name NVARCHAR(50),
    Subject NVARCHAR(50),
    Grade INT,
    DeletedDateTime DATETIME DEFAULT GETDATE()
);


-- AFTER DELETE TRIGGER:
--
-- This trigger executes automatically AFTER deleting records
-- from the Students table.
--
-- Inside a DELETE trigger:
--
-- deleted:
-- Contains all records that were deleted.
--
-- Why do we use deleted instead of inserted?
-- Because after deleting a record, we need the old information.
-- The deleted table gives us access to that information.
--
-- The trigger copies the deleted student records
-- into StudentDeleteLog.
--
-- This allows us to keep a history of deleted records
-- even though they no longer exist in Students.

CREATE TRIGGER trg_AfterDeleteStudent ON Students
AFTER DELETE
AS
BEGIN

    INSERT INTO StudentDeleteLog(StudentID, Name, Subject, Grade)

    SELECT StudentID, Name, Subject, Grade
    FROM deleted;

END;


-- TEST THE TRIGGER:
-- Delete a student from the Students table.

DELETE FROM Students
WHERE StudentID = 2;


-- Check the deleted student's information in the log table.

SELECT * FROM StudentDeleteLog;



-- =========================================================
-- 4. INSTEAD OF DELETE TRIGGER (SOFT DELETE)
-- =========================================================

-- First, we add a new column called IsActive.
--
-- BIT:
-- A data type that stores 0 or 1.
--
-- 1 = Active student.
-- 0 = Inactive student.
--
-- DEFAULT 1:
-- Every new student will automatically be active
-- unless another value is explicitly provided.

ALTER TABLE STUDENTS
ADD IsActive BIT DEFAULT 1;


-- INSTEAD OF DELETE TRIGGER:
--
-- Unlike AFTER DELETE, INSTEAD OF DELETE executes
-- instead of the original DELETE operation.
--
-- This means SQL Server will NOT perform the normal DELETE.
-- Instead, it will execute the statements inside this trigger.
--
-- What are we trying to achieve?
--
-- We do NOT want to permanently delete students.
-- We only want to mark them as inactive.
--
-- This technique is called SOFT DELETE.
--
-- How does it work?
--
-- 1. A user executes a DELETE statement on Students.
--
-- 2. SQL Server executes this INSTEAD OF DELETE trigger.
--
-- 3. The deleted logical table contains the records
--    that were targeted by the DELETE statement.
--
-- 4. We join deleted with Students using StudentID.
--
-- 5. We update IsActive to 0 for the matching students.
--
-- The student still exists in the Students table,
-- but is now marked as inactive.
--
-- IMPORTANT:
-- The word deleted here does NOT mean that the records
-- have already been permanently removed.
-- It contains the rows targeted by the original DELETE statement.

CREATE TRIGGER trg_InsteadOfDeleteStudent ON Students
INSTEAD OF DELETE
AS
BEGIN

    UPDATE Students
    SET IsActive = 0

    FROM Students s

    INNER JOIN deleted d
        ON s.StudentID = d.StudentID;

END;


-- Update existing records where IsActive is NULL.
-- This handles students who existed before adding IsActive.

UPDATE STUDENTS
SET IsActive = 1
WHERE IsActive IS NULL;


-- Make IsActive NOT NULL.
--
-- This prevents records from having NULL as their active status.
-- Every student must have either 0 or 1.

ALTER TABLE STUDENTS
ALTER COLUMN IsActive BIT NOT NULL;


-- View all students and their active status.

SELECT * FROM Students;


-- TEST SOFT DELETE:
--
-- Although this looks like a normal DELETE statement,
-- the INSTEAD OF DELETE trigger prevents permanent deletion.
--
-- Instead, IsActive will be changed to 0.

DELETE FROM Students
WHERE StudentID = 3;


-- Check whether the student still exists.
-- The student should still be there with IsActive = 0.

SELECT StudentID, Name, IsActive
FROM Students
WHERE StudentID = 3;



-- =========================================================
-- 5. ONE-TO-ONE RELATIONSHIP (PRIMARY KEY + FOREIGN KEY)
-- =========================================================

-- We create two separate tables to organize student information.
--
-- PersonalInfo:
-- Stores personal information such as:
-- Name and Address.
--
-- AcademicInfo:
-- Stores academic information such as:
-- Course and Grade.
--
-- Why separate the information into two tables?
-- To organize data into logical groups
-- and demonstrate a ONE-TO-ONE relationship.


CREATE TABLE PersonalInfo (
    StudentID INT PRIMARY KEY,
    Name NVARCHAR(100),
    Address NVARCHAR(255)
);


-- AcademicInfo:
--
-- StudentID is the PRIMARY KEY.
-- This guarantees that each student can have
-- only one record in AcademicInfo.
--
-- StudentID is also a FOREIGN KEY referencing PersonalInfo.
--
-- This means:
-- An academic record cannot exist unless
-- the corresponding student exists in PersonalInfo.
--
-- Because StudentID is a PRIMARY KEY in both tables,
-- each student can have at most one academic record.
--
-- This represents a ONE-TO-ONE relationship.

CREATE TABLE AcademicInfo (
    StudentID INT PRIMARY KEY,
    Course NVARCHAR(100),
    Grade INT,
    FOREIGN KEY (StudentID) REFERENCES PersonalInfo(StudentID)
);


-- Insert personal information first.
--
-- Why first?
-- Because AcademicInfo depends on PersonalInfo
-- through the FOREIGN KEY relationship.

INSERT INTO PersonalInfo (StudentID, Name, Address) VALUES
(1, 'John Doe', '123 Main St'),
(2, 'Jane Smith', '456 Oak Ave');


-- Insert academic information.
-- Both StudentIDs must already exist in PersonalInfo.

INSERT INTO AcademicInfo (StudentID, Course, Grade) VALUES
(1, 'Computer Science', 90),
(2, 'Mathematics', 85);



-- =========================================================
-- 6. CREATE VIEW
-- =========================================================

-- A VIEW is a virtual table based on a SELECT statement.
--
-- A VIEW does not normally store a separate copy
-- of the underlying table data.
--
-- Instead, it allows us to access data from one or more tables
-- through a single query.
--
-- In this example:
--
-- PersonalInfo contains:
-- StudentID, Name, Address.
--
-- AcademicInfo contains:
-- StudentID, Course, Grade.
--
-- We use INNER JOIN to combine information from both tables.
--
-- StudentID is the common column used to connect the tables.
--
-- The result is a VIEW that displays personal and academic
-- information together.

CREATE VIEW StudentView AS

SELECT
    P.StudentID,
    P.Name,
    P.Address,
    A.Course,
    A.Grade

FROM PersonalInfo P

JOIN AcademicInfo A
    ON P.StudentID = A.StudentID;



-- =========================================================
-- 7. INSTEAD OF UPDATE TRIGGER ON VIEW
-- =========================================================

-- INSTEAD OF UPDATE TRIGGER:
--
-- This trigger executes instead of the original UPDATE
-- operation on the view.
--
-- Why do we need it?
--
-- StudentView combines two different tables:
-- PersonalInfo and AcademicInfo.
--
-- When we update data through a view containing multiple tables,
-- SQL Server may not be able to determine how to update
-- all the underlying tables automatically.
--
-- We use an INSTEAD OF UPDATE trigger to control
-- exactly which tables should be updated.
--
-- IMPORTANT:
-- Inside this trigger, inserted contains the NEW values
-- provided by the UPDATE statement.
--
-- Example:
-- If we update Name and Grade through StudentView:
--
-- inserted.Name  = The new name.
-- inserted.Grade = The new grade.
--
-- We perform TWO separate UPDATE statements:
--
-- 1. Update PersonalInfo:
--    Changes Name and Address.
--
-- 2. Update AcademicInfo:
--    Changes Course and Grade.
--
-- Both updates use StudentID to identify
-- the corresponding records.


CREATE TRIGGER trg_UpdateStudentView ON StudentView
INSTEAD OF UPDATE
AS
BEGIN

    -- STEP 1:
    -- Update the personal information table.
    --
    -- We get the new Name and Address from inserted.
    -- INNER JOIN connects the new values with the
    -- existing records using StudentID.

    UPDATE PersonalInfo

    SET
        Name = I.Name,
        Address = I.Address

    FROM PersonalInfo

    INNER JOIN inserted I
        ON PersonalInfo.StudentID = I.StudentID;


    -- STEP 2:
    -- Update the academic information table.
    --
    -- We get the new Course and Grade from inserted.
    -- Again, StudentID identifies the matching student.

    UPDATE AcademicInfo

    SET
        Course = I.Course,
        Grade = I.Grade

    FROM AcademicInfo

    INNER JOIN inserted I
        ON AcademicInfo.StudentID = I.StudentID;

END;



-- =========================================================
-- 8. INSTEAD OF INSERT TRIGGER ON VIEW
-- =========================================================

-- INSTEAD OF INSERT TRIGGER:
--
-- This trigger executes instead of the original INSERT
-- operation on the view.
--
-- Why do we need it?
--
-- StudentView combines two tables:
-- PersonalInfo and AcademicInfo.
--
-- We want to insert a complete student record
-- through one INSERT statement on the view.
--
-- However, the information actually belongs to two tables.
--
-- Therefore, we use an INSTEAD OF INSERT trigger
-- to split the incoming data into the correct tables.
--
-- IMPORTANT:
-- inserted contains the new records that were submitted
-- through the view.
--
-- We perform TWO INSERT statements:
--
-- 1. Insert personal information into PersonalInfo.
--
-- 2. Insert academic information into AcademicInfo.
--
-- Both INSERT statements read their values
-- from the same inserted logical table.
--
-- IMPORTANT:
-- We insert into PersonalInfo first because AcademicInfo
-- has a FOREIGN KEY referencing PersonalInfo.
--
-- The parent record must exist before inserting
-- the related child record.


CREATE TRIGGER trg_InsertStudentView ON StudentView
INSTEAD OF INSERT
AS
BEGIN

    -- STEP 1:
    -- Insert personal information.
    --
    -- We select StudentID, Name, and Address
    -- from inserted and save them in PersonalInfo.

    INSERT INTO PersonalInfo (StudentID, Name, Address)

    SELECT StudentID, Name, Address
    FROM inserted;


    -- STEP 2:
    -- Insert academic information.
    --
    -- We select StudentID, Course, and Grade
    -- from inserted and save them in AcademicInfo.

    INSERT INTO AcademicInfo (StudentID, Course, Grade)

    SELECT StudentID, Course, Grade
    FROM inserted;

END;