

Create proc [dbo].[SP_Update_Test_Time] (
@VId Int,
@UserId Int,
@TestLastDate Date,
@TestTimeSpend Time
)
as begin 
  Update TBL_Users_TimeSpend Set TestLastDate = @TestLastDate, TestTimeSpend = @TestTimeSpend Where VId=@VId and UserId=@UserId
end