

use C21_DB1


create table #tempEmployees
(

employeeid  int , 
name varchar(20) not null , 
department varchar(20) , 

)

insert into #tempEmployees values (1,'Ammar','sales')
insert into #tempEmployees values (2,'salem','sales')

select * from #tempEmployees where department = 'sales'


drop table #tempEmployees