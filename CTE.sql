CREATE TABLE Employees6 (
    EmployeeId INT PRIMARY KEY,
    Name VARCHAR(100),
    Sales DECIMAL(10, 2),
    Department VARCHAR(50)
);

INSERT INTO Employees6 (EmployeeId, Name, Sales, Department) VALUES
(1, 'John Doe', 50000.00, 'Sales'),
(2, 'Jane Smith', 40000.00, 'Sales'),
(3, 'Alice Johnson', 60000.00, 'Marketing'),
(4, 'Bob Williams', 45000.00, 'Sales'),
(5, 'Mike Brown', 55000.00, 'IT');



select * from 
(
select employeeid , name , sales 
from Employees6
where Department = 'Sales'

)SalesStaff


with salesStaff as 
(
select employeeid , name , sales 
from Employees6
where Department = 'Sales'
)
select * from salesStaff



with numbers as (

select 1 as number
union all 
select number + 1 from numbers where number <10 




)select * from numbers





CREATE TABLE Employees7 (
    EmployeeID INT PRIMARY KEY,
    ManagerID INT NULL,
    Name VARCHAR(50)
);

INSERT INTO Employees7 (EmployeeID, ManagerID, Name)
VALUES
    (1, NULL, 'CEO'),
    (2, 1, 'VP of Sales'),
    (3, 1, 'VP of Marketing'),
    (4, 2, 'Sales Manager'),
    (5, 2, 'Sales Representative'),
    (6, 3, 'Marketing Manager'),
    (7, 4, 'Sales Associate'),
    (8, 6, 'Marketing Specialist'),
	(9, 1, 'VP IT');



WITH EmployeeTreeHierarchy AS (
    -- Anchor member: This selects the root of the hierarchy (CEO in this case) and starts at Level 0
    SELECT EmployeeID, 
	ManagerID, Name, 
	CAST(Name AS VARCHAR(MAX)) AS 'Hierarchy', 0 AS Level
    FROM Employees7
    WHERE ManagerID IS NULL

    UNION ALL

    -- Recursive member: This part of the CTE builds the hierarchy and increments the Level by 1
    SELECT e.EmployeeID, e.ManagerID, e.Name, 
	CAST(ETH.Hierarchy + ' -> ' + e.Name AS VARCHAR(MAX)), 
	ETH.Level + 1 AS Level
    FROM Employees7 e
    INNER JOIN EmployeeTreeHierarchy ETH ON e.ManagerID = ETH.EmployeeID
)
-- This SELECT statement retrieves the hierarchical data with Level
SELECT * FROM EmployeeTreeHierarchy
ORDER BY Hierarchy;


