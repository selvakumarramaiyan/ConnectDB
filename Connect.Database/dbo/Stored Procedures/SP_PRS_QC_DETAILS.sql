




    
CREATE procedure [dbo].[SP_PRS_QC_DETAILS]                                      
(                                                                          
@ACTION int, 
@Start_Time varchar(Max) = null,  
@End_Time varchar(Max) = null, 
@Process_time varchar(Max) = null, 
@Status varchar(Max) = null, 
@QC_Comments varchar(Max) = null, 
@Internal_Error varchar(Max) = null, 
@External_Error varchar(Max) = null,   
@CreatedBy nvarchar(200) = null,              
@PROID int = 0 output    ,
@QC_Date datetime         
)                                      
as                                      
BEGIN        
                                      
  IF(@ACTION = 2)                                      
   BEGIN                                      
   UPDATE tbl_PRS_Details set 
   QC_Start=@Start_Time,QC_End=@End_Time,QC_Time=@Process_time,Status=@Status,QC_Comments=@QC_Comments,
   Internal_Error=@Internal_Error,External_Error=@External_Error,
   QC_Createdby=@CreatedBy,QC_Createddate=GETDATE(),QC_Date= @QC_Date
    where ProductionID=@PROID   
     
   END                              
     
          
                                  
END