use C21_DB1
/*

Simple Case statement
*/
SELECT EmployeeID , 
	CASE DepartmentID
	when 1 then 'Engineering'
	when 2 then 'human resources'
	when 3 then 'sales' 
	else 'other'
	END AS DepartmentName
from Employees;



/*

Searched Case statement
*/


select SaleID , SaleAmount  , 
CASE 
	when SaleAmount <= 100 then 'weak'
	when SaleAmount between 101 and 200 then 'Good'
	when SaleAmount > 300 then 'Excellent'
	ELSE 'NOT SPECIFIED'
END AS SaleLevel 

from Sales;




/*

   Using CASE in ORDER BY (Custom Sorting) 
*/

SELECT  * 
from sales 
order by 
	CASE 
		when saleamount > 150 then 1
		else 2 
	END ,saleamount ; 

/*

      CASE in UPDATE Statements (Conditional Data Modification) 
*/

UPDATE Employees2
SET Salary = 
    CASE 
        WHEN PerformanceRating > 90 THEN Salary * 1.15
        WHEN PerformanceRating BETWEEN 75 AND 90 THEN Salary * 1.10
		WHEN PerformanceRating BETWEEN 50 AND 74 THEN Salary * 1.05
        ELSE Salary
    END;


/*

      CASE in UPDATE Statements (Conditional Data Modification) 
*/

select name,department,salary,performancerating,
Bonus = 
	CASE 
		WHEN DEPARTMENT = 'Sales' then 
		case 
			when performancerating > 90 then salary*0.15
			when performancerating between 75 and 90 then salary*0.10
			else salary *0.05 
		end 

		WHEN DEPARTMENT = 'HR' then 
		case 
			when performancerating > 90 then salary*0.25
			when performancerating between 75 and 90 then salary*0.11
			else salary *0.005 
		end 


		ELSE 
		case 
			when performancerating > 90 then salary*0.6
			when performancerating between 75 and 90 then salary*0.12
			else salary *0.015 
		end 
	END

from Employees2 ;





/*

    ASE statement within a GROUP BY 
*/

 
 select performancecategory , count(*) as NumberOfEmployees 
 , AVG(salary) as AverageSalary  ,

 from (
 
 select name,salary,
 CASE 
	when performancerating>=80 then 'high'
	when performancerating >=60 then 'Medium'
	else 'low'
End as PerformanceCategory 

 from Employees2
 ) as PerformanceTable

GROUP BY PerformanceCategory;










