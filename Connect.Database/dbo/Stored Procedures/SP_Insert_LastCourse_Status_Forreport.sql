create proc [dbo].[SP_Insert_LastCourse_Status_Forreport]
@UserId int,
@VId int,
@EmpId nvarchar(50),
@EmpName nvarchar(400),
@Department nvarchar(200),
@Module nvarchar(200),
@LastCourse nvarchar(200),
@AssignedDate date,
@CompletedDate date,
@Active int
as begin
  insert into TBL_LastCourse_Status_Forreport values(@UserId,@VId,@EmpId,@EmpName,@Department,@Module,@LastCourse,@AssignedDate,@CompletedDate,@Active)
end