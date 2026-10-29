CREATE PROCEDURE SP_Insert_Rework_Production                      
(                      
@Action int,                      
@Client_ID int = 0,                    
@User_ID int = 0,                    
@PrevProdID int = null,           
@AuditPrevProdID int = null,    
@Received_date datetime,                     
@Processed_date datetime,                     
@Process varchar(Max) = null,                                           
@SubProcess varchar(Max) = null,                                 
@Client_Name_Email_Subject varchar(Max) = null,                       
@Count int = null,                      
@Status varchar(Max) = null,   
@Process_time varchar(50) = null,   
@Processed_By varchar(Max) = null,                                           
@Process_Comments varchar(Max) = null,                                              
@CreatedBy nvarchar(200) = null,                                                                         
@Audit_Error varchar(50) = null,                    
@Audit_Error_Count int = null,                    
@Issue_Description varchar(Max) = null,                     
@Audit_Status varchar(50) = null,                     
@Active bit,                                            
@PROID int = 0 output,                         
@EE_Name varchar(Max) = null,                       
@Activity_Id varchar(50) = null,                      
                      
@Task_Type varchar(250) = null,                      
@BDM int = null,               
@Agency int = null,            
@Estimated_Payroll decimal(18, 2) =null                    
)                      
AS                      
BEGIN                      
SET NOCOUNT ON;                      
                      
  IF (@Action = 1) --Other All Clients                      
  BEGIN                      
 INSERT INTO TBL_PRODUCTION                      
 (                      
  Client_ID, [User_ID], PrevProdID, Processed_date, Received_date, Process, SubProcess,                      
  Client_Name_Email_Subject, [Count], [Status], Processed_By, Process_Comments, Createdby,                      
  Audit_Error, Audit_Error_Count, Issue_Description, Audit_Status,                      
  Active, EE_Name, Activity_ID                      
 )                      
 VALUES                      
 (                      
  @Client_ID, @User_ID, @PrevProdID, @Processed_date, @Received_date, @Process, @SubProcess,                      
  @Client_Name_Email_Subject, @Count, @Status, @Processed_By, @Process_Comments, @CreatedBy,                      
  @Audit_Error, @Audit_Error_Count, @Issue_Description, @Audit_Status,                      
  @Active, @EE_Name, @Activity_Id                      
 );                      
  END                      
                      
  ELSE IF (@Action = 2) --SPLI                       
  BEGIN                      
 INSERT INTO TBL_PRODUCTION                      
 (                      
  Client_ID, PrevProdID, Processed_date, Received_date, Task_Type, BDM,                      
  Agency, [Count], [Status], Processed_By, Process_Comments, Createdby,                      
  Audit_Error, Audit_Error_Count, Issue_Description, Audit_Status,                      
  Active, EE_Name, Estimated_Payroll                      
  )                      
 VALUES                      
 (                      
  @Client_ID, @PrevProdID, @Processed_date, @Received_date, @Task_Type, @BDM,                      
  @Agency, @Count, @Status, @Processed_By, @Process_Comments, @Createdby,                      
  @Audit_Error, @Audit_Error_Count, @Issue_Description, @Audit_Status,                      
  @Active, @EE_Name, @Estimated_Payroll                   
 );                      
  END                      
                      
        
IF (@Action = 3) --Other All Clients For Assing option                     
  BEGIN                      
 INSERT INTO TBL_PRODUCTION                      
 (                      
  Client_ID, [User_ID], PrevProdID, Processed_date, Received_date, Process, SubProcess,                 
  Client_Name_Email_Subject, [Count], [Status], Processed_By, Process_Comments, Createdby,                      
  Active, EE_Name, Activity_ID                      
 )                      
 VALUES                      
 (                      
  @Client_ID, @User_ID, @PrevProdID, @Processed_date, @Received_date, @Process, @SubProcess,                      
  @Client_Name_Email_Subject, @Count, @Status, @Processed_By, @Process_Comments, @CreatedBy,                      
  @Active, @EE_Name, @Activity_Id                   
 );                      
  END       
      
    
IF (@Action = 4) --For Audit assign option                     
BEGIN                      
 INSERT INTO TBL_PRODUCTION                      
 (                      
  Client_ID, [User_ID], AuditPrevProdID, Received_date, Processed_date, Process, SubProcess,                      
  Client_Name_Email_Subject, [Count], [Status], Process_time, Processed_By, Process_Comments, Createdby,                      
  Active, EE_Name, Activity_ID                      
 )                      
 VALUES                      
 (                      
  @Client_ID, @User_ID, @AuditPrevProdID, @Received_date, @Processed_date, @Process, @SubProcess,                      
  @Client_Name_Email_Subject, @Count, @Status, @Process_time, @Processed_By, @Process_Comments, @CreatedBy,                      
  @Active, @EE_Name, @Activity_Id                    
 );                      
END             
      
-- Return inserted Production ID                      
SET @PROID = SCOPE_IDENTITY();                      
                      
END;