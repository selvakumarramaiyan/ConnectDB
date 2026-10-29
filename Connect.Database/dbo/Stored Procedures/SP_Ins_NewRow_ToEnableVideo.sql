Create proc SP_Ins_NewRow_ToEnableVideo (
@UserId Int,
@Process Int,
@ProcessName nvarchar(500),
@Subprocess Int,
@SubprocessName nvarchar(500),
@Attempt Int,
@Total Real,
@EmpId nvarchar(50),
@EmpName nvarchar(500),
@Active Int
)
as begin
  Insert Into TBL_Result_Details (UserId,Process,ProcessName,Subprocess,SubprocessName,Total,Attempt,EmpId,EmpName,Active) 
    Values(@UserId,@Process,@ProcessName,@Subprocess,@SubprocessName,@Total,@Attempt,@EmpId,@EmpName,@Active)
end