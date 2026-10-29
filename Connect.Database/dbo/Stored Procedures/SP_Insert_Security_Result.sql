CREATE Proc [dbo].[SP_Insert_Security_Result] (          
 @UserId int,          
 @EmpId nvarchar(50),          
 @Empname nvarchar(500),          
 @DepartmentId int,          
 @DepartmentName nvarchar(500),          
 @CourseId int,          
 @CourseName nvarchar(500),          
 @Mark real,          
 @Total real,          
 @Attempt int,          
 @Status nvarchar(50),          
 @CompletedDate datetime,          
 @Active int          
 )          
 as begin          
   insert into TBL_Security_Result_Details (UserId,EmpId,Empname,DepartmentId,DepartmentName,CourseId,CourseName,Mark,Total,Attempt,[Status],CompletedDate,Active)       
   values(@UserId,@EmpId,@Empname,@DepartmentId,@DepartmentName,@CourseId,@CourseName,@Mark,@Total,@Attempt,@Status,@CompletedDate,@Active)         
 end