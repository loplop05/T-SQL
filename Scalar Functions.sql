

create function dbo.GetAverageGrade(@Subject nvarchar(20)) returns int 
AS
	begin
	declare @averageGrade int ; 

	select @averageGrade = AVG(GRADE)
	from Students
	where Subject = @Subject

	return @averageGrade

	end


select name , subject ,  dbo.GetAverageGrade(Subject) as AverageGrade 
from teachers 