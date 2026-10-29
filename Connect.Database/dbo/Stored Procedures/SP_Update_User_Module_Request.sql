CREATE proc [dbo].[SP_Update_User_Module_Request] (
@VId int,
@UserID int,
@StatusID int,
@Status varchar(50),
@ApprovedDate datetime,
@Active int
)
as begin
  update TBL_User_Module_Request set StatusID=@StatusID, [Status]=@Status, ApprovedDate = @ApprovedDate 
  where @UserID = UserID and VId = @VId and @Active = Active
end