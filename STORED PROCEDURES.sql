-- =============================================
-- 1. Check Current Database
-- =============================================

SELECT DB_NAME() AS CurrentDatabase;


-- =============================================
-- 2. Create People Table
-- =============================================

CREATE TABLE People (
    PersonID INT IDENTITY(1,1) PRIMARY KEY,
    FirstName NVARCHAR(100),
    LastName NVARCHAR(100),
    Email NVARCHAR(255)
);


-- =============================================
-- 3. INSERT - Add New Person
-- OUTPUT Parameter: Return the newly generated PersonID
-- =============================================

CREATE PROCEDURE SP_AddNewPerson
    @FirstName NVARCHAR(100),
    @LastName NVARCHAR(100),
    @Email NVARCHAR(255),
    @NewPersonID INT OUTPUT
AS
BEGIN
    INSERT INTO People (FirstName, LastName, Email)
    VALUES (@FirstName, @LastName, @Email);

    SET @NewPersonID = SCOPE_IDENTITY();
END


-- Execute INSERT Procedure and receive the new ID

DECLARE @PersonID INT;

EXEC SP_AddNewPerson 
    @FirstName = 'John', 
    @LastName = 'Doe', 
    @Email = 'john.doe@example.com',
    @NewPersonID = @PersonID OUTPUT;

SELECT @PersonID AS NewPersonID;


-- Check Table Data

SELECT * FROM People;


-- =============================================
-- 4. SELECT - Get All People
-- =============================================

CREATE PROCEDURE SP_GetAllPeople
AS
BEGIN
    SELECT * FROM People;
END


-- Execute Procedure

EXEC SP_GetAllPeople;


-- =============================================
-- 5. SELECT - Get Person By ID
-- Using a Regular SELECT Statement
-- =============================================

CREATE PROCEDURE SP_GetPersonByID
    @PersonID INT
AS
BEGIN
    SELECT * FROM People
    WHERE PersonID = @PersonID;
END


-- Execute Procedure

EXEC SP_GetPersonByID 1;


-- =============================================
-- 6. SELECT - Get Person By ID
-- Using OUTPUT Parameters
-- =============================================

CREATE PROCEDURE SP_GetPersonByID2
    @PersonID INT,
    @firstname VARCHAR(20) OUTPUT,
    @lastname VARCHAR(20) OUTPUT,
    @email VARCHAR(20) OUTPUT,
    @IsFound BIT OUTPUT
AS
BEGIN
    IF EXISTS(SELECT 1 FROM People WHERE PersonID = @PersonID)
    BEGIN
        SELECT
            @firstname = firstname,
            @lastname = lastname,
            @email = email
        FROM PEOPLE
        WHERE PERSONID = @PERSONID;

        SET @IsFound = 1;
    END
    ELSE
    BEGIN
        SET @IsFound = 0;
    END
END


-- Execute Procedure and Receive OUTPUT Parameters

DECLARE @FirstName VARCHAR(20),
        @LastName VARCHAR(20),
        @Email VARCHAR(20),
        @IsFound BIT;

EXECUTE SP_GetPersonByID2
    @PersonID = 1,
    @firstname = @FirstName OUTPUT,
    @lastname = @LastName OUTPUT,
    @email = @Email OUTPUT,
    @IsFound = @IsFound OUTPUT;

SELECT
    @FirstName AS FirstName,
    @LastName AS LastName,
    @Email AS Email,
    @IsFound AS IsFound;


-- =============================================
-- 7. UPDATE - Update Existing Person
-- =============================================

CREATE PROCEDURE SP_UpdatePerson
    @PersonID INT,
    @FirstName NVARCHAR(100),
    @LastName NVARCHAR(100),
    @Email NVARCHAR(255)
AS
BEGIN
    UPDATE People
    SET FirstName = @FirstName,
        LastName = @LastName,
        Email = @Email
    WHERE PersonID = @PersonID;
END


-- Execute UPDATE Procedure

EXEC SP_UpdatePerson
    @PersonID = 1,
    @FirstName = 'UpdatedFirstName',
    @LastName = 'UpdatedLastName',
    @Email = 'updated.email@example.com';


-- Check Updated Data

SELECT * FROM People;


-- =============================================
-- 8. DELETE - Delete Person By ID
-- =============================================

CREATE PROCEDURE SP_DeletePerson
    @PersonID INT
AS
BEGIN
    DELETE FROM People
    WHERE PersonID = @PersonID;
END


-- Execute DELETE Procedure

EXEC SP_DeletePerson
    @PersonID = 4;


-- =============================================
-- 9. RETURN - Check If Person Exists
-- RETURN sends an integer status code to the caller
-- =============================================

CREATE PROCEDURE SP_CheckPersonExists
    @PersonID INT
AS
BEGIN
    IF EXISTS(SELECT * FROM people WHERE PersonID = @PersonID)
        RETURN 1;
    ELSE
        RETURN 0;
END


-- Execute Procedure and Capture RETURN Value

DECLARE @Result INT;

EXEC @Result = SP_CheckPersonExists @PersonID = 1;

IF @Result = 1
    PRINT 'FOUND';
ELSE
    PRINT 'NOT FOUND';


-- =============================================
-- 10. View Stored Procedure Definition
-- =============================================

EXEC sp_helptext 'SP_AddNewPerson';