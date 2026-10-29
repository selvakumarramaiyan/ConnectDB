CREATE PROC [dbo].[SP_Ins_Result_Details_History] (
@Rid int,
@UserID int,
@Process int,
@ProcessName nvarchar(500),
@Subprocess int,
@SubprocessName nvarchar(500),
@Mark real,
@Total real,
@Attempt int,
@Award nvarchar(20),
@Status nvarchar(50),
@EmpId nvarchar(50),
@Empname nvarchar(500),
@CreatedDate datetime,
@Active int
)
as begin
  insert into TBL_Result_Details_History (Rid,UserID,Process,ProcessName,Subprocess,SubprocessName,Mark,Total,Attempt,Award,[Status],EmpId,Empname,CreatedDate,Active) 
    values(@Rid,@UserID,@Process,@ProcessName,@Subprocess,@SubprocessName,@Mark,@Total,@Attempt,@Award,@Status,@EmpId,@Empname,@CreatedDate,@Active)
end