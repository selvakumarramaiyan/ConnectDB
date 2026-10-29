
Create proc [dbo].[SP_Update_Video_Time] (
@VId Int,
@UserId Int,
@VideoLastDate Date,
@VideoTimeSpend Time
)
as begin 
  Update TBL_Users_TimeSpend Set VideoLastDate = @VideoLastDate, VideoTimeSpend = @VideoTimeSpend Where VId=@VId and UserId=@UserId
end