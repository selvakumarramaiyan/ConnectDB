CREATE Proc [dbo].[SP_Update_Result_To_User] (  
@UserID int,  
@Subprocess int,  
@Mark real,  
@Attempt int,  
@Award nvarchar(20),  
@Status nvarchar(50),  
@FilePath nvarchar(MAX),  
@CreatedDate datetime,  
@Active int  
)  
as begin  
  update TBL_Result_Details Set Mark=@Mark,Attempt=@Attempt,Award=@Award,[Status]=@Status,FilePath=@FilePath,CreatedDate=@CreatedDate   
     Where UserID=@UserID and Subprocess=@Subprocess and Active=@Active;  
end;