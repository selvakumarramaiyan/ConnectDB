  
  
  
  
CREATE proc [dbo].[SP_Add_Process_InTDS] (  
@Training nvarchar(100),  
@ProcessTraining int,  
@Path nvarchar(500),  
@VideoId nvarchar(100),  
@VFlag int,  
@OrderId int,  
@ModuleId int,	 
@ParentId int,  
@Active int )  
as begin  
  insert into TBL_TDS_MenuLists_Master values(@Training,@ProcessTraining,@Path,@VideoId,@VFlag,@OrderId,@ModuleId,@ParentID,@Active);  
end