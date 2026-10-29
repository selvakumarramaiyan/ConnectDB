  
-------------SP 3  
CREATE proc [dbo].[SP_Get_MenuLists_Master]  
as  
Begin  
 Select VId, Training, Path, ParentId,Active  
 from TBL_LMS_MenuLists_Master where Active != 0 order by VId asc 
End