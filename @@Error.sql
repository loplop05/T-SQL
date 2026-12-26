
declare @ErrorValue int 
insert into Employees (Name) values ('John Doe');
set @ErrorValue = @@ERROR 

if @ErrorValue <> 0 
	begin 
		 print 'an error happend with number ' + cast(@ErrorValue as varchar)
		 end
