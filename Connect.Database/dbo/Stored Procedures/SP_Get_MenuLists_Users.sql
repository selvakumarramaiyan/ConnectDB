-------------SP 4    
CREATE proc [dbo].[SP_Get_MenuLists_Users] (    
@UserId int    
)    
As begin     
  select * from TBL_LMS_MenuLists_Users where UserId = @UserId order by Vid asc  
end