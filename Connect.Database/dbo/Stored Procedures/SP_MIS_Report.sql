CREATE PROCEDURE SP_MIS_Report                            
(                            
    @Action INT, --Action 1 is CogNet & 2 is Insource              
    @Month INT = NULL,                  
    @Year INT = NULL,                      
    @ClientID VARCHAR(MAX) = NULL,              
    @ProcessID VARCHAR(MAX) = NULL                          
)                            
AS                            
BEGIN                            
    SET NOCOUNT ON;                            
                            
    SELECT                             
        P.ProductionID As [Reference ID],                          
  C.clientname As Client,                      
  CAST(P.Received_date As DATE) As [Received Date],                               
  CAST(P.Processed_date As DATE) As [Processed Date],                     
                      
     C1.Process,                            
        C2.Sub_Process As Subprocess,                            
        AM.ActivityName As Activity,                       
  P.EE_Name As [Client Name],                      
  P.Client_Name_Email_Subject As Reference,                      
  P.Start_Time As [Start Time (First Start)],                            
        P.End_Time As [End Time (Last End)],                            
        P.Process_time As [Total Process Time],                      
  SUM(P.Count) As [Production Count],                       
  P.Process_Comments As [Process Comments],             
  P.[Status] As [Production Status],                            
  U.First_Name + ' ' + U.Last_Name As [Processor Name],                            
        U.Username As [Processor EmpID],      
      
  CAST(P.QC_Createddate As DATE) As [Audited Date],  
  P.QC_Start As [Audit Start Time (First Start)],                    
        P.QC_End As [Audit End Time (Last End)],                          
        P.QC_Time As [Audit Total Time],                         
  COUNT(P.QC_Createdby) As [Audit Count],                       
  P.Audit_Error As [Audit Error],                 
  P.Audit_Error_Count As [Audit Error Count],               
  P.Issue_Description As [Issue Description],                 
  P.Audit_Status As [Audit Status],            
        UQC.First_Name + ' ' + UQC.Last_Name As [Audit Processor Name],                            
        UQC.Username As [Audit Processor EmpID],                           
             
  RIGHT('00' + CAST(SUM(T.TotalSeconds) / 3600 AS VARCHAR), 2) + ':' +            
  RIGHT('00' + CAST((SUM(T.TotalSeconds) % 3600) / 60 AS VARCHAR), 2) + ':' +            
  RIGHT('00' + CAST(SUM(T.TotalSeconds) % 60 AS VARCHAR), 2)            
  AS [Total Time],            
            
        (SUM(P.Count) + COUNT(P.QC_Createdby)) As [Total Count]                            
                      
    FROM TBL_PRODUCTION P                            
    LEFT JOIN TBL_CLIENT_COMPILED C1 ON C1.CompiledID = P.Process                            
    LEFT JOIN TBL_CLIENT_COMPILED C2 ON C2.CompiledID = P.SubProcess                            
    LEFT JOIN TBL_Activity_Master AM ON AM.ActivityId = P.Activity_ID                            
    LEFT JOIN TBL_CLIENT_DETAILS_LIST C ON C.ClientId = P.Client_ID                            
    LEFT JOIN TBL_USERS_MASTERS U ON U.User_ID = P.Processed_By                             
    LEFT JOIN TBL_USERS_MASTERS UQC ON UQC.User_ID = P.QC_Createdby                            
                      
                
CROSS APPLY (            
    SELECT             
    (            
        -- Process_time            
        CASE             
            WHEN LEN(P.Process_time) - LEN(REPLACE(P.Process_time, ':', '')) = 1            
            THEN -- HH:MM            
                ISNULL(TRY_CAST(PARSENAME(REPLACE(P.Process_time, ':', '.'), 2) AS INT), 0) * 3600 +            
                ISNULL(TRY_CAST(PARSENAME(REPLACE(P.Process_time, ':', '.'), 1) AS INT), 0) * 60            
            ELSE -- HH:MM:SS            
                ISNULL(TRY_CAST(PARSENAME(REPLACE(P.Process_time, ':', '.'), 3) AS INT), 0) * 3600 +            
                ISNULL(TRY_CAST(PARSENAME(REPLACE(P.Process_time, ':', '.'), 2) AS INT), 0) * 60 +            
                ISNULL(TRY_CAST(PARSENAME(REPLACE(P.Process_time, ':', '.'), 1) AS INT), 0)            
        END            
    )            
    +            
    (            
        -- QC_Time            
        CASE             
            WHEN LEN(P.QC_Time) - LEN(REPLACE(P.QC_Time, ':', '')) = 1            
            THEN -- HH:MM            
                ISNULL(TRY_CAST(PARSENAME(REPLACE(P.QC_Time, ':', '.'), 2) AS INT), 0) * 3600 +            
                ISNULL(TRY_CAST(PARSENAME(REPLACE(P.QC_Time, ':', '.'), 1) AS INT), 0) * 60            
            ELSE -- HH:MM:SS            
                ISNULL(TRY_CAST(PARSENAME(REPLACE(P.QC_Time, ':', '.'), 3) AS INT), 0) * 3600 +            
                ISNULL(TRY_CAST(PARSENAME(REPLACE(P.QC_Time, ':', '.'), 2) AS INT), 0) * 60 +            
                ISNULL(TRY_CAST(PARSENAME(REPLACE(P.QC_Time, ':', '.'), 1) AS INT), 0)            
        END            
    ) AS TotalSeconds            
) T            
            
    WHERE                             
        P.Active = 1            
  AND P.Process_time Is Not Null         
  AND P.Process_time <> '00:00:00'        
        AND (            
   (@Action = 1 AND U.Username NOT LIKE 'CG%')            
   OR (@Action = 2 AND U.Username LIKE 'CG%')            
   OR (@Action = 3)          
  )            
        AND MONTH(P.Processed_date) = @Month                  
        AND YEAR(P.Processed_date) = @Year              
                  
        -- Client filter                  
        AND (                  
                @ClientID IS NULL OR @ClientID = '' OR @ClientID = '0'                  
                OR P.Client_ID IN (SELECT Value FROM dbo.SplitString_New(@ClientID, ','))                  
            )                
                 
  -- Process filter                  
        AND (                  
                @ProcessID IS NULL OR @ProcessID = '' OR @ProcessID = '0'                  
                OR P.Process IN (SELECT Value FROM dbo.SplitString_New(@ProcessID, ','))                  
            )               
                 
   GROUP BY                      
    P.ProductionID,              -- Reference_ID                      
    C.clientname,                      
    P.Received_date,          P.Processed_date,                      
                      
    C1.Process,                  -- Process_name                      
    C2.Sub_Process,              -- SubProcess_name                      
    AM.ActivityName,             -- Activity_name                      
    P.EE_Name,                      
    P.Client_Name_Email_Subject,                      
    P.Start_Time,                      
    P.End_Time,                      
    P.Process_time,                      
    P.Process_Comments,                      
    P.Status,                      
    U.First_Name,                      
    U.Last_Name,                      
    U.Username,                      
        
 P.QC_Createddate,    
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
                            
    ORDER BY P.Processed_date ASC                           
END             
            
            
--EXEC SP_MIS_Report       
--@Action = 1,      
--    @Month = 4,            
--    @Year = 2026,            
--    @ClientID = 44,            
--    @ProcessID = NULL