

  
CREATE PROCEDURE [dbo].[sp_Billing_Details]           
(                                                                              
@Action int,           
@FileId int,          
@ClientID int,         
@FileName varchar(200)=null,          
@FileSize float,          
@FileType varchar(200)=null,                 
@FilePath varchar(300)=null,     
@BillMonth int,      
@BillYear int,  
@InvoiceNo varchar(500)=null,   
@Amount real = 0,   
@Status int  = 0,   
@CreatedDate varchar(100)=null,                
@CreatedBy varchar(50)=null,                                 
@Active int        
         
          
            
)                                          
as                                          
BEGIN            
  IF (@ACTION = 1)            
   BEGIN                                      
   INSERT INTO TBL_BILLING_DETAILS VALUES(@ClientID,@FileName,@FileSize,@FileType,@FilePath,@BillMonth,@BillYear,@InvoiceNo,@Amount,@Status, CONVERT(varchar, @CreatedDate,5),@CreatedBy,@Active)                               
   END                                          
  IF(@ACTION = 2)                                          
   BEGIN                                          
   UPDATE TBL_BILLING_DETAILS set FileName=@FileName,FileSize=@FileSize,FileType=@FileType,BillMonth=@BillMonth,FilePath=@FilePath,BillYear=@BillYear,InvoiceNo=@InvoiceNo,Amount=@Amount where FileId =@FileId            
      
        
                      
   END                                  
  IF(@ACTION = 3)                                          
   BEGIN                                          
   UPDATE TBL_BILLING_DETAILS  set Active=0 where FileId =@FileId                                
   END                 
  if(@ACTION = 4)                                          
   BEGIN                                          

   select ClientID,ClientName,BillMonth,BillYear,InvoiceNo,sum(Amount) as Amount,Status,FileDate,CreatedBy from TBL_BILLING_MASTER WHERE ACTIVE=1 and ClientID=@ClientID group by InvoiceNo,ClientID,ClientName,BillMonth,BillYear,FileDate,Status,CreatedBy  order by BillYear desc,Billmonth desc
   END            
   if(@ACTION = 5)                                          
   BEGIN                                          
   DELETE FROM TBL_BILLING_DETAILS  WHERE FileId =@FileId                           
   END           
   if(@ACTION = 6)                                          
   BEGIN                                          
  select ClientID,ClientName,BillMonth,BillYear,InvoiceNo,sum(Amount) as Amount,Status,FileDate,CreatedBy from TBL_BILLING_MASTER where Active=1 group by InvoiceNo,ClientID,ClientName,BillMonth,BillYear,FileDate,Status,CreatedBy  order by BillYear desc,Billmonth desc                      
   END     
                                       
END