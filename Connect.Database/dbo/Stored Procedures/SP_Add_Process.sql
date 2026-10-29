    
-------------SP 1      
CREATE proc [dbo].[SP_Add_Process] (      
@Training nvarchar(100),      
@ProcessTraining int,      
@Path nvarchar(500),      
@VideoId nvarchar(100),      
@VFlag int,      
@OrderId int,      
@ModuleId int,    
@ParentId int, 
@Description nvarchar(max),
@Active int )      
as begin      
  insert into TBL_LMS_MenuLists_Master values(@Training,@ProcessTraining,@Path,@VideoId,@VFlag,@OrderId,@ModuleId,@ParentID,@Description,@Active);      
end