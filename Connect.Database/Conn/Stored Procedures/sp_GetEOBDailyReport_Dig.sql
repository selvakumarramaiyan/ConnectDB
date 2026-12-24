
/***************************************************************************************
    Stored Procedure : [Conn].[sp_GetEOBDailyReport_Dig]

    Module           : EOB Daily Report
    Purpose          :
        Generates the EOB Daily Report for the selected process date, clients,
        and processor, including SPLI (Client ID 6).

    Role Authorization:
        500   - Admin     : All active clients and processors.
        504   - Team Lead : All active clients. Self and direct reports.
        505   - Manager   : Assigned clients + 86. Self and up to four levels.
        Other             : Assigned clients + 86. Self only.

    SPLI (Client ID 6):
        If Task_Type is blank, Process and SubProcess IDs are used.
        SubProcess : Task_Type
        Process    : TBL_CLIENT_COMPILED subprocess ParentID = process PSID
        Extra      : BDM_Name, Agency, Estimated_Payroll (detail result sets)

    Result Sets:
        1. Production Details        5. Client-wise Total Time
        2. Production Summary        6. Process-wise Count
        3. QC / Audit Details        7. Overall Summary
        4. QC / Audit Summary

    Dependencies:
        Conn.TBL_USERS_MASTERS, Conn.TBL_USER_CLIENT_ASSIGN,
        Conn.TBL_CLIENT_DETAILS_LIST, Conn.TBL_PRODUCTION,
        Conn.TBL_CLIENT_COMPILED, Conn.TBL_Activity_Master,
        Conn.tbl_PRS_BDM, Conn.tbl_PRS_Agency

    Sample execution :
        EXEC [Conn].[sp_GetEOBDailyReport_Dig]
            @UserID      = 1,
            @ClientIDs   = '6,86',
            @ProcessorID = 1199,
            @ProcessDate = '2026-09-01';

    Author           : Karthikeyan
    Created Date     : 24-Dec-2026
    Version          : 1.1 - Added SPLI (Client ID 6) details.
****************************************************************************************/

CREATE   PROCEDURE [Conn].[sp_GetEOBDailyReport_Dig]
(
    @UserID       INT,
    @ClientIDs    NVARCHAR(MAX),
    @ProcessorID  INT,
    @ProcessDate  DATE
)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

        /*------------------------------------------------------------------
          1. INPUT VALIDATION
        ------------------------------------------------------------------*/

        IF ISNULL(@UserID, 0) <= 0
            THROW 50001, 'Invalid User ID.', 1;

        IF @ProcessDate IS NULL
            THROW 50002, 'Process Date is required.', 1;

        IF ISNULL(LTRIM(RTRIM(@ClientIDs)), '') = ''
            THROW 50003, 'Please select at least one client.', 1;

        IF ISNULL(@ProcessorID, 0) <= 0
            THROW 50004, 'Please select a processor.', 1;


        /*------------------------------------------------------------------
          2. GET LOGGED-IN USER ROLE
        ------------------------------------------------------------------*/

        DECLARE @RoleID INT;

        SELECT @RoleID = U.Role_Id
        FROM Conn.TBL_USERS_MASTERS U
        WHERE U.User_ID = @UserID
          AND U.Active = 1;

        IF @RoleID IS NULL
            THROW 50005, 'User is inactive or does not exist.', 1;


        /*------------------------------------------------------------------
          3. AUTHORIZED PROCESSORS
        ------------------------------------------------------------------*/

        CREATE TABLE #AllowedProcessors (UserID INT PRIMARY KEY);

        IF @RoleID = 500
        BEGIN
            INSERT INTO #AllowedProcessors (UserID)
            SELECT U.User_ID
            FROM Conn.TBL_USERS_MASTERS U
            WHERE U.Active = 1;
        END
        ELSE IF @RoleID IN (504, 505)
        BEGIN
            ;WITH ReportingHierarchy AS
            (
                SELECT U.User_ID, 0 AS HierarchyLevel
                FROM Conn.TBL_USERS_MASTERS U
                WHERE U.User_ID = @UserID
                  AND U.Active = 1

                UNION ALL

                SELECT E.User_ID, RH.HierarchyLevel + 1
                FROM Conn.TBL_USERS_MASTERS E
                INNER JOIN ReportingHierarchy RH
                    ON E.Reporting_manager = RH.User_ID
                WHERE E.Active = 1
                  AND
                  (
                      (@RoleID = 504 AND RH.HierarchyLevel < 1)
                      OR (@RoleID = 505 AND RH.HierarchyLevel < 4)
                  )
            )
            INSERT INTO #AllowedProcessors (UserID)
            SELECT DISTINCT RH.User_ID
            FROM ReportingHierarchy RH
            INNER JOIN Conn.TBL_USERS_MASTERS U
                ON U.User_ID = RH.User_ID
            WHERE U.Active = 1
            OPTION (MAXRECURSION 100);
        END
        ELSE
        BEGIN
            INSERT INTO #AllowedProcessors (UserID)
            VALUES (@UserID);
        END;


        /*------------------------------------------------------------------
          4. VALIDATE SELECTED PROCESSOR
        ------------------------------------------------------------------*/

        IF NOT EXISTS (SELECT 1 FROM #AllowedProcessors WHERE UserID = @ProcessorID)
            THROW 50006, 'You are not authorized to view this processor report.', 1;


        /*------------------------------------------------------------------
          5. AUTHORIZED CLIENTS
        ------------------------------------------------------------------*/

        CREATE TABLE #AllowedClients (ClientID INT PRIMARY KEY);

        IF @RoleID IN (500, 504)
        BEGIN
            INSERT INTO #AllowedClients (ClientID)
            SELECT DISTINCT C.ClientId
            FROM Conn.TBL_CLIENT_DETAILS_LIST C
            WHERE C.Active = 1;
        END
        ELSE
        BEGIN
            INSERT INTO #AllowedClients (ClientID)
            SELECT DISTINCT TRY_CONVERT(INT, LTRIM(RTRIM(S.value)))
            FROM Conn.TBL_USER_CLIENT_ASSIGN A
            CROSS APPLY STRING_SPLIT(A.ClientID, ',') S
            INNER JOIN Conn.TBL_CLIENT_DETAILS_LIST C
                ON C.ClientId = TRY_CONVERT(INT, LTRIM(RTRIM(S.value)))
               AND C.Active = 1
            WHERE A.UserID = @UserID
              AND A.Active = 1
              AND TRY_CONVERT(INT, LTRIM(RTRIM(S.value))) IS NOT NULL;

            -- Client 86 is included as per legacy report authorization.
            IF EXISTS
            (
                SELECT 1 FROM Conn.TBL_CLIENT_DETAILS_LIST
                WHERE ClientId = 86 AND Active = 1
            )
            AND NOT EXISTS (SELECT 1 FROM #AllowedClients WHERE ClientID = 86)
            BEGIN
                INSERT INTO #AllowedClients (ClientID) VALUES (86);
            END;
        END;


        /*------------------------------------------------------------------
          6. PARSE SELECTED CLIENTS
        ------------------------------------------------------------------*/

        CREATE TABLE #SelectedClients (ClientID INT PRIMARY KEY);

        IF EXISTS
        (
            SELECT 1
            FROM STRING_SPLIT(@ClientIDs, ',') S
            WHERE TRY_CONVERT(INT, LTRIM(RTRIM(S.value))) IS NULL
               OR TRY_CONVERT(INT, LTRIM(RTRIM(S.value))) <= 0
        )
            THROW 50007, 'Invalid Client ID supplied.', 1;

        INSERT INTO #SelectedClients (ClientID)
        SELECT DISTINCT TRY_CONVERT(INT, LTRIM(RTRIM(S.value)))
        FROM STRING_SPLIT(@ClientIDs, ',') S;

        IF NOT EXISTS (SELECT 1 FROM #SelectedClients)
            THROW 50008, 'No valid clients selected.', 1;


        /*------------------------------------------------------------------
          7. VALIDATE SELECTED CLIENTS AGAINST USER AUTHORIZATION
        ------------------------------------------------------------------*/

        IF EXISTS
        (
            SELECT 1
            FROM #SelectedClients SC
            LEFT JOIN #AllowedClients AC
                ON AC.ClientID = SC.ClientID
            WHERE AC.ClientID IS NULL
        )
            THROW 50009, 'You are not authorized to access one or more selected clients.', 1;


        /*------------------------------------------------------------------
          SPLI MAPPING: subprocess ParentID = process PSID
        ------------------------------------------------------------------*/

        SELECT
            LTRIM(RTRIM(S.Sub_Process)) AS Sub_Process,
            S.CompiledID AS SubProcessCompiledID,
            R.CompiledID AS ProcessCompiledID,
            R.Process    AS ProcessName
        INTO #SPLIProcessMap
        FROM Conn.TBL_CLIENT_COMPILED S
        INNER JOIN Conn.TBL_CLIENT_COMPILED R
            ON R.PSID = S.ParentID
        WHERE S.Sub_Process IS NOT NULL
          AND R.Process IS NOT NULL;


        /*------------------------------------------------------------------
          8. PRODUCTION DETAILS TEMP TABLE
        ------------------------------------------------------------------*/

        SELECT
            ROW_NUMBER() OVER (ORDER BY P.Client_ID, P.ProductionID) AS SNo,
            P.ProductionID,
            P.Processed_date,
            P.Client_ID,
            CL.ClientName,

            CASE WHEN P.Client_ID = 6 AND NULLIF(LTRIM(RTRIM(P.Task_Type)), '') IS NOT NULL THEN SM.ProcessCompiledID
                 ELSE TRY_CONVERT(INT, P.Process) END AS ProcessID,
            CASE WHEN P.Client_ID = 6 AND NULLIF(LTRIM(RTRIM(P.Task_Type)), '') IS NOT NULL THEN SM.ProcessName
                 ELSE C1.Process END AS ProcessName,
            CASE WHEN P.Client_ID = 6 AND NULLIF(LTRIM(RTRIM(P.Task_Type)), '') IS NOT NULL THEN SM.SubProcessCompiledID
                 ELSE TRY_CONVERT(INT, P.SubProcess) END AS SubProcessID,
            CASE WHEN P.Client_ID = 6 AND NULLIF(LTRIM(RTRIM(P.Task_Type)), '') IS NOT NULL THEN P.Task_Type
                 ELSE C2.Sub_Process END AS SubProcessName,

            P.Activity_ID,
            A.ActivityName,

            CASE WHEN P.Client_ID = 6 THEN BDM.BDM_Name END AS BDM_Name,
            CASE WHEN P.Client_ID = 6 THEN AG.AgencyName END AS Agency,
            CASE WHEN P.Client_ID = 6 THEN P.Estimated_Payroll END AS Estimated_Payroll,

            P.EE_Name,
            P.Client_Name_Email_Subject,
            P.[Count],
            P.Internal_Error,
            P.Start_Time,
            P.End_Time,
            P.Process_time,

            ISNULL
            (
                DATEDIFF
                (
                    SECOND,
                    CONVERT(TIME(0), '00:00:00'),
                    TRY_CONVERT(TIME(0), NULLIF(CONVERT(VARCHAR(30), P.Process_time), ''))
                ),
                0
            ) AS ProcessDurationSeconds,

            P.Process_Comments,
            P.Issue_Description,
            P.Processed_By

        INTO #Production

        FROM Conn.TBL_PRODUCTION P
        INNER JOIN #SelectedClients SC
            ON SC.ClientID = P.Client_ID
        INNER JOIN Conn.TBL_CLIENT_DETAILS_LIST CL
            ON CL.ClientId = P.Client_ID
        LEFT JOIN Conn.TBL_CLIENT_COMPILED C1
            ON C1.CompiledID = TRY_CONVERT(INT, P.Process)
        LEFT JOIN Conn.TBL_CLIENT_COMPILED C2
            ON C2.CompiledID = TRY_CONVERT(INT, P.SubProcess)
        LEFT JOIN Conn.TBL_Activity_Master A
            ON A.ActivityId = TRY_CONVERT(INT, P.Activity_ID)
           AND A.CID = P.Client_ID
        LEFT JOIN Conn.tbl_PRS_BDM BDM
            ON BDM.BDM_ID = TRY_CONVERT(INT, P.BDM)
        LEFT JOIN Conn.tbl_PRS_Agency AG
            ON AG.AgencyID = TRY_CONVERT(INT, P.Agency)
        OUTER APPLY
        (
            SELECT TOP (1) M.ProcessCompiledID, M.SubProcessCompiledID, M.ProcessName
            FROM #SPLIProcessMap M
            WHERE P.Client_ID = 6
              AND M.Sub_Process = LTRIM(RTRIM(P.Task_Type))
            ORDER BY M.ProcessCompiledID, M.SubProcessCompiledID
        ) SM

        WHERE P.Active = 1
          AND P.Processed_By = @ProcessorID
          AND P.Processed_date >= @ProcessDate
          AND P.Processed_date < DATEADD(DAY, 1, @ProcessDate);


        /*------------------------------------------------------------------
          9. QC / AUDIT DETAILS TEMP TABLE
        ------------------------------------------------------------------*/

        SELECT
            ROW_NUMBER() OVER (ORDER BY P.Client_ID, P.ProductionID) AS SNo,
            P.ProductionID,
            P.QC_Createddate,
            P.Client_ID,
            CL.ClientName,

            CASE WHEN P.Client_ID = 6 AND NULLIF(LTRIM(RTRIM(P.Task_Type)), '') IS NOT NULL THEN SM.ProcessCompiledID
                 ELSE TRY_CONVERT(INT, P.Process) END AS ProcessID,
            CASE WHEN P.Client_ID = 6 AND NULLIF(LTRIM(RTRIM(P.Task_Type)), '') IS NOT NULL THEN SM.ProcessName
                 ELSE C1.Process END AS ProcessName,
            CASE WHEN P.Client_ID = 6 AND NULLIF(LTRIM(RTRIM(P.Task_Type)), '') IS NOT NULL THEN SM.SubProcessCompiledID
                 ELSE TRY_CONVERT(INT, P.SubProcess) END AS SubProcessID,
            CASE WHEN P.Client_ID = 6 AND NULLIF(LTRIM(RTRIM(P.Task_Type)), '') IS NOT NULL THEN P.Task_Type
                 ELSE C2.Sub_Process END AS SubProcessName,

            P.Activity_ID,
            A.ActivityName,

            CASE WHEN P.Client_ID = 6 THEN BDM.BDM_Name END AS BDM_Name,
            CASE WHEN P.Client_ID = 6 THEN AG.AgencyName END AS Agency,
            CASE WHEN P.Client_ID = 6 THEN P.Estimated_Payroll END AS Estimated_Payroll,

            P.EE_Name,
            P.Client_Name_Email_Subject,
            P.[Count],
            P.Internal_Error,
            P.QC_Createdby,
            P.QC_Start,
            P.QC_End,
            P.QC_Time,
            P.QC_date,

            ISNULL
            (
                DATEDIFF
                (
                    SECOND,
                    CONVERT(TIME(0), '00:00:00'),
                    TRY_CONVERT(TIME(0), NULLIF(CONVERT(VARCHAR(30), P.QC_Time), ''))
                ),
                0
            ) AS QCDurationSeconds,

            CASE
                WHEN LOWER(ISNULL(CASE WHEN P.Client_ID = 6 AND NULLIF(LTRIM(RTRIM(P.Task_Type)), '') IS NOT NULL THEN P.Task_Type
                                       ELSE C2.Sub_Process END, '')) LIKE '%break%'
                    THEN 1
                ELSE 0
            END AS IsBreak

        INTO #QC

        FROM Conn.TBL_PRODUCTION P
        INNER JOIN #SelectedClients SC
            ON SC.ClientID = P.Client_ID
        INNER JOIN Conn.TBL_CLIENT_DETAILS_LIST CL
            ON CL.ClientId = P.Client_ID
        LEFT JOIN Conn.TBL_CLIENT_COMPILED C1
            ON C1.CompiledID = TRY_CONVERT(INT, P.Process)
        LEFT JOIN Conn.TBL_CLIENT_COMPILED C2
            ON C2.CompiledID = TRY_CONVERT(INT, P.SubProcess)
        LEFT JOIN Conn.TBL_Activity_Master A
            ON A.ActivityId = TRY_CONVERT(INT, P.Activity_ID)
           AND A.CID = P.Client_ID
        LEFT JOIN Conn.tbl_PRS_BDM BDM
            ON BDM.BDM_ID = TRY_CONVERT(INT, P.BDM)
        LEFT JOIN Conn.tbl_PRS_Agency AG
            ON AG.AgencyID = TRY_CONVERT(INT, P.Agency)
        OUTER APPLY
        (
            SELECT TOP (1) M.ProcessCompiledID, M.SubProcessCompiledID, M.ProcessName
            FROM #SPLIProcessMap M
            WHERE P.Client_ID = 6
              AND M.Sub_Process = LTRIM(RTRIM(P.Task_Type))
            ORDER BY M.ProcessCompiledID, M.SubProcessCompiledID
        ) SM

        WHERE P.Active = 1
          AND P.QC_Createdby = @ProcessorID
          AND P.QC_Createddate >= @ProcessDate
          AND P.QC_Createddate < DATEADD(DAY, 1, @ProcessDate);


        /*------------------------------------------------------------------
          RESULT SET 1: PRODUCTION DETAILS
        ------------------------------------------------------------------*/

        SELECT
            SNo, ProductionID, Processed_date, Client_ID, ClientName,
            ProcessID, ProcessName, SubProcessID, SubProcessName,
            Activity_ID, ActivityName,
            BDM_Name, Agency, Estimated_Payroll,
            EE_Name, Client_Name_Email_Subject, [Count], Internal_Error,
            Start_Time, End_Time, Process_time, ProcessDurationSeconds,
            Process_Comments, Issue_Description, Processed_By
        FROM #Production
        ORDER BY Client_ID, ProductionID;


        /*------------------------------------------------------------------
          RESULT SET 2: PRODUCTION SUMMARY BY CLIENT
        ------------------------------------------------------------------*/

        SELECT
            P.Client_ID,
            P.ClientName,
            COUNT(*) AS TotalRecords,
            SUM(ISNULL(P.[Count], 0)) AS TotalCount,
            SUM(ISNULL(TRY_CONVERT(DECIMAL(18, 2), NULLIF(P.Internal_Error, '')), 0))
                AS TotalInternalError,
            SUM(P.ProcessDurationSeconds) AS TotalProductionSeconds,
            CONCAT
            (
                SUM(P.ProcessDurationSeconds) / 3600, ':',
                RIGHT('0' + CONVERT(VARCHAR(2), (SUM(P.ProcessDurationSeconds) % 3600) / 60), 2), ':',
                RIGHT('0' + CONVERT(VARCHAR(2), SUM(P.ProcessDurationSeconds) % 60), 2)
            ) AS TotalProductionTime
        FROM #Production P
        GROUP BY P.Client_ID, P.ClientName
        ORDER BY P.ClientName;


        /*------------------------------------------------------------------
          RESULT SET 3: QC / AUDIT DETAILS
        ------------------------------------------------------------------*/

        SELECT
            SNo, ProductionID, QC_Createddate, Client_ID, ClientName,
            ProcessID, ProcessName, SubProcessID, SubProcessName,
            Activity_ID, ActivityName,
            BDM_Name, Agency, Estimated_Payroll,
            EE_Name, Client_Name_Email_Subject, [Count], Internal_Error,
            QC_Createdby, QC_Start, QC_End, QC_Time, QCDurationSeconds,
            IsBreak, QC_date
        FROM #QC
        ORDER BY Client_ID, ProductionID;


        /*------------------------------------------------------------------
          RESULT SET 4: QC / AUDIT SUMMARY BY CLIENT
        ------------------------------------------------------------------*/

        SELECT
            Q.Client_ID,
            Q.ClientName,
            COUNT(*) AS TotalRecords,
            SUM(ISNULL(Q.[Count], 0)) AS TotalCount,
            SUM(ISNULL(TRY_CONVERT(DECIMAL(18, 2), NULLIF(Q.Internal_Error, '')), 0))
                AS TotalInternalError,
            SUM(Q.QCDurationSeconds) AS TotalQCDurationSeconds,
            SUM(CASE WHEN Q.IsBreak = 1 THEN Q.QCDurationSeconds ELSE 0 END) AS QCBreakSeconds,
            SUM(CASE WHEN Q.IsBreak = 0 THEN Q.QCDurationSeconds ELSE 0 END) AS AuditSeconds
        FROM #QC Q
        GROUP BY Q.Client_ID, Q.ClientName
        ORDER BY Q.ClientName;


        /*------------------------------------------------------------------
          RESULT SET 5: CLIENT-WISE TOTAL TIME
        ------------------------------------------------------------------*/

        ;WITH ProductionTime AS
        (
            SELECT Client_ID, ClientName, SUM(ProcessDurationSeconds) AS ProductionSeconds
            FROM #Production
            GROUP BY Client_ID, ClientName
        ),
        QCTime AS
        (
            SELECT Client_ID, ClientName, SUM(QCDurationSeconds) AS QCSeconds
            FROM #QC
            GROUP BY Client_ID, ClientName
        ),
        ClientTime AS
        (
            SELECT
                COALESCE(P.Client_ID, Q.Client_ID) AS ClientID,
                COALESCE(P.ClientName, Q.ClientName) AS ClientName,
                ISNULL(P.ProductionSeconds, 0) AS ProductionSeconds,
                ISNULL(Q.QCSeconds, 0) AS QCSeconds
            FROM ProductionTime P
            FULL OUTER JOIN QCTime Q
                ON Q.Client_ID = P.Client_ID
        )
        SELECT
            ClientID,
            ClientName,
            ProductionSeconds,
            QCSeconds,
            ProductionSeconds + QCSeconds AS TotalSeconds,
            CONCAT
            (
                (ProductionSeconds + QCSeconds) / 3600, ':',
                RIGHT('0' + CONVERT(VARCHAR(2), ((ProductionSeconds + QCSeconds) % 3600) / 60), 2), ':',
                RIGHT('0' + CONVERT(VARCHAR(2), (ProductionSeconds + QCSeconds) % 60), 2)
            ) AS TotalTime
        FROM ClientTime
        ORDER BY ClientName;


        /*------------------------------------------------------------------
          RESULT SET 6: PROCESS-WISE COUNT
        ------------------------------------------------------------------*/

        SELECT
            P.ProcessID,
            P.ProcessName,
            COUNT(*) AS TotalRecords,
            SUM(ISNULL(P.[Count], 0)) AS TotalCount,
            SUM(ISNULL(TRY_CONVERT(DECIMAL(18, 2), NULLIF(P.Internal_Error, '')), 0))
                AS TotalInternalError
        FROM #Production P
        GROUP BY P.ProcessID, P.ProcessName
        ORDER BY P.ProcessName;


        /*------------------------------------------------------------------
          RESULT SET 7: OVERALL SUMMARY

          Production = Production duration excluding Client 86.
          Break      = Client 86 production + QC break duration.
          Audit      = QC duration - QC break duration.
          Total      = Production + Audit.
        ------------------------------------------------------------------*/

        DECLARE
            @ProductionSeconds BIGINT = 0,
            @Client86Seconds   BIGINT = 0,
            @TotalQCSeconds    BIGINT = 0,
            @QCBreakSeconds    BIGINT = 0,
            @BreakSeconds      BIGINT = 0,
            @AuditSeconds      BIGINT = 0,
            @TotalSeconds      BIGINT = 0;

        SELECT
            @ProductionSeconds = ISNULL(SUM(CASE WHEN Client_ID <> 86 THEN ProcessDurationSeconds ELSE 0 END), 0),
            @Client86Seconds   = ISNULL(SUM(CASE WHEN Client_ID = 86 THEN ProcessDurationSeconds ELSE 0 END), 0)
        FROM #Production;

        SELECT
            @TotalQCSeconds = ISNULL(SUM(QCDurationSeconds), 0),
            @QCBreakSeconds = ISNULL(SUM(CASE WHEN IsBreak = 1 THEN QCDurationSeconds ELSE 0 END), 0)
        FROM #QC;

        SET @BreakSeconds = @Client86Seconds + @QCBreakSeconds;
        SET @AuditSeconds = @TotalQCSeconds - @QCBreakSeconds;
        SET @TotalSeconds = @ProductionSeconds + @AuditSeconds;

        SELECT
            @ProductionSeconds AS ProductionSeconds,
            @AuditSeconds AS AuditSeconds,
            @BreakSeconds AS BreakSeconds,
            @TotalSeconds AS TotalSeconds,
            CONCAT(@ProductionSeconds / 3600, ':',
                   RIGHT('0' + CONVERT(VARCHAR(2), (@ProductionSeconds % 3600) / 60), 2), ':',
                   RIGHT('0' + CONVERT(VARCHAR(2), @ProductionSeconds % 60), 2)) AS ProductionTime,
            CONCAT(@AuditSeconds / 3600, ':',
                   RIGHT('0' + CONVERT(VARCHAR(2), (@AuditSeconds % 3600) / 60), 2), ':',
                   RIGHT('0' + CONVERT(VARCHAR(2), @AuditSeconds % 60), 2)) AS AuditTime,
            CONCAT(@BreakSeconds / 3600, ':',
                   RIGHT('0' + CONVERT(VARCHAR(2), (@BreakSeconds % 3600) / 60), 2), ':',
                   RIGHT('0' + CONVERT(VARCHAR(2), @BreakSeconds % 60), 2)) AS BreakTime,
            CONCAT(@TotalSeconds / 3600, ':',
                   RIGHT('0' + CONVERT(VARCHAR(2), (@TotalSeconds % 3600) / 60), 2), ':',
                   RIGHT('0' + CONVERT(VARCHAR(2), @TotalSeconds % 60), 2)) AS TotalTime;


        /*------------------------------------------------------------------
          10. CLEANUP
        ------------------------------------------------------------------*/

        DROP TABLE IF EXISTS #Production;
        DROP TABLE IF EXISTS #QC;
        DROP TABLE IF EXISTS #SPLIProcessMap;
        DROP TABLE IF EXISTS #SelectedClients;
        DROP TABLE IF EXISTS #AllowedClients;
        DROP TABLE IF EXISTS #AllowedProcessors;

    END TRY
    BEGIN CATCH

        THROW;

    END CATCH
END;