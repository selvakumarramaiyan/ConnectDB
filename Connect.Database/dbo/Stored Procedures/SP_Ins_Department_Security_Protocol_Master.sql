CREATE proc [dbo].[SP_Ins_Department_Security_Protocol_Master] (    
@Training nvarchar(100),    
@Path nvarchar(500),    
@VideoId nvarchar (100),    
@VFlag int,    
@OrderId int,    
@ModuleId int,    
@ParentId int,    
@Description nvarchar(MAX),    
@Active int,    
@IsCompleted int    
)    
as begin    
  insert into TBL_Security_Protocol_Master (Training,[Path],VideoId,VFlag,OrderId,ModuleId,ParentId,[Description],Active,IsCompleted)     
    values(@Training,@Path,@VideoId,@VFlag,@OrderId,@ModuleId,@ParentId,@Description,@Active,@IsCompleted);    
end