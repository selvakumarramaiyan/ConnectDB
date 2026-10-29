CREATE PROCEDURE [dbo].[SP_TBL_PRODUCTION_DETAILS]                                                                        
(                                                                                                            
@ACTION int,                                   
@Client_ID int = 0,                                   
@User_ID int = 0,                                   
@Received_date datetime,                                    
@Processed_date datetime,                                                             
@Process varchar(Max) = null,                                   
@SubProcess varchar(Max) = null,                         
@Client_Name_Email_Subject varchar(Max) = null,                                   
@Count int = 0,                                   
@Start_Time varchar(Max) = null,                                    
@End_Time varchar(Max) = null,                                   
@Process_time varchar(Max) = null,                                   
@Status varchar(Max) = null,                                   
@Processed_By varchar(Max) = null,                                   
@Process_Comments varchar(Max) = null,                                      
@CreatedBy nvarchar(200) = null,                                                
@Active bit,                                    
@PROID int = 0 output,                                  
@Insured_Payroll_Date datetime = null,                                  
@EE_Name varchar(Max) = null,                                   
@File_Name varchar(Max) = null,                                   
@Queries varchar(Max) = null,                                   
@Live_Demo varchar(Max) = null,                                  
@Audit_Count int = 0,                                  
@Process_Min int = 0,        
@Process_Min_Decimal decimal(18,2) = 0,        
@Std_Min int = 0,                          
@Activity_ID varchar(50) = null,                    
@Comments varchar(max) = null,            
@PracticeArea varchar(100) = null,            
@Shift varchar(20) = null,  
@PrevProdID int = null  
)                                                                        
as                                                                        
BEGIN                                          
  IF (@ACTION = 1)                                          
   BEGIN                                                                    
   INSERT INTO TBL_PRODUCTION VALUES(@Client_ID,@User_ID,null,@Received_date,@Processed_date,@Process,@SubProcess,                                  
   @Client_Name_Email_Subject,@Count,@Start_Time,@End_Time,@Process_time,@Status,@Processed_By,@Process_Comments,                                  
   NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,@CreatedBy,GETDATE(),                                  
   @Insured_Payroll_Date,@EE_Name,@File_Name,@Queries,NULL,NULL,NULL,@Live_Demo,                                  
   @Audit_Count,null,null,@Process_Min, @Std_Min, @Activity_ID, @PracticeArea, @Shift, @Process_Min_Decimal)                                  
   SET @PROID = SCOPE_IDENTITY()                                                                 
   END                       
IF (@ACTION = 6)                                          
   BEGIN                                                                    
   INSERT INTO TBL_PRODUCTION VALUES(@Client_ID,@User_ID,null,@Received_date,@Processed_date,@Process,@SubProcess,                                  
   @Client_Name_Email_Subject,@Count,@Start_Time,@End_Time,@Process_time,@Status,@Processed_By,@Process_Comments,                                  
   NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL, @Comments,1,@CreatedBy,GETDATE(),                                  
   @Insured_Payroll_Date,@EE_Name,@File_Name,@Queries,NULL,NULL,NULL,@Live_Demo,                                  
   @Audit_Count,null,null,@Process_Min, @Std_Min, @Activity_ID, @PracticeArea, @Shift, @Process_Min_Decimal)                                  
   SET @PROID = SCOPE_IDENTITY()                                                            
END   
  
IF (@ACTION = 7)                                          
   BEGIN                                                                    
   INSERT INTO TBL_PRODUCTION VALUES(@Client_ID,@User_ID,@PrevProdID,@Received_date,@Processed_date,@Process,@SubProcess,                                  
   @Client_Name_Email_Subject,@Count,@Start_Time,@End_Time,@Process_time,@Status,@Processed_By,@Process_Comments,                                  
   NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL, @Comments,1,@CreatedBy,GETDATE(),                                  
   @Insured_Payroll_Date,@EE_Name,@File_Name,@Queries,NULL,NULL,NULL,@Live_Demo,                                  
   @Audit_Count,null,null,@Process_Min, @Std_Min, @Activity_ID, @PracticeArea, @Shift, @Process_Min_Decimal)                                  
   SET @PROID = SCOPE_IDENTITY()                                                             
END            
  
  IF(@ACTION = 2)                                                                        
   BEGIN                                                                     
   UPDATE TBL_PRODUCTION set                                   
   Received_date=@Received_date,Processed_date=@Processed_date,Process=@Process,SubProcess=@SubProcess,      
   Client_Name_Email_Subject=@Client_Name_Email_Subject, [Count]=@Count,Start_Time=@Start_Time,End_Time=@End_Time,Process_time=@Process_time,      
   [Status]=@Status, Processed_By=@Processed_By,Process_Comments=@Process_Comments, Insured_Payroll_Date=@Insured_Payroll_Date,EE_Name=@EE_Name,      
   [File_Name]=@File_Name,Queries=@Queries, Audit_Count=@Audit_Count,Process_Min=@Process_Min,Std_Min =@Std_Min, Activity_ID=@Activity_ID,    
   Process_Min_Decimal = @Process_Min_Decimal    
   where ProductionID=@PROID                                                               
   END                                    
    IF(@ACTION = 5)                                                                        
   BEGIN                                                                        
   UPDATE TBL_PRODUCTION set                                   
   Received_date=Received_date,Processed_date=@Processed_date,Process=@Process,SubProcess=@SubProcess,      
   Client_Name_Email_Subject=@Client_Name_Email_Subject,                                  
   [Count]=@Count,Start_Time=@Start_Time,End_Time=@End_Time,Process_time=@Process_time,Status=@Status,                                  
   Processed_By=@Processed_By,Process_Comments=@Process_Comments,                                  
   Insured_Payroll_Date=@Insured_Payroll_Date,                                  
   EE_Name=@EE_Name,[File_Name]=@File_Name,Queries=@Queries,                                
   Audit_Count=@Audit_Count, Activity_ID=@Activity_ID                                 
    where ProductionID=@PROID                                     
   END                                                               
  IF(@ACTION = 3)                                                 
   BEGIN                                                                        
   DELETE FROM TBL_PRODUCTION where ProductionID=@PROID                                                          
   END                                               
  if(@ACTION = 4)                                                                        
   BEGIN                                                                   
   SELECT * FROM TBL_PRODUCTION WHERE ACTIVE=1                                                            
   END                                                    
END