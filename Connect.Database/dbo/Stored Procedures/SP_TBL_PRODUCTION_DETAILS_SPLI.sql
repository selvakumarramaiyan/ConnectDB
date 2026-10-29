CREATE PROCEDURE SP_TBL_PRODUCTION_DETAILS_SPLI                                                             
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
@Process_Min int,  
@Process_Min_Decimal decimal(18,2) = 0,    
@Std_Min int = null,                      
@Comments varchar(max) = null,        
@PracticeArea varchar(100) = null,        
@Shift varchar(20) = null        
)                                                                    
as                                                                    
BEGIN                                      
   INSERT INTO TBL_PRODUCTION (Client_ID,Received_date,Processed_date,[Count],Start_Time,End_Time,Process_time,[Status],Processed_By,            
   Process_Comments,CreatedBy,Active,EE_Name,Task_Type,BDM,Estimated_Payroll,Agency,Process_Min,Std_Min,Comments,PracticeArea,[Shift], Process_Min_Decimal)             
   VALUES(@Client_ID,@Received_date,@Processed_date,1,@Start_Time,@End_Time,@Process_time,@Status,@Processed_By,            
   @Process_Comments,@CreatedBy,@Active,@EE_Name,@Task_Type,@BDM,@Estimated_Payroll,@Agency,@Process_Min,@Std_Min,@Comments,@PracticeArea,@Shift, @Process_Min_Decimal)             
   SET @PROID = SCOPE_IDENTITY()                                                             
END