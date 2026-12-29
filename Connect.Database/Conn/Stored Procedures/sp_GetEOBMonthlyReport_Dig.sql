
/***************************************************************************************
    Stored Procedure : [Conn].[sp_GetEOBMonthlyReport_Dig]

    Purpose          : Processor Monthly Report (replaces the inline SQL in
                       EOB_Monthly_Report.aspx.cs), including SPLI (Client ID 6).

    Authorization    : Same rules as sp_GetEOBDailyReport_Dig.

    SPLI (Client 6)  : Task_Type present -> SubProcess = Task_Type,
                                            Process via ParentID = PSID
                       Task_Type blank   -> Process / SubProcess IDs

    Result Sets      : 1. Report Header
                       2. Production Details
                       3. Audit Details
                       4. Process-wise Count
                       5. Client-wise Total Time
                       6. Overall Summary
     Created By   : Karthikeyan
     Created Date : 2026-12-28
     Modified     :

    Sample execution :
        EXEC [Conn].[sp_GetEOBMonthlyReport_Dig]
            @UserID = 1, @ClientIDs = '6,86', @ProcessorID = 1199,
            @Month = 12, @Year = 2026;
****************************************************************************************/

CREATE   PROCEDURE [Conn].[sp_GetEOBMonthlyReport_Dig]
(
    @UserID       INT,
    @ClientIDs    NVARCHAR(MAX),
    @ProcessorID  INT,
    @Month        INT,
    @Year         INT
)
AS
BEGIN
    SET NOCOUNT ON;

    /*------------------------------------------------------------------
      1. VALIDATION
    ------------------------------------------------------------------*/

    IF ISNULL(@UserID, 0) <= 0
        THROW 50001, 'Invalid User ID.', 1;

    IF @Month IS NULL OR @Month NOT BETWEEN 1 AND 12
       OR @Year IS NULL OR @Year NOT BETWEEN 2000 AND 2100
        THROW 50002, 'Valid Month and Year are required.', 1;

    IF ISNULL(LTRIM(RTRIM(@ClientIDs)), '') = ''
        THROW 50003, 'Please select at least one client.', 1;

    IF ISNULL(@ProcessorID, 0) <= 0
        THROW 50004, 'Please select a processor.', 1;

    DECLARE @FromDate DATE = DATEFROMPARTS(@Year, @Month, 1);
    DECLARE @ToDate   DATE = DATEADD(MONTH, 1, @FromDate);   -- exclusive

    DECLARE @RoleID INT;

    SELECT @RoleID = Role_Id
    FROM Conn.TBL_USERS_MASTERS
    WHERE User_ID = @UserID AND Active = 1;

    IF @RoleID IS NULL
        THROW 50005, 'User is inactive or does not exist.', 1;

    /*------------------------------------------------------------------
      2. PROCESSOR AUTHORIZATION
         500: all | 504: self + 1 level | 505: self + 4 levels | else: self
    ------------------------------------------------------------------*/

    DECLARE @MaxLevel INT =
        CASE @RoleID WHEN 504 THEN 1 WHEN 505 THEN 4 ELSE 0 END;

    ;WITH Hierarchy AS
    (
        SELECT User_ID, 0 AS Lvl
        FROM Conn.TBL_USERS_MASTERS
        WHERE User_ID = @UserID AND Active = 1

        UNION ALL

        SELECT E.User_ID, H.Lvl + 1
        FROM Conn.TBL_USERS_MASTERS E
        INNER JOIN Hierarchy H
            ON E.Reporting_manager = H.User_ID
        WHERE E.Active = 1
          AND H.Lvl < @MaxLevel
    )
    SELECT DISTINCT User_ID
    INTO #AllowedProcessors
    FROM Hierarchy;

    IF NOT EXISTS
    (
        SELECT 1
        FROM Conn.TBL_USERS_MASTERS U
        WHERE U.User_ID = @ProcessorID
          AND U.Active = 1
          AND (@RoleID = 500
               OR U.User_ID IN (SELECT User_ID FROM #AllowedProcessors))
    )
        THROW 50006, 'You are not authorized to view this processor report.', 1;

    /*------------------------------------------------------------------
      3. CLIENT SELECTION AND AUTHORIZATION
    ------------------------------------------------------------------*/

    IF EXISTS
    (
        SELECT 1
        FROM STRING_SPLIT(@ClientIDs, ',')
        WHERE ISNULL(TRY_CONVERT(INT, LTRIM(RTRIM(value))), 0) <= 0
    )
        THROW 50007, 'Invalid Client ID supplied.', 1;

    SELECT DISTINCT TRY_CONVERT(INT, LTRIM(RTRIM(value))) AS ClientID
    INTO #SelectedClients
    FROM STRING_SPLIT(@ClientIDs, ',');

    IF @RoleID NOT IN (500, 504)
       AND EXISTS
       (
           SELECT 1
           FROM #SelectedClients SC
           WHERE SC.ClientID <> 86
             AND NOT EXISTS
             (
                 SELECT 1
                 FROM Conn.TBL_USER_CLIENT_ASSIGN A
                 CROSS APPLY STRING_SPLIT(A.ClientID, ',') S
                 WHERE A.UserID = @UserID
                   AND A.Active = 1
                   AND TRY_CONVERT(INT, LTRIM(RTRIM(S.value))) = SC.ClientID
             )
       )
        THROW 50009, 'You are not authorized to access one or more selected clients.', 1;

    IF EXISTS
    (
        SELECT 1
        FROM #SelectedClients SC
        WHERE NOT EXISTS
        (
            SELECT 1
            FROM Conn.TBL_CLIENT_DETAILS_LIST C
            WHERE C.ClientId = SC.ClientID AND C.Active = 1
        )
    )
        THROW 50008, 'One or more selected clients are inactive or invalid.', 1;

    /*------------------------------------------------------------------
      4. SPLI PROCESS MAPPING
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
      5. BASE ROWS (Production and Audit)
    ------------------------------------------------------------------*/

    SELECT
        V.Section,
        P.ProductionID,
        P.Processed_date,
        P.Client_ID,
        CL.ClientName AS Project,

        CASE WHEN X.UseTaskType = 1 THEN SM.ProcessCompiledID
             ELSE TRY_CONVERT(INT, P.Process) END AS ProcessID,
        CASE WHEN X.UseTaskType = 1 THEN SM.ProcessName
             ELSE C1.Process END AS ProcessName,
        CASE WHEN X.UseTaskType = 1 THEN SM.SubProcessCompiledID
             ELSE TRY_CONVERT(INT, P.SubProcess) END AS SubProcessID,
        CASE WHEN X.UseTaskType = 1 THEN P.Task_Type
             ELSE C2.Sub_Process END AS SubProcessName,

        CASE WHEN P.Client_ID = 6 THEN BDM.BDM_Name END AS BDM_Name,
        CASE WHEN P.Client_ID = 6 THEN AG.AgencyName END AS Agency,
        CASE WHEN P.Client_ID = 6 THEN P.Estimated_Payroll END AS Estimated_Payroll,

        P.Client_Name_Email_Subject AS ClientName,
        ISNULL(P.[Count], 0) AS [Count],
        V.StartTime,
        V.EndTime,
        V.Duration,
        V.Comments,

        ISNULL(DATEDIFF(SECOND, CONVERT(TIME(0), '00:00:00'),
               TRY_CONVERT(TIME(0), NULLIF(V.Duration, ''))), 0) AS DurationSeconds,

        CAST(0 AS BIT) AS IsBreak

    INTO #Rows

    FROM Conn.TBL_PRODUCTION P
    CROSS APPLY
    (
        VALUES
        (
            'Process',
            TRY_CONVERT(INT, P.Processed_By),
            CONVERT(VARCHAR(30), P.Start_Time, 120),
            CONVERT(VARCHAR(30), P.End_Time, 120),
            CONVERT(VARCHAR(30), P.Process_time),
            CONVERT(NVARCHAR(MAX), P.Process_Comments)
        ),
        (
            'Audit',
            TRY_CONVERT(INT, P.QC_Createdby),
            CONVERT(VARCHAR(30), P.QC_Start, 120),
            CONVERT(VARCHAR(30), P.QC_End, 120),
            CONVERT(VARCHAR(30), P.QC_Time),
            CONVERT(NVARCHAR(MAX), P.Issue_Description)
        )
    ) V (Section, UserID, StartTime, EndTime, Duration, Comments)
    CROSS APPLY
    (
        SELECT CASE WHEN P.Client_ID = 6
                     AND NULLIF(LTRIM(RTRIM(P.Task_Type)), '') IS NOT NULL
                    THEN 1 ELSE 0 END AS UseTaskType
    ) X
    INNER JOIN #SelectedClients SC
        ON SC.ClientID = P.Client_ID
    INNER JOIN Conn.TBL_CLIENT_DETAILS_LIST CL
        ON CL.ClientId = P.Client_ID
    LEFT JOIN Conn.TBL_CLIENT_COMPILED C1
        ON C1.CompiledID = TRY_CONVERT(INT, P.Process)
    LEFT JOIN Conn.TBL_CLIENT_COMPILED C2
        ON C2.CompiledID = TRY_CONVERT(INT, P.SubProcess)
    LEFT JOIN Conn.tbl_PRS_BDM BDM
        ON BDM.BDM_ID = TRY_CONVERT(INT, P.BDM)
    LEFT JOIN Conn.tbl_PRS_Agency AG
        ON AG.AgencyID = TRY_CONVERT(INT, P.Agency)
    OUTER APPLY
    (
        SELECT TOP (1) M.ProcessCompiledID, M.SubProcessCompiledID, M.ProcessName
        FROM #SPLIProcessMap M
        WHERE X.UseTaskType = 1
          AND M.Sub_Process = LTRIM(RTRIM(P.Task_Type))
        ORDER BY M.ProcessCompiledID, M.SubProcessCompiledID
    ) SM
    WHERE P.Active = 1
      AND V.UserID = @ProcessorID
      AND P.Processed_date >= @FromDate
      AND P.Processed_date < @ToDate;

    UPDATE #Rows
    SET IsBreak = 1
    WHERE SubProcessName LIKE '%break%';

    /*------------------------------------------------------------------
      RESULT SET 1: REPORT HEADER
    ------------------------------------------------------------------*/

    SELECT
        'Processor Monthly Report' AS ReportTitle,
        CONCAT(First_Name, ' ', Last_Name) AS ProcessorName,
        Username AS EmpID,
        DATENAME(MONTH, @FromDate) AS MonthName,
        @Year AS ReportYear
    FROM Conn.TBL_USERS_MASTERS
    WHERE User_ID = @ProcessorID;

    /*------------------------------------------------------------------
      RESULT SETS 2 and 3: PRODUCTION DETAILS, AUDIT DETAILS
    ------------------------------------------------------------------*/

    SELECT
        ROW_NUMBER() OVER (ORDER BY Client_ID, Processed_date, ProductionID) AS SNo,
        ProductionID, Processed_date AS [Date], Client_ID, Project,
        ProcessName AS Process, SubProcessName AS SubProcess,
        BDM_Name, Agency, Estimated_Payroll,
        ClientName, [Count], StartTime, EndTime, Duration, Comments,
        DurationSeconds, IsBreak
    FROM #Rows
    WHERE Section = 'Process'
    ORDER BY SNo;

    SELECT
        ROW_NUMBER() OVER (ORDER BY Client_ID, Processed_date, ProductionID) AS SNo,
        ProductionID, Processed_date AS [Date], Client_ID, Project,
        ProcessName AS Process, SubProcessName AS SubProcess,
        BDM_Name, Agency, Estimated_Payroll,
        ClientName, [Count], StartTime, EndTime, Duration, Comments,
        DurationSeconds, IsBreak
    FROM #Rows
    WHERE Section = 'Audit'
    ORDER BY SNo;

    /*------------------------------------------------------------------
      RESULT SET 4: PROCESS-WISE COUNT (Production only)
    ------------------------------------------------------------------*/

    SELECT
        ProcessName AS Process,
        SUM([Count]) AS TotalCount
    FROM #Rows
    WHERE Section = 'Process'
    GROUP BY ProcessName
    ORDER BY ProcessName;

    /*------------------------------------------------------------------
      RESULT SET 5: CLIENT-WISE TOTAL TIME (excluding breaks)
    ------------------------------------------------------------------*/

    SELECT
        T.Client_ID,
        T.Project,
        T.TotalSeconds,
        CONCAT(T.TotalSeconds / 3600, ':',
               RIGHT('0' + CONVERT(VARCHAR(2), (T.TotalSeconds % 3600) / 60), 2)) AS TotalTime
    FROM
    (
        SELECT Client_ID, Project, SUM(DurationSeconds) AS TotalSeconds
        FROM #Rows
        WHERE IsBreak = 0
        GROUP BY Client_ID, Project
    ) T
    ORDER BY T.Project;

    /*------------------------------------------------------------------
      RESULT SET 6: OVERALL SUMMARY

      Production = Production duration excluding breaks
      Break      = Production break duration
      Audit      = All audit duration
      Total      = Production + Audit
    ------------------------------------------------------------------*/

    SELECT
        S.ProductionSeconds,
        S.BreakSeconds,
        S.AuditSeconds,
        S.ProductionSeconds + S.AuditSeconds AS TotalSeconds,
        CONCAT(S.ProductionSeconds / 3600, ':',
               RIGHT('0' + CONVERT(VARCHAR(2), (S.ProductionSeconds % 3600) / 60), 2)) AS ProductionTime,
        CONCAT(S.BreakSeconds / 3600, ':',
               RIGHT('0' + CONVERT(VARCHAR(2), (S.BreakSeconds % 3600) / 60), 2)) AS BreakTime,
        CONCAT(S.AuditSeconds / 3600, ':',
               RIGHT('0' + CONVERT(VARCHAR(2), (S.AuditSeconds % 3600) / 60), 2)) AS AuditTime,
        CONCAT((S.ProductionSeconds + S.AuditSeconds) / 3600, ':',
               RIGHT('0' + CONVERT(VARCHAR(2), ((S.ProductionSeconds + S.AuditSeconds) % 3600) / 60), 2)) AS TotalTime,
        S.AuditCount
    FROM
    (
        SELECT
            ISNULL(SUM(CASE WHEN Section = 'Process' AND IsBreak = 0 THEN DurationSeconds END), 0) AS ProductionSeconds,
            ISNULL(SUM(CASE WHEN Section = 'Process' AND IsBreak = 1 THEN DurationSeconds END), 0) AS BreakSeconds,
            ISNULL(SUM(CASE WHEN Section = 'Audit' THEN DurationSeconds END), 0) AS AuditSeconds,
            ISNULL(SUM(CASE WHEN Section = 'Audit' THEN [Count] END), 0) AS AuditCount
        FROM #Rows
    ) S;
END;