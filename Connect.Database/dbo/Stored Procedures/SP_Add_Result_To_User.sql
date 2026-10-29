CREATE proc [dbo].[SP_Add_Result_To_User] (  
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
@FilePath nvarchar(MAX),  
@CreatedDate datetime,  
@Active int  
)  
as begin  
  insert into TBL_Result_Details (UserID,Process,ProcessName,Subprocess,SubprocessName,Mark,Total,Attempt,Award,[Status],EmpId,Empname,FilePath,CreatedDate,Active)   
    values(@UserID,@Process,@ProcessName,@Subprocess,@SubprocessName,@Mark,@Total,@Attempt,@Award,@Status,@EmpId,@Empname,@FilePath,@CreatedDate,@Active)  
end