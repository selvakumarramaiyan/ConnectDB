  
CREATE PROCEDURE Common_Dashaboard_SP  
 @Year varchar(10),  
 @ClientId int  
AS  
BEGIN  
 SET NOCOUNT ON;  
 SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;  
  
 EXec Get_DataTable_Activity @Year,@ClientId  
 EXec Get_DataTable_Utilization @Year,@ClientId  
 EXec Get_DataTable_CostSavings @Year,@ClientId  
  
    EXec Get_DataTable_AvgTimetoProcess @Year,@ClientId  
 EXec Get_DataTable_Total_Process_Time @Year,@ClientId  
 EXec Get_DataTable_Emp_Req_by_Process @Year,@ClientId  
END