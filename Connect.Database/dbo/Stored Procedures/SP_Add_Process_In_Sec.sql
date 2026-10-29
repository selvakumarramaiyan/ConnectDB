CREATE proc SP_Add_Process_In_Sec (              
@Training nvarchar(100),              
@Path nvarchar(500),              
@VideoId nvarchar(100),              
@VFlag int,              
@OrderId int,              
@ModuleId int,            
@ParentId int,         
@Description nvarchar(max),        
@Active int,     
@IsCompleted int )              
as begin              
  insert into TBL_Security_Protocol_Master (Training,[Path],VideoId,VFlag,OrderId,ModuleId,ParentID,[Description],Active,IsCompleted)     
  values(@Training,@Path,@VideoId,@VFlag,@OrderId,@ModuleId,@ParentID,@Description,@Active,@IsCompleted);              
end