create PROCEDURE [dbo].[sp_FILE_ATTACH]       
(                                                                          
@Action int,       
@FileId int,      
@ClientID int,  
@ProcessID int,  
@SubProcessID int,  
@FileName varchar(200)=null,      
@FileSize float,      
@FileType varchar(200)=null,      
@FileCat varchar(200)=null,      
@FilePath varchar(300)=null,       
@CreatedDate varchar(100)=null,      
@UserID int,      
@CreatedBy varchar(50)=null,                             
@Active int    
     
      
        
)                                      
as                                      
BEGIN        
  IF (@ACTION = 1)        
   BEGIN                                  
   INSERT INTO TBL_FILE_ATTACH VALUES(@ClientID,@ProcessID,@SubProcessID,@FileName,@FileSize,@FileType,@FileCat,@FilePath,CONVERT(varchar, @CreatedDate,5),@CreatedBy,@UserID,@Active)                           
   END                                      
  IF(@ACTION = 2)                                      
   BEGIN                                      
   UPDATE TBL_FILE_ATTACH set FileName=@FileName,FileSize=@FileSize,FileType=@FileType,FileCat=@FileCat,FilePath=@FilePath,CreatedDate=CONVERT(VARCHAR(19), @CreatedDate, 5),CreatedBy=@CreatedBy,UserID=@UserID where FileId =@FileId        
  
    
                  
   END                              
  IF(@ACTION = 3)                                      
   BEGIN                                      
   UPDATE TBL_FILE_ATTACH  set Active=0 where FileId =@FileId                            
   END             
  if(@ACTION = 4)                                      
   BEGIN                                      
   SELECT * FROM TBL_FILE_ATTACH  WHERE ACTIVE=1 and ClientID=@ClientID                      
   END        
   if(@ACTION = 5)                                      
   BEGIN                                      
   DELETE FROM TBL_FILE_ATTACH  WHERE FileId =@FileId                       
   END       
   if(@ACTION = 6)                                      
   BEGIN                                      
   SELECT * FROM TBL_FILE_ATTACH  WHERE Active=1                       
   END 
                                   
END