

if EXISTS (SELECT * FROM Employees WHERE NAME = 'John Smith')
	begin 
		print 'YES FOUND JHON'
	END 
	ELSE 
	begin 
		print 'NOT FOUND JHON'
	END 
