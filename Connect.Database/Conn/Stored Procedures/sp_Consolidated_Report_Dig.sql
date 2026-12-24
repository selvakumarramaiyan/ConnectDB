/*
    ===============================================================================
    Procedure Name : [Conn].[sp_Consolidated_Report_Dig]

    Description    : Retrieves consolidated production and audit report details.
                     Supports date range, client, process, subprocess, processor,
                     and QC filters.
                     Enforces role-based data access for Admin, Team Lead,
                     Manager, and other users.
                     Calculates production count, audit count, total processing
                     time, and total count.

    Tables Used    : [Conn].[TBL_PRODUCTION]
                     [Conn].[TBL_USERS_MASTERS]
                     [Conn].[TBL_CLIENT_COMPILED]
                     [Conn].[TBL_Activity_Master]
                     [Conn].[TBL_CLIENT_DETAILS_LIST]

    Functions Used : [Conn].[SplitString_New]

    Sample
    Execution     : EXEC [Conn].[sp_Consolidated_Report_Dig]
                    @FromDate = '2026-12-01',
                    @ToDate = '2026-12-22',
                    @ClientID = NULL,
                    @ProcessID = NULL,
                    @SubProcessID = NULL,
                    @ProcessorID = NULL,
                    @QCBy = NULL,
                    @LoggedInUserID = 1,
                    @LoggedInUserRole = 500;

    Created By     : SuperAdmin
    Created Date   : 

    Modified By    : Karthikeyan
    Modified Date  : 2026-12-22
    Changes Made   : Migrated stored procedure and dependent tables
                     and function references from dbo schema to Conn schema.
    ===============================================================================
*/

Create   PROCEDURE [Conn].[sp_Consolidated_Report_Dig]    
(    
    @FromDate DATETIME,    
    @ToDate DATETIME,    
    @ClientID VARCHAR(MAX) = NULL,    
    @ProcessID VARCHAR(MAX) = NULL,    
    @SubProcessID VARCHAR(MAX) = NULL,    
    @ProcessorID VARCHAR(MAX) = NULL,    
    @QCBy VARCHAR(MAX) = NULL,    
    @LoggedInUserID INT,    
    @LoggedInUserRole INT    
)    
AS    
BEGIN    
    SET NOCOUNT ON;    
    
    ------------------------------------------------------------    
    -- Allowed users based on logged-in user's role    
    -- Admin (500), TL (504), Manager (505) are unrestricted    
    -- Other roles can access only their own records    
    ------------------------------------------------------------    
    DECLARE @AllowedUsers TABLE    
    (    
        UserID INT PRIMARY KEY    
    );    
    
    IF @LoggedInUserRole NOT IN (500, 504, 505)    
    BEGIN    
        INSERT INTO @AllowedUsers(UserID)    
        SELECT User_ID    
        FROM conn.TBL_USERS_MASTERS    
        WHERE Active = 1    
          AND User_ID = @LoggedInUserID;    
    END;    
    
    SELECT    
        P.ProductionID AS [Reference ID],    
        C.clientname AS Client,    
  CONVERT(VARCHAR(10), P.Received_date, 101) AS [Received Date],    
  CONVERT(VARCHAR(10), P.Processed_date, 101) AS [Processed Date],   
        C1.Process,    
        C2.Sub_Process AS Subprocess,    
        AM.ActivityName AS Activity,    
        P.EE_Name AS [Client Name],    
        P.Client_Name_Email_Subject AS Reference,    
        P.Start_Time AS [Start Time (First Start)],    
        P.End_Time AS [End Time (Last End)],    
        P.Process_time AS [Total Process Time],    
        SUM(P.Count) AS [Production Count],    
        LTRIM(RTRIM(  
        REPLACE(  
            REPLACE(P.Process_Comments, CHAR(13), ' '),  
            CHAR(10), ' '  
            )  
        )) AS [Process Comments], 
		P.[Status] AS [Production Status],    
        U.First_Name + ' ' + U.Last_Name AS [Processor Name],    
        U.Username AS [Processor EmpID],    
    
        CAST(P.QC_Createddate AS DATE) AS [Audited Date],    
        P.QC_Start AS [Audit Start Time (First Start)],    
        P.QC_End AS [Audit End Time (Last End)],    
        P.QC_Time AS [Audit Total Time],    
        COUNT(P.QC_Createdby) AS [Audit Count],    
        P.Audit_Error AS [Audit Error],    
        P.Audit_Error_Count AS [Audit Error Count],    
        P.Issue_Description AS [Issue Description],    
        P.Audit_Status AS [Audit Status],    
        UQC.First_Name + ' ' + UQC.Last_Name AS [Audit Processor Name],    
        UQC.Username AS [Audit Processor EmpID],    
    
        RIGHT('00' + CAST(SUM(T.TotalSeconds) / 3600 AS VARCHAR), 2) + ':' +    
        RIGHT('00' + CAST((SUM(T.TotalSeconds) % 3600) / 60 AS VARCHAR), 2) + ':' +    
        RIGHT('00' + CAST(SUM(T.TotalSeconds) % 60 AS VARCHAR), 2) AS [Total Time],    
    
        (SUM(P.Count) + COUNT(P.QC_Createdby)) AS [Total Count]    
    
    FROM conn.TBL_PRODUCTION P    
    
    LEFT JOIN conn.TBL_CLIENT_COMPILED C1    
        ON C1.CompiledID = P.Process    
    
    LEFT JOIN conn.TBL_CLIENT_COMPILED C2    
        ON C2.CompiledID = P.SubProcess    
    
    LEFT JOIN Conn.TBL_Activity_Master AM    
        ON AM.ActivityId = P.Activity_ID    
    
    LEFT JOIN Conn.TBL_CLIENT_DETAILS_LIST C    
        ON C.ClientId = P.Client_ID    
    
    LEFT JOIN conn.TBL_USERS_MASTERS U    
        ON U.User_ID = P.Processed_By    
    
    LEFT JOIN conn.TBL_USERS_MASTERS UQC    
        ON UQC.User_ID = P.QC_Createdby    
    
    CROSS APPLY    
    (    
        SELECT    
        (    
            CASE    
                WHEN LEN(P.Process_time) - LEN(REPLACE(P.Process_time, ':', '')) = 1    
                THEN    
                    ISNULL(TRY_CAST(PARSENAME(REPLACE(P.Process_time, ':', '.'), 2) AS INT), 0) * 3600 +    
                    ISNULL(TRY_CAST(PARSENAME(REPLACE(P.Process_time, ':', '.'), 1) AS INT), 0) * 60    
                ELSE    
                    ISNULL(TRY_CAST(PARSENAME(REPLACE(P.Process_time, ':', '.'), 3) AS INT), 0) * 3600 +    
                    ISNULL(TRY_CAST(PARSENAME(REPLACE(P.Process_time, ':', '.'), 2) AS INT), 0) * 60 +    
                    ISNULL(TRY_CAST(PARSENAME(REPLACE(P.Process_time, ':', '.'), 1) AS INT), 0)    
            END    
        )    
        +    
        (    
            CASE    
                WHEN LEN(P.QC_Time) - LEN(REPLACE(P.QC_Time, ':', '')) = 1    
                THEN    
                    ISNULL(TRY_CAST(PARSENAME(REPLACE(P.QC_Time, ':', '.'), 2) AS INT), 0) * 3600 +    
                    ISNULL(TRY_CAST(PARSENAME(REPLACE(P.QC_Time, ':', '.'), 1) AS INT), 0) * 60    
                ELSE    
                    ISNULL(TRY_CAST(PARSENAME(REPLACE(P.QC_Time, ':', '.'), 3) AS INT), 0) * 3600 +    
                    ISNULL(TRY_CAST(PARSENAME(REPLACE(P.QC_Time, ':', '.'), 2) AS INT), 0) * 60 +    
                    ISNULL(TRY_CAST(PARSENAME(REPLACE(P.QC_Time, ':', '.'), 1) AS INT), 0)    
            END    
        ) AS TotalSeconds    
    ) T    
    
    WHERE    
        P.Active = 1    
        AND P.Process_time IS NOT NULL    
        AND P.Process_time <> '00:00:00'    
        AND P.Processed_date >= @FromDate    
        AND P.Processed_date < DATEADD(DAY, 1, @ToDate)    
    
        ------------------------------------------------------------    
        -- Client filter    
        ------------------------------------------------------------    
        AND    
        (    
            @ClientID IS NULL    
            OR @ClientID = ''    
            OR @ClientID = '0'    
            OR P.Client_ID IN    
            (    
                SELECT Value    
                FROM Conn.SplitString_New(@ClientID, ',')    
            )    
        )    
    
        ------------------------------------------------------------    
        -- Process filter    
        ------------------------------------------------------------    
        AND    
        (    
            @ProcessID IS NULL    
            OR @ProcessID = ''    
            OR @ProcessID = '0'    
            OR P.Process IN    
            (    
                SELECT Value    
                FROM Conn.SplitString_New(@ProcessID, ',')    
            )    
        )    
    
        ------------------------------------------------------------    
        -- Subprocess filter    
        ------------------------------------------------------------    
        AND    
        (    
            @SubProcessID IS NULL    
            OR @SubProcessID = ''    
            OR @SubProcessID = '0'    
            OR P.SubProcess IN    
            (    
                SELECT Value    
                FROM Conn.SplitString_New(@SubProcessID, ',')    
            )    
        )    
    
        ------------------------------------------------------------    
        -- Processor / QC By filter    
        ------------------------------------------------------------    
        AND    
        (    
            --------------------------------------------------------    
            -- Case 1: Both Processor and QC By are not selected    
            --------------------------------------------------------    
            (    
                (@ProcessorID IS NULL OR @ProcessorID = '' OR @ProcessorID = '0')    
                AND    
                (@QCBy IS NULL OR @QCBy = '' OR @QCBy = '0')    
                AND    
                (    
                    ------------------------------------------------    
                    -- Admin / TL / Manager = unrestricted    
                    ------------------------------------------------    
                    @LoggedInUserRole IN (500, 504, 505)    
    
                    OR    
    
                    ------------------------------------------------    
                    -- Other roles = own Processor or QC records    
                    ------------------------------------------------    
                    EXISTS    
                    (    
                        SELECT 1    
                        FROM @AllowedUsers AU    
                        WHERE AU.UserID = P.Processed_By    
                           OR AU.UserID = P.QC_Createdby    
       )    
                )    
            )    
    
            OR    
    
            --------------------------------------------------------    
            -- Case 2: Only Processor selected    
            --------------------------------------------------------    
            (    
                (@ProcessorID IS NOT NULL AND @ProcessorID <> '' AND @ProcessorID <> '0')    
                AND    
                (@QCBy IS NULL OR @QCBy = '' OR @QCBy = '0')    
    
                AND P.Processed_By IN    
                (    
                    SELECT LTRIM(RTRIM(Value))    
                    FROM Conn.SplitString_New(@ProcessorID, ',')    
                )    
    
                AND    
                (    
                    @LoggedInUserRole IN (500, 504, 505)    
    
                    OR    
    
                    EXISTS    
                    (    
                        SELECT 1    
                        FROM @AllowedUsers AU    
                        WHERE AU.UserID = P.Processed_By    
                    )    
                )    
            )    
    
            OR    
    
            --------------------------------------------------------    
            -- Case 3: Only QC By selected    
            --------------------------------------------------------    
            (    
                (@QCBy IS NOT NULL AND @QCBy <> '' AND @QCBy <> '0')    
                AND    
                (@ProcessorID IS NULL OR @ProcessorID = '' OR @ProcessorID = '0')    
    
                AND P.QC_Createdby IN    
                (    
                    SELECT LTRIM(RTRIM(Value))    
                    FROM Conn.SplitString_New(@QCBy, ',')    
                )    
    
                AND    
                (    
                    @LoggedInUserRole IN (500, 504, 505)    
    
                    OR    
    
                    EXISTS    
                    (    
                        SELECT 1    
                        FROM @AllowedUsers AU    
                        WHERE AU.UserID = P.QC_Createdby    
                    )    
                )    
            )    
    
            OR    
    
            --------------------------------------------------------    
            -- Case 4: Both Processor and QC By selected    
            --------------------------------------------------------    
            (    
                (@ProcessorID IS NOT NULL AND @ProcessorID <> '' AND @ProcessorID <> '0')    
                AND    
                (@QCBy IS NOT NULL AND @QCBy <> '' AND @QCBy <> '0')    
    
                AND    
                (    
                    (    
                        P.Processed_By IN    
                        (    
                            SELECT LTRIM(RTRIM(Value))    
                            FROM Conn.SplitString_New(@ProcessorID, ',')    
                        )    
    
                        AND    
                        (    
                            @LoggedInUserRole IN (500, 504, 505)    
    
                            OR    
    
                            EXISTS    
                            (    
                                SELECT 1    
                                FROM @AllowedUsers AU    
                                WHERE AU.UserID = P.Processed_By    
                            )    
                        )    
                    )    
    
                    OR    
    
                    (    
                        P.QC_Createdby IN    
                        (    
                            SELECT LTRIM(RTRIM(Value))    
                            FROM Conn.SplitString_New(@QCBy, ',')    
                        )    
    
                        AND    
                        (    
                            @LoggedInUserRole IN (500, 504, 505)    
    
                            OR    
    
                            EXISTS    
                            (    
                                SELECT 1    
                                FROM @AllowedUsers AU    
  WHERE AU.UserID = P.QC_Createdby    
                            )    
                        )    
                    )    
                )    
            )    
        )    
    
    GROUP BY    
        P.ProductionID,    
        C.clientname,    
        P.Received_date,    
        P.Processed_date,    
        C1.Process,    
        C2.Sub_Process,    
        AM.ActivityName,    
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
    
    ORDER BY P.Processed_date ASC;    
END;