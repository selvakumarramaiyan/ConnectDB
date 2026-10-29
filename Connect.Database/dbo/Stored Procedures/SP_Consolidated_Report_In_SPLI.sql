CREATE PROCEDURE SP_Consolidated_Report_In_SPLI            
(            
    @FromDate DATETIME,            
    @ToDate DATETIME,            
    @ClientID INT = NULL         
)            
AS            
BEGIN            
    SET NOCOUNT ON;            
            
    SELECT             
        P.ProductionID As Reference_ID,          
  C.clientname As Client,      
  CONVERT(VARCHAR(10), P.Received_date, 101) AS [Received Date],            
  CONVERT(VARCHAR(10), P.Processed_date, 101) AS [Processed Date],     
      
  P.Task_Type,            
        BDM.BDM_Name,            
        Agency.AgencyName As Agency,      
  P.Estimated_Payroll,    
  P.EE_Name As Client_Name,      
  P.Start_Time,            
        P.End_Time,            
        P.Process_time As Total_Process_Time,      
  SUM(P.Count) As Production_Count,       
  P.Process_Comments,       
  P.[Status] As Production_Status,            
  U.First_Name + ' ' + U.Last_Name As Processor_Name,            
        U.Username As Processor_EmpID,      
        
  P.QC_Start As Audit_Start_Time,      
        P.QC_End As Audit_End_Time,           
        P.QC_Time As Audit_Total_Time,         
  COUNT(P.QC_Createdby) As Audit_Count,       
  P.Audit_Error,      
  P.Audit_Error_Count,      
  P.Issue_Description,        
  P.Audit_Status,      
        UQC.First_Name + ' ' + UQC.Last_Name As Audit_Processor_Name,            
        UQC.Username As Audit_Processor_EmpID,           
          
        (SUM(P.Count) + COUNT(P.QC_Createdby)) As Total_Count            
      
    FROM TBL_PRODUCTION P            
    LEFT JOIN tbl_PRS_BDM BDM ON BDM.BDM_ID = P.BDM            
    LEFT JOIN tbl_PRS_Agency Agency ON Agency.AgencyID = P.Agency            
    LEFT JOIN TBL_CLIENT_DETAILS_LIST C ON C.ClientId = P.Client_ID            
    LEFT JOIN TBL_USERS_MASTERS U ON U.User_ID = P.Processed_By             
    LEFT JOIN TBL_USERS_MASTERS UQC ON UQC.User_ID = P.QC_Createdby            
            
    WHERE             
        P.Active = 1            
        AND P.Processed_date >= @FromDate            
        AND P.Processed_date < DATEADD(DAY,1,@ToDate)            
            
        -- Client filter            
        AND (            
                @ClientID IS NULL OR @ClientID = '' OR @ClientID = '0'            
                OR P.Client_ID IN (SELECT Value FROM dbo.SplitString_New(@ClientID, ','))            
            )            
            
   GROUP BY      
    P.ProductionID,              -- Reference_ID      
    C.clientname,      
    P.Received_date,      
    P.Processed_date,      
      
    P.Task_Type,      
 BDM.BDM_Name,    
 Agency.AgencyName,    
 P.Estimated_Payroll,    
    P.EE_Name,      
    P.Start_Time,      
    P.End_Time,      
    P.Process_time,      
    P.Process_Comments,      
    P.Status,      
    U.First_Name,      
    U.Last_Name,      
    U.Username,      
      
 P.QC_Start,      
    P.QC_End,      
    P.QC_Time,      
    P.Audit_Error,      
    P.Audit_Error_Count,      
    P.Issue_Description,      
    P.Audit_Status,      
    UQC.First_Name,      
    UQC.Last_Name,      
    UQC.Username         
            
    ORDER BY             
        P.Processed_date ASC           
END