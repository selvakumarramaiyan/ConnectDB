create proc [dbo].[SP_Get_MenuLists_Master_Security]      
as      
Begin      
 Select VId, Training, [Path], ParentId,Active      
 from TBL_Security_Protocol_Master where Active != 0 order by VId asc     
End