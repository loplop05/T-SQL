
use C21_DB1

DECLARE @counter int = 1 ; 

while @counter <=5 
	begin 
	print 'Counter = ' + CAST(@counter as varchar)
	set @counter = @counter+1 

	end 


/*

 Example 2: Iterating Over a Table 
  03 Example 3 - Loop with Conditional Exit 
*/


DECLARE @EmployeeID int ; 
declare @Name varchar(40) ; 
declare @MaxID int ; 

select @EmployeeID = min(EmployeeID) from Employees ; 

select @MaxID = max(EmployeeID) from Employees ; 


while @EmployeeID is not null and @EmployeeID <= @MaxID 
	
BEGIN
		SELECT @NAME = NAME FROM Employees WHERE EmployeeID =  @EmployeeID;
		PRINT @NAME ;

		SELECT @EmployeeID = MIN(EMPLOYEEID) FROM EMPLOYEES WHERE  EmployeeID > @EmployeeID 

END

 

 
/*

  03 Example 3 - Loop with Conditional Exit 
*/

DECLARE @Balance DECIMAL(10, 2) = 100.00;
DECLARE @Withdrawal DECIMAL(10, 2) = 30.00;

WHILE @Balance >= @Withdrawal
BEGIN
    SET @Balance -= @Withdrawal;
    PRINT 'Withdrawal successful. New Balance: $' + CAST(@Balance AS VARCHAR(20));
END;

PRINT 'Operation ended: Insufficient funds ($' + CAST(@Balance AS VARCHAR(20)) + ') to withdraw $' + CAST(@Withdrawal AS VARCHAR(20));




