Create proc [dbo].[SP_Store_Video_Time] (
@VId Int,
@UserId Int,
@Training nvarchar(100),
@Module NVarchar(100),
@SubModule NVarchar(100),
@SubProcess NVarchar(100),
@ParentId Int,
@VideoLastDate Date,
@VideoTimeSpend Time,
@Active Int 
)
as begin 
  insert into TBL_Users_TimeSpend (VId,UserId,Training,Module,SubModule,SubProcess,ParentId,VideoLastDate,VideoTimeSpend,Active)
  Values(@VId,@UserId,@Training,@Module,@SubModule,@SubProcess,@ParentId,@VideoLastDate,@VideoTimeSpend,@Active)
end