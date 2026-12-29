
/****************************************************************************************
    Stored Procedure : [Conn].[sp_MIS_Report_Dig]
    Purpose          : MIS Report with production and audit details.
    Created By       : Superadmin
    Modified By      : Karthikeyan
    Modified Date    : 29-Dec-2026

    Action : 1 = Username NOT LIKE 'CG%', 2 = Username LIKE 'CG%', 3 = Admin (all)

    Performance    : Production rows are filtered into #Prod first, then joined.

    SPLI (Client_ID = 6) - same rules as sp_Consolidated_Report_Dig:
                     1. Process_time is not mandatory.
                     2. Task_Type present : shown as Subprocess; Process comes from
                        subprocess ParentID = process PSID.
                     3. Task_Type blank   : uses Process / SubProcess IDs.
                     4. BDM_Name, Agency, Estimated_Payroll shown only
                        when Client 6 is included; Activity is NULL; the column is removed
                        when only Client 6 is selected.

    Sample         : EXEC Conn.sp_MIS_Report_Dig
                         @Action = 3, @Month = 1, @Year = 2026, @ClientID = '12';
****************************************************************************************/

CREATE PROCEDURE [Conn].[sp_MIS_Report_Dig]
(
    @Action     INT,
    @Month      INT = NULL,
    @Year       INT = NULL,
    @ClientID   VARCHAR(MAX) = NULL,
    @ProcessID  VARCHAR(MAX) = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    /* STEP 1: Validate input */
    IF @Action IS NULL OR @Action NOT IN (1, 2, 3)
        THROW 50001, 'Invalid Action. Use 1, 2 or 3.', 1;

    IF @Month IS NULL OR @Month NOT BETWEEN 1 AND 12
        THROW 50002, 'Invalid Month. Please provide a month between 1 and 12.', 1;

    IF @Year IS NULL
        THROW 50003, 'Year is required.', 1;

    /* STEP 2: Date range */
    DECLARE @StartDate DATE = DATEFROMPARTS(@Year, @Month, 1);
    DECLARE @EndDate   DATE = DATEADD(MONTH, 1, @StartDate);

    /* STEP 3: Client filter */
    CREATE TABLE #ClientFilter (ClientID INT NOT NULL PRIMARY KEY);

    IF ISNULL(LTRIM(RTRIM(@ClientID)), '') NOT IN ('', '0')
        INSERT INTO #ClientFilter (ClientID)
        SELECT DISTINCT TRY_CONVERT(INT, LTRIM(RTRIM(value)))
        FROM STRING_SPLIT(@ClientID, ',')
        WHERE TRY_CONVERT(INT, LTRIM(RTRIM(value))) IS NOT NULL;

    /* STEP 4: Process filter */
    CREATE TABLE #ProcessFilter (ProcessID INT NOT NULL PRIMARY KEY);

    IF ISNULL(LTRIM(RTRIM(@ProcessID)), '') NOT IN ('', '0')
        INSERT INTO #ProcessFilter (ProcessID)
        SELECT DISTINCT TRY_CONVERT(INT, LTRIM(RTRIM(value)))
        FROM STRING_SPLIT(@ProcessID, ',')
        WHERE TRY_CONVERT(INT, LTRIM(RTRIM(value))) IS NOT NULL;

    DECLARE @HasClient BIT =
        CASE WHEN EXISTS (SELECT 1 FROM #ClientFilter) THEN 1 ELSE 0 END;
    DECLARE @HasProcess BIT =
        CASE WHEN EXISTS (SELECT 1 FROM #ProcessFilter) THEN 1 ELSE 0 END;

    /* STEP 5: SPLI Process mapping (subprocess ParentID = process PSID) */
    SELECT
        LTRIM(RTRIM(S.Sub_Process)) AS Sub_Process,
        R.CompiledID                AS ProcessCompiledID,
        R.Process
    INTO #SPLIProcessMap
    FROM Conn.TBL_CLIENT_COMPILED S
    INNER JOIN Conn.TBL_CLIENT_COMPILED R
        ON R.PSID = S.ParentID
    WHERE S.Sub_Process IS NOT NULL
      AND R.Process IS NOT NULL;

    /* STEP 6: Filter production rows first */
    SELECT
        P.ProductionID, P.Received_date, P.Processed_date, P.Process, P.SubProcess,
        P.Activity_ID, P.Client_ID, P.EE_Name, P.Client_Name_Email_Subject,
        P.Start_Time, P.End_Time, P.Process_time, P.[Count], P.Process_Comments,
        P.[Status], P.Processed_By, P.QC_Createdby, P.QC_Createddate, P.QC_Start,
        P.QC_End, P.QC_Time, P.Audit_Error, P.Audit_Error_Count,
        P.Issue_Description, P.Audit_Status, P.Task_Type,
        P.BDM, P.Agency, P.Estimated_Payroll
    INTO #Prod
    FROM Conn.TBL_PRODUCTION P
    WHERE P.Active = 1
      /* SPLI does not require Process_time */
      AND (P.Client_ID = 6
           OR (P.Process_time IS NOT NULL AND P.Process_time <> '00:00:00'))
      AND P.Processed_date >= @StartDate
      AND P.Processed_date <  @EndDate
      AND (@HasClient = 0
           OR P.Client_ID IN (SELECT ClientID FROM #ClientFilter))
      AND
      (
          @HasProcess = 0

          /* Normal, and SPLI with blank Task_Type: match by Process ID */
          OR
          (
              (P.Client_ID <> 6 OR NULLIF(LTRIM(RTRIM(P.Task_Type)), '') IS NULL)
              AND EXISTS (SELECT 1 FROM #ProcessFilter F
                          WHERE F.ProcessID = TRY_CONVERT(INT, P.Process))
          )

          /* SPLI: Task_Type -> subprocess -> parent process */
          OR
          (
              P.Client_ID = 6
              AND EXISTS (SELECT 1
                          FROM #SPLIProcessMap M
                          INNER JOIN #ProcessFilter F
                              ON F.ProcessID = M.ProcessCompiledID
                          WHERE M.Sub_Process = LTRIM(RTRIM(P.Task_Type)))
          )
      )
    OPTION (RECOMPILE);

    /* STEP 7: MIS Report */
    SELECT
        P.ProductionID                          AS [Reference ID],
        C.ClientName                            AS [Client],
        CAST(P.Received_date AS DATE)           AS [Received Date],
        CAST(P.Processed_date AS DATE)          AS [Processed Date],
        CASE WHEN TT.TaskType IS NOT NULL
             THEN SM.Process
             ELSE C1.Process
        END                                     AS [Process],
        CASE WHEN TT.TaskType IS NOT NULL
             THEN P.Task_Type
             ELSE C2.Sub_Process
        END                                     AS [Subprocess],
        CASE WHEN P.Client_ID = 6 THEN NULL
             ELSE AM.ActivityName
        END                                     AS [Activity],
        CASE WHEN P.Client_ID = 6 THEN BDM.BDM_Name
        END                                     AS [BDM_Name],
        CASE WHEN P.Client_ID = 6 THEN AG.AgencyName
        END                                     AS [Agency],
        CASE WHEN P.Client_ID = 6 THEN P.Estimated_Payroll
        END                                     AS [Estimated_Payroll],
        P.EE_Name                               AS [Client Name],
        P.Client_Name_Email_Subject             AS [Reference],
        P.Start_Time                            AS [Start Time (First Start)],
        P.End_Time                              AS [End Time (Last End)],
        P.Process_time                          AS [Total Process Time],
        ISNULL(SUM(P.[Count]), 0)               AS [Production Count],
        P.Process_Comments                      AS [Process Comments],
        P.[Status]                              AS [Production Status],
        U.First_Name + ' ' + U.Last_Name        AS [Processor Name],
        U.Username                              AS [Processor EmpID],
        CAST(P.QC_Createddate AS DATE)          AS [Audited Date],
        P.QC_Start                              AS [Audit Start Time (First Start)],
        P.QC_End                                AS [Audit End Time (Last End)],
        P.QC_Time                               AS [Audit Total Time],
        COUNT(P.QC_Createdby)                   AS [Audit Count],
        P.Audit_Error                           AS [Audit Error],
        P.Audit_Error_Count                     AS [Audit Error Count],
        P.Issue_Description                     AS [Issue Description],
        P.Audit_Status                          AS [Audit Status],
        UQC.First_Name + ' ' + UQC.Last_Name    AS [Audit Processor Name],
        UQC.Username                            AS [Audit Processor EmpID],
        RIGHT('00' + CAST(SUM(T.TotalSeconds) / 3600 AS VARCHAR), 2) + ':' +
        RIGHT('00' + CAST((SUM(T.TotalSeconds) % 3600) / 60 AS VARCHAR), 2) + ':' +
        RIGHT('00' + CAST(SUM(T.TotalSeconds) % 60 AS VARCHAR), 2) AS [Total Time],
        ISNULL(SUM(P.[Count]), 0) + COUNT(P.QC_Createdby) AS [Total Count]
    INTO #Report
    FROM #Prod P
    LEFT JOIN Conn.TBL_CLIENT_COMPILED C1     ON C1.CompiledID = TRY_CONVERT(INT, P.Process)
    LEFT JOIN Conn.TBL_CLIENT_COMPILED C2     ON C2.CompiledID = TRY_CONVERT(INT, P.SubProcess)
    LEFT JOIN Conn.TBL_Activity_Master AM     ON AM.ActivityId = TRY_CONVERT(INT, P.Activity_ID)
    LEFT JOIN Conn.TBL_CLIENT_DETAILS_LIST C  ON C.ClientId = P.Client_ID
    LEFT JOIN Conn.TBL_USERS_MASTERS U        ON U.User_ID = TRY_CONVERT(INT, P.Processed_By)
    LEFT JOIN Conn.TBL_USERS_MASTERS UQC      ON UQC.User_ID = TRY_CONVERT(INT, P.QC_Createdby)
    LEFT JOIN Conn.tbl_PRS_BDM BDM            ON BDM.BDM_ID = TRY_CONVERT(INT, P.BDM)
    LEFT JOIN Conn.tbl_PRS_Agency AG          ON AG.AgencyID = TRY_CONVERT(INT, P.Agency)
    /* SPLI rows with a Task_Type */
    CROSS APPLY
    (
        SELECT CASE WHEN P.Client_ID = 6
                    THEN NULLIF(LTRIM(RTRIM(P.Task_Type)), '')
               END AS TaskType
    ) TT
    /* TOP (1) avoids duplicate report rows */
    OUTER APPLY
    (
        SELECT TOP (1) M.Process
        FROM #SPLIProcessMap M
        WHERE M.Sub_Process = TT.TaskType
        ORDER BY
            CASE WHEN M.ProcessCompiledID IN (SELECT ProcessID FROM #ProcessFilter)
                 THEN 0 ELSE 1 END,
            M.ProcessCompiledID
    ) SM
    CROSS APPLY
    (
        SELECT
            /* Process time */
            CASE
                WHEN LEN(P.Process_time) - LEN(REPLACE(P.Process_time, ':', '')) = 1
                THEN ISNULL(TRY_CAST(PARSENAME(REPLACE(P.Process_time, ':', '.'), 2) AS INT), 0) * 3600
                   + ISNULL(TRY_CAST(PARSENAME(REPLACE(P.Process_time, ':', '.'), 1) AS INT), 0) * 60
                ELSE ISNULL(TRY_CAST(PARSENAME(REPLACE(P.Process_time, ':', '.'), 3) AS INT), 0) * 3600
                   + ISNULL(TRY_CAST(PARSENAME(REPLACE(P.Process_time, ':', '.'), 2) AS INT), 0) * 60
                   + ISNULL(TRY_CAST(PARSENAME(REPLACE(P.Process_time, ':', '.'), 1) AS INT), 0)
            END
            +
            /* QC time */
            CASE
                WHEN LEN(ISNULL(P.QC_Time, '')) - LEN(REPLACE(ISNULL(P.QC_Time, ''), ':', '')) = 1
                THEN ISNULL(TRY_CAST(PARSENAME(REPLACE(P.QC_Time, ':', '.'), 2) AS INT), 0) * 3600
                   + ISNULL(TRY_CAST(PARSENAME(REPLACE(P.QC_Time, ':', '.'), 1) AS INT), 0) * 60
                ELSE ISNULL(TRY_CAST(PARSENAME(REPLACE(P.QC_Time, ':', '.'), 3) AS INT), 0) * 3600
                   + ISNULL(TRY_CAST(PARSENAME(REPLACE(P.QC_Time, ':', '.'), 2) AS INT), 0) * 60
                   + ISNULL(TRY_CAST(PARSENAME(REPLACE(P.QC_Time, ':', '.'), 1) AS INT), 0)
            END AS TotalSeconds
    ) T
    WHERE
        /* Action filter */
        @Action = 3
        OR (@Action = 1 AND U.Username NOT LIKE 'CG%')
        OR (@Action = 2 AND U.Username LIKE 'CG%')
    GROUP BY
        P.ProductionID, P.Client_ID, C.ClientName, P.Received_date, P.Processed_date,
        C1.Process, C2.Sub_Process, AM.ActivityName, BDM.BDM_Name, AG.AgencyName,
        P.Estimated_Payroll, P.EE_Name, P.Client_Name_Email_Subject, P.Start_Time,
        P.End_Time, P.Process_time, P.Process_Comments, P.[Status], U.First_Name,
        U.Last_Name, U.Username, P.QC_Createddate, P.QC_Start, P.QC_End, P.QC_Time,
        P.Audit_Error, P.Audit_Error_Count, P.Issue_Description, P.Audit_Status,
        UQC.First_Name, UQC.Last_Name, UQC.Username,
        P.Task_Type, TT.TaskType, SM.Process
    OPTION (RECOMPILE);

    /* STEP 8: Show columns based on the client selection */
    IF @HasClient = 1
       AND NOT EXISTS (SELECT 1 FROM #ClientFilter WHERE ClientID <> 6)
        ALTER TABLE #Report DROP COLUMN [Activity];

    /* Remove SPLI columns when Client 6 is not selected */
    IF @HasClient = 1
       AND NOT EXISTS (SELECT 1 FROM #ClientFilter WHERE ClientID = 6)
        ALTER TABLE #Report DROP COLUMN [BDM_Name], [Agency], [Estimated_Payroll];

    SELECT *
    FROM #Report
    ORDER BY [Processed Date] ASC;
END;