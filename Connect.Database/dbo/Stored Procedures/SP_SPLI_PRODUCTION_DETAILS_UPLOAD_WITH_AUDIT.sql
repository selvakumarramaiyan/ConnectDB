CREATE PROCEDURE SP_SPLI_PRODUCTION_DETAILS_UPLOAD_WITH_AUDIT                                                                 
(                                                                                                            
@Client_ID int = 0,                                   
@Received_date datetime = null,                                    
@Processed_date datetime,                                                                              
@Start_Time varchar(Max) = null,                                    
@End_Time varchar(Max) = null,                                   
@Process_time varchar(Max) = null,                                   
@Status varchar(Max) = null,                                   
@Processed_By varchar(Max),                                   
@Process_Comments varchar(Max) = null,                                      
@CreatedBy nvarchar(200) = null,                                                
@Active bit = null,                                    
@PROID int = 0 output,                                  
@EE_Name varchar(Max) = null,  -->ClientName                     
@Task_Type varchar(250) = null,                
@BDM int = null,                
@Estimated_Payroll decimal(18, 2) = null,              
@Agency int = null,     
@Count int = null,  
@Process_Min int,  
@Process_Min_Decimal decimal(18,2) = 0,    
@Std_Min int = null,       
    
@QC_Createddate datetime = null,    
@QC_Start varchar(Max) = null,    
@QC_End varchar(Max) = null,    
@QC_Time varchar(50) = null,    
@QC_Createdby varchar(50) = null,    
    
@PracticeArea varchar(100) = null,            
@Shift varchar(20) = null            
)                                                                        
as                                                                        
BEGIN                                          
   INSERT INTO TBL_PRODUCTION (Client_ID,Received_date,Processed_date,Start_Time,End_Time,Process_time,[Status],Processed_By,              
   Process_Comments,CreatedBy,Active,EE_Name,Task_Type,BDM,Estimated_Payroll,Agency,[Count],Process_Min,Std_Min,     
   QC_Createddate, QC_Start, QC_End, QC_Time, QC_Createdby,     
   PracticeArea,[Shift], Process_Min_Decimal)       
   VALUES(@Client_ID,@Received_date,@Processed_date,@Start_Time,@End_Time,@Process_time,@Status,@Processed_By,          
   @Process_Comments,@CreatedBy,@Active,@EE_Name,@Task_Type,@BDM,@Estimated_Payroll,@Agency,@Count,@Process_Min,@Std_Min,     
   @QC_Createddate, @QC_Start, @QC_End, @QC_Time, @QC_Createdby,     
   @PracticeArea,@Shift, @Process_Min_Decimal)                 
   SET @PROID = SCOPE_IDENTITY()                                                                 
END