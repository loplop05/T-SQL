





BEGIN TRY
    -- Insert a record into the Employees table
    INSERT INTO Employees3 (EmployeeID, Name, Position) VALUES (1, 'John Doe', 'Sales Manager');
    
    -- Attempt to insert a duplicate record which will cause an error
    INSERT INTO Employees3 (EmployeeID, Name, Position) VALUES (1, 'Jane Smith', 'Marketing Manager');
END TRY
BEGIN CATCH
    -- Handle the error
    PRINT 'An error occurred: '  + ERROR_MESSAGE();
    PRINT 'An error occurred: '  + CAST(ERROR_NUMBER() AS VARCHAR);
    -- Rollback the transaction if any
END CATCH




/*

ERROR FUNCTIONS 
*/
BEGIN TRY 
 SELECT 1/0 
 END TRY 
BEGIN CATCH
SELECT
ERROR_NUMBER() AS ErrorNumber,
ERROR_SEVERITY() AS ErrorSeverity,
ERROR_STATE() AS ErrorState,
ERROR_PROCEDURE() AS ErrorProcedure,
ERROR_MESSAGE() AS ErrorMessage;
END CATCH


/*
@@ROWCOUNT
*/
UPDATE Employees SET DepartmentID = 3 WHERE DepartmentID =4;

SELECT @@ROWCOUNT AS RowsAffected;


