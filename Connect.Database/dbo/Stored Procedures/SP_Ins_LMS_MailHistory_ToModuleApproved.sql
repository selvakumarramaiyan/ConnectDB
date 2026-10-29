create proc [dbo].[SP_Ins_LMS_MailHistory_ToModuleApproved] (
@UserId int,
@EmpId varchar(50),
@EmpName varchar(500),
@Description varchar(500),
@From varchar(100),
@To varchar(100),
@ProcessDate datetime,
@Active int 
)
as begin
  insert into TBL_LMS_Mail_History (UserId,EmpId,EmpName,[Description],[From],[To],ProcessDate,Active) values(@UserId,@EmpId,@EmpName,@Description,@From,@To,@ProcessDate,@Active)
end