Create proc [dbo].[SP_Update_Total_Time] (
@VId Int,
@UserId Int,
@TotalTimeSpend Time
)
as begin 
  Update TBL_Users_TimeSpend Set TotalTimeSpend = @TotalTimeSpend Where VId=@VId and UserId=@UserId;
end