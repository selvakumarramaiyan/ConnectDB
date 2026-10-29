CREATE Proc [dbo].[SP_Update_PreDomain_Result] (
 @UserID int,
 @Process int,
 @ProcessName nvarchar(500),
 @Subprocess int,
 @SubprocessName nvarchar(500),
 @Mark real,
 @Total real,
 @Attempt int,
 @Status nvarchar(50),
 @EmpId nvarchar(50),
 @Empname nvarchar(500),
 @CreatedDate datetime,
 @Active int
 )
 as begin
   update TBL_PreDomain_Result_Details set Process=@Process,ProcessName=@ProcessName,SubprocessName=@SubprocessName,Mark=@Mark, 
     Total=@Total,Attempt=@Attempt,[Status]=@Status,EmpId=@EmpId,Empname=@Empname,CreatedDate=@CreatedDate
       where UserID=@UserID and Subprocess=@Subprocess and Active=@Active
 end