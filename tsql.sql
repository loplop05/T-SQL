


declare @DepartmentID int ; 
declare @DepartmentName varchar(20) ; 
declare @StartDate Date ; 
declare @EndDate Date ; 
declare @TotalEmployees int ; 

set @DepartmentID = 3 ;
set @DepartmentName = 'Sales' ; 
SET @StartDate = '2023-01-01'; -- Set start date for the report
SET @EndDate = '2023-12-31'; -- Set end date for the report

select @DepartmentName = name from Departments where DepartmentID = @DepartmentID;

select @TotalEmployees = Count(*)
from Employees where DepartmentID = @DepartmentID
and HireDate between @StartDate and @EndDate ; 

PRINT 'Department Report';
PRINT 'Department Name: ' + @DepartmentName;
PRINT 'Reporting Period: ' + CAST(@StartDate AS VARCHAR) + ' to ' + CAST(@EndDate AS VARCHAR);
PRINT 'Total Employees Hired in ' + CAST(YEAR(@StartDate) AS VARCHAR) + ': ' + CAST(@TotalEmployees AS VARCHAR);
