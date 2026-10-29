
create proc [dbo].[SP_Update_TDS_MenuLists_Users]
(
@Vid int,
@UserId int,
@Training nvarchar(100),
@ProcessTraining int,
@Path nvarchar(100),
@VideoId nvarchar(500),
@VFlag int,
@OrderId int,
@ParentId int,
@Active int
)
as begin
insert into TBL_TDS_MenuLists_Users (Vid,UserId,Training,ProcessTraining,Path,VideoId,VFlag,OrderId,ParentID,Active) values(@Vid,@UserId,@Training,@ProcessTraining,@Path,@VideoId,@VFlag,@OrderId,@ParentID,@Active);
end;