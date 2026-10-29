Create proc [dbo].[SP_Insert_SOP](
@CompiledId int,
@ClientName Nvarchar(500),
@Process Nvarchar(500),
@SubProcess Nvarchar(500),
@SOPList Nvarchar(Max),
@SOPPath Nvarchar(Max),
@UploadedDate datetime,
@Active int
)
as begin
  insert into TBL_SOP_Info values(@CompiledId,@ClientName,@Process,@SubProcess,@SOPList,@SOPPath,@UploadedDate,@Active)
end