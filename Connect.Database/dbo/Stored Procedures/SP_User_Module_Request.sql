CREATE proc [dbo].[SP_User_Module_Request] ( 
@EmpId varchar(50),
@EmpName varchar(500),
@UserID int,
@VId int,
@ModuleName varchar(500),
@ReportingManagerID int,
@ReportingManagerName Varchar(500),
@StatusID int,
@AdminStatus int,
@LMSAdminID int,
@LMSAdminName varchar(500),
@RequestedDate datetime,
@Active int
)
as begin
  insert into TBL_User_Module_Request (EmpId,EmpName,UserID,VId,ModuleName,ReportingManagerID,ReportingManagerName,StatusID,
  AdminStatus,LMSAdminID,LMSAdminName,RequestedDate,Active) 
  values(@EmpId,@EmpName,@UserID,@VId,@ModuleName,@ReportingManagerID,@ReportingManagerName,@StatusID,@AdminStatus,
  @LMSAdminID,@LMSAdminName,@RequestedDate,@Active)
end