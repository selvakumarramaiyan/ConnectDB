    
        
        
        
            
CREATE procedure [dbo].[SP_TBL_PRS_DETAILS]                                              
(                                                                                  
@ACTION int,              
@User_ID int = 0,    
@Client_ID int = 0,         
@Received_date datetime,          
@Processed_date datetime,                                   
@Client_Name varchar(Max) = null,         
@Task_Type varchar(Max) = null,         
@Assigned_By  varchar(Max) = null,     
@BDM int=0,         
@Agency int = 0,         
@SubAgency varchar(Max) = null,         
@Estimated_Payroll decimal = 0,         
@Start_Time varchar(Max) = null,         
@End_Time varchar(Max) = null,         
@Process_time varchar(Max) = null,            
@Status nvarchar(200) = null,     
@Process_Comments   varchar(Max) = null,                           
@PROID int = 0 output   ,
@SubType varchar(150),
@Process_Min int = 0,
@Std_Min varchar(Max) = null 
)                                              
as                                              
BEGIN                
  IF (@ACTION = 1)                
   BEGIN                                          
   INSERT INTO   
   tbl_PRS_Details VALUES(   
     @Client_ID,@Received_date,@Processed_date,@Client_Name,@Task_Type,        
     @Assigned_By,@BDM,@Agency,@SubAgency,@Estimated_Payroll,  
     @Start_Time,@End_Time,@Process_time,@Status,@User_ID,@Process_Comments,        
     NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,@User_ID,GETDATE(),@SubType,null,@Process_Min,@Std_Min)        
   SET @PROID = SCOPE_IDENTITY()                                       
   END                                              
  IF(@ACTION = 2)                                              
   BEGIN                                              
   UPDATE tbl_PRS_Details set         
       Received_date=@Received_date,  
       Processed_date=@Processed_date,  
       Client_Name=@Client_Name,  
       Task_Type=@Task_Type,  
       Assigned_By=@Assigned_By,    
       BDM=@BDM,  
       Agency=@Agency,  
       SubAgency=@SubAgency,  
       Estimated_Payroll=@Estimated_Payroll,  
       Start_Time=@Start_Time,End_Time=@End_Time,Process_time=@Process_time,  
       Status=@Status,        
       Process_Comments=@Process_Comments   ,
	   SubType=@SubType,
	   Process_Min=@Process_Min     
   where ProductionID=@PROID           
             
   END          
          
              
END