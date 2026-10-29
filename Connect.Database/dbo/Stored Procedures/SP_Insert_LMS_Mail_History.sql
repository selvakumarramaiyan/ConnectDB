CREATE proc [dbo].[SP_Insert_LMS_Mail_History] (
@UserId int,
@EmpId varchar(50),
@EmpName varchar(500),
@Description varchar(500),
@From varchar(100),
@To varchar(100),
@CarbonCopy varchar(100),
@ReportingManagerID int,
@ReportingManagerName varchar(500),
@ProcessDate datetime,
@Active int 
)
as begin
  insert into TBL_LMS_Mail_History values(@UserId,@EmpId,@EmpName,@Description,@From,@To,@CarbonCopy,@ReportingManagerID,@ReportingManagerName,@ProcessDate,@Active)
end