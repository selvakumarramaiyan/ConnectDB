CREATE proc [dbo].[SP_Get_MenuLists_Users_Security] (        
@UserId int        
)        
As begin         
  select * from TBL_Security_Protocol_Users where UserId = @UserId order by VId asc      
end