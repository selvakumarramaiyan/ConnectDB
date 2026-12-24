
/*
===============================================================================
 Procedure Name : [Conn].[sp_Consolidated_Report_Dig]

 Description    : Retrieves unified Normal and SPLI consolidated production
                  and audit report details.

                  Client_ID = 6 identifies SPLI records.

                  NORMAL REPORT:
                  - Process
                  - Subprocess
                  - Activity

                  SPLI REPORT:
                  - Subprocess (from Task_Type)
                  - BDM Name
                  - Agency
                  - Estimated Payroll

                  COMMON:
                  - Production details
                  - Processor details
                  - Audit details
                  - Production Count
                  - Audit Count
                  - Total Time
                  - Total Count

                  Supports date range, client, process, subprocess,
                  processor and QC filters.

                  Enforces role-based access for Admin, Team Lead,
                  Manager and other users.

 Tables Used    : [Conn].[TBL_PRODUCTION]
                  [Conn].[TBL_USERS_MASTERS]
                  [Conn].[TBL_CLIENT_COMPILED]
                  [Conn].[TBL_Activity_Master]
                  [Conn].[TBL_CLIENT_DETAILS_LIST]
                  [Conn].[tbl_PRS_BDM]
                  [Conn].[tbl_PRS_Agency]

 Functions Used : STRING_SPLIT

 Sample Execution:

 EXEC [Conn].[sp_Consolidated_Report_Dig]
      @FromDate = '2026-12-01',
      @ToDate = '2026-12-22',
      @ClientID = NULL,
      @ProcessID = NULL,
      @SubProcessID = NULL,
      @ProcessorID = NULL,
      @QCBy = NULL,
      @LoggedInUserID = 1,
      @LoggedInUserRole = 500;

 Created By    : SuperAdmin
 Modified By   : Karthikeyan
 Modified Date : 2026-12-24

 Changes Made  :
                  1. Combined Normal and SPLI consolidated reports.
                  2. Client_ID = 6 identifies SPLI records.
                  3. Added SPLI-specific BDM, Agency
                     and Estimated Payroll columns.
                  4. Retained existing role-based authorization.
                  5. Retained common filtering and calculations.
                  6. Unified the report output structure.
                  7. SPLI Task_Type is returned in the Subprocess column.
                  8. Subprocess filter now applies to SPLI records
                     by matching Task_Type with Sub_Process name.
                  9. SPLI Process is derived from the subprocess
                     ParentID = process PSID, and can be filtered.
                 10. SPLI rows with blank Task_Type use the Process
                     and SubProcess IDs.
===============================================================================
*/

CREATE PROCEDURE [Conn].[sp_Consolidated_Report_Dig]
(
    @FromDate DATETIME,
    @ToDate DATETIME,
    @ClientID VARCHAR(MAX) = NULL,
    @ProcessID VARCHAR(MAX) = NULL,
    @SubProcessID VARCHAR(MAX) = NULL,
    @ProcessorID VARCHAR(MAX) = NULL,
    @QCBy VARCHAR(MAX) = NULL,
    @LoggedInUserID INT,
    @LoggedInUserRole VARCHAR(MAX) = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    --------------------------------------------------------------------------
    -- 1. VALIDATION
    --------------------------------------------------------------------------

    IF @FromDate IS NULL OR @ToDate IS NULL
        THROW 50001, 'From Date and To Date are required.', 1;

    IF @FromDate > @ToDate
        THROW 50002, 'From Date cannot be greater than To Date.', 1;

    DECLARE @RoleID INT =
        TRY_CONVERT(INT, @LoggedInUserRole);

    DECLARE @IsPrivileged BIT =
        CASE
            WHEN @RoleID IN (500, 504, 505) THEN 1
            ELSE 0
        END;

    --------------------------------------------------------------------------
    -- 2. FILTER FLAGS
    --------------------------------------------------------------------------

    DECLARE @HasClientFilter BIT =
        CASE
            WHEN NULLIF(LTRIM(RTRIM(@ClientID)), '') IS NULL
                 OR LTRIM(RTRIM(@ClientID)) = '0'
            THEN 0 ELSE 1
        END;

    DECLARE @HasProcessFilter BIT =
        CASE
            WHEN NULLIF(LTRIM(RTRIM(@ProcessID)), '') IS NULL
                 OR LTRIM(RTRIM(@ProcessID)) = '0'
            THEN 0 ELSE 1
        END;

    DECLARE @HasSubProcessFilter BIT =
        CASE
            WHEN NULLIF(LTRIM(RTRIM(@SubProcessID)), '') IS NULL
                 OR LTRIM(RTRIM(@SubProcessID)) = '0'
            THEN 0 ELSE 1
        END;

    DECLARE @HasProcessorFilter BIT =
        CASE
            WHEN NULLIF(LTRIM(RTRIM(@ProcessorID)), '') IS NULL
                 OR LTRIM(RTRIM(@ProcessorID)) = '0'
            THEN 0 ELSE 1
        END;

    DECLARE @HasQCFilter BIT =
        CASE
            WHEN NULLIF(LTRIM(RTRIM(@QCBy)), '') IS NULL
                 OR LTRIM(RTRIM(@QCBy)) = '0'
            THEN 0 ELSE 1
        END;

    --------------------------------------------------------------------------
    -- 3. CSV FILTER TABLES
    --------------------------------------------------------------------------

    CREATE TABLE #ClientIds     (ID INT NOT NULL PRIMARY KEY);
    CREATE TABLE #ProcessIds    (ID INT NOT NULL PRIMARY KEY);
    CREATE TABLE #SubProcessIds (ID INT NOT NULL PRIMARY KEY);
    CREATE TABLE #ProcessorIds  (ID INT NOT NULL PRIMARY KEY);
    CREATE TABLE #QCIds         (ID INT NOT NULL PRIMARY KEY);

    IF @HasClientFilter = 1
    BEGIN
        INSERT INTO #ClientIds (ID)
        SELECT DISTINCT TRY_CONVERT(INT, LTRIM(RTRIM(value)))
        FROM STRING_SPLIT(@ClientID, ',')
        WHERE TRY_CONVERT(INT, LTRIM(RTRIM(value))) IS NOT NULL;
    END;

    IF @HasProcessFilter = 1
    BEGIN
        INSERT INTO #ProcessIds (ID)
        SELECT DISTINCT TRY_CONVERT(INT, LTRIM(RTRIM(value)))
        FROM STRING_SPLIT(@ProcessID, ',')
        WHERE TRY_CONVERT(INT, LTRIM(RTRIM(value))) IS NOT NULL;
    END;

    IF @HasSubProcessFilter = 1
    BEGIN
        INSERT INTO #SubProcessIds (ID)
        SELECT DISTINCT TRY_CONVERT(INT, LTRIM(RTRIM(value)))
        FROM STRING_SPLIT(@SubProcessID, ',')
        WHERE TRY_CONVERT(INT, LTRIM(RTRIM(value))) IS NOT NULL;
    END;

    IF @HasProcessorFilter = 1
    BEGIN
        INSERT INTO #ProcessorIds (ID)
        SELECT DISTINCT TRY_CONVERT(INT, LTRIM(RTRIM(value)))
        FROM STRING_SPLIT(@ProcessorID, ',')
        WHERE TRY_CONVERT(INT, LTRIM(RTRIM(value))) IS NOT NULL;
    END;

    IF @HasQCFilter = 1
    BEGIN
        INSERT INTO #QCIds (ID)
        SELECT DISTINCT TRY_CONVERT(INT, LTRIM(RTRIM(value)))
        FROM STRING_SPLIT(@QCBy, ',')
        WHERE TRY_CONVERT(INT, LTRIM(RTRIM(value))) IS NOT NULL;
    END;

    --------------------------------------------------------------------------
    -- Names of the selected subprocess IDs (used to match SPLI Task_Type)
    --------------------------------------------------------------------------

    SELECT DISTINCT
        LTRIM(RTRIM(CC.Sub_Process)) AS Sub_Process
    INTO #SubProcessNames
    FROM Conn.TBL_CLIENT_COMPILED CC
    INNER JOIN #SubProcessIds S
        ON S.ID = CC.CompiledID
    WHERE CC.Sub_Process IS NOT NULL;

    --------------------------------------------------------------------------
    -- SPLI Process mapping: subprocess ParentID = process PSID
    --------------------------------------------------------------------------

    SELECT
        LTRIM(RTRIM(S.Sub_Process)) AS Sub_Process,
        R.CompiledID AS ProcessCompiledID,
        R.Process
    INTO #SPLIProcessMap
    FROM Conn.TBL_CLIENT_COMPILED S
    INNER JOIN Conn.TBL_CLIENT_COMPILED R
        ON R.PSID = S.ParentID
    WHERE S.Sub_Process IS NOT NULL
      AND R.Process IS NOT NULL;

    --------------------------------------------------------------------------
    -- 4. USER AUTHORIZATION
    --------------------------------------------------------------------------

    DECLARE @IsAllowedUser BIT = 1;

    IF @IsPrivileged = 0
    BEGIN
        SET @IsAllowedUser =
            CASE
                WHEN EXISTS
                (
                    SELECT 1
                    FROM Conn.TBL_USERS_MASTERS
                    WHERE User_ID = @LoggedInUserID
                      AND Active = 1
                )
                THEN 1
                ELSE 0
            END;
    END;

    --------------------------------------------------------------------------
    -- 5. FILTER PRODUCTION RECORDS FIRST
    --------------------------------------------------------------------------

    SELECT
        P.ProductionID,
        P.Client_ID,
        P.Received_date,
        P.Processed_date,

        -- NORMAL REPORT FIELDS
        P.Process,
        P.SubProcess,
        P.Activity_ID,

        -- SPLI REPORT FIELDS
        P.Task_Type,
        P.BDM,
        P.Agency,
        P.Estimated_Payroll,

        -- COMMON PRODUCTION FIELDS
        P.EE_Name,
        P.Client_Name_Email_Subject,
        P.Start_Time,
        P.End_Time,
        P.Process_time,
        P.[Count],
        P.Process_Comments,
        P.[Status],
        P.Processed_By,

        -- AUDIT FIELDS
        P.QC_Createddate,
        P.QC_Start,
        P.QC_End,
        P.QC_Time,
        P.QC_Createdby,
        P.Audit_Error,
        P.Audit_Error_Count,
        P.Issue_Description,
        P.Audit_Status

    INTO #FilteredProduction

    FROM Conn.TBL_PRODUCTION P

    WHERE
        P.Active = 1

        -- SPLI (Client_ID = 6) does not require Process_time
        AND
        (
            P.Client_ID = 6
            OR
            (
                P.Process_time IS NOT NULL
                AND P.Process_time <> '00:00:00'
            )
        )

        -- DATE FILTER
        AND P.Processed_date >= @FromDate
        AND P.Processed_date < DATEADD(DAY, 1, @ToDate)

        -- CLIENT FILTER
        AND
        (
            @HasClientFilter = 0
            OR EXISTS
            (
                SELECT 1
                FROM #ClientIds F
                WHERE F.ID = P.Client_ID
            )
        )

        -- PROCESS FILTER
        AND
        (
            @HasProcessFilter = 0

            -- NORMAL: match by ID
            OR
            (
                (P.Client_ID <> 6 OR NULLIF(LTRIM(RTRIM(P.Task_Type)), '') IS NULL)
                AND EXISTS
                (
                    SELECT 1
                    FROM #ProcessIds F
                    WHERE F.ID = TRY_CONVERT(INT, P.Process)
                )
            )

            -- SPLI: Task_Type -> subprocess -> parent process
            OR
            (
                P.Client_ID = 6
                AND EXISTS
                (
                    SELECT 1
                    FROM #SPLIProcessMap M
                    INNER JOIN #ProcessIds F
                        ON F.ID = M.ProcessCompiledID
                    WHERE M.Sub_Process = LTRIM(RTRIM(P.Task_Type))
                )
            )
        )

        -- SUBPROCESS FILTER
        AND
        (
            @HasSubProcessFilter = 0

            -- NORMAL: match by ID
            OR
            (
                (P.Client_ID <> 6 OR NULLIF(LTRIM(RTRIM(P.Task_Type)), '') IS NULL)
                AND EXISTS
                (
                    SELECT 1
                    FROM #SubProcessIds F
                    WHERE F.ID = TRY_CONVERT(INT, P.SubProcess)
                )
            )

            -- SPLI: match by name
            OR
            (
                P.Client_ID = 6
                AND EXISTS
                (
                    SELECT 1
                    FROM #SubProcessNames N
                    WHERE N.Sub_Process = LTRIM(RTRIM(P.Task_Type))
                )
            )
        )

        ----------------------------------------------------------------------
        -- PROCESSOR / QC FILTER / AUTHORIZATION
        ----------------------------------------------------------------------

        AND
        (
            -- NEITHER PROCESSOR NOR QC FILTER
            (
                @HasProcessorFilter = 0
                AND @HasQCFilter = 0
                AND
                (
                    @IsPrivileged = 1
                    OR
                    (
                        @IsAllowedUser = 1
                        AND
                        (
                            TRY_CONVERT(INT, P.Processed_By) = @LoggedInUserID
                            OR TRY_CONVERT(INT, P.QC_Createdby) = @LoggedInUserID
                        )
                    )
                )
            )

            OR

            -- PROCESSOR ONLY
            (
                @HasProcessorFilter = 1
                AND @HasQCFilter = 0
                AND EXISTS
                (
                    SELECT 1
                    FROM #ProcessorIds F
                    WHERE F.ID = TRY_CONVERT(INT, P.Processed_By)
                )
                AND
                (
                    @IsPrivileged = 1
                    OR
                    (
                        @IsAllowedUser = 1
                        AND TRY_CONVERT(INT, P.Processed_By) = @LoggedInUserID
                    )
                )
            )

            OR

            -- QC ONLY
            (
                @HasQCFilter = 1
                AND @HasProcessorFilter = 0
                AND EXISTS
                (
                    SELECT 1
                    FROM #QCIds F
                    WHERE F.ID = TRY_CONVERT(INT, P.QC_Createdby)
                )
                AND
                (
                    @IsPrivileged = 1
                    OR
                    (
                        @IsAllowedUser = 1
                        AND TRY_CONVERT(INT, P.QC_Createdby) = @LoggedInUserID
                    )
                )
            )

            OR

            -- BOTH PROCESSOR AND QC
            (
                @HasProcessorFilter = 1
                AND @HasQCFilter = 1
                AND
                (
                    (
                        EXISTS
                        (
                            SELECT 1
                            FROM #ProcessorIds F
                            WHERE F.ID = TRY_CONVERT(INT, P.Processed_By)
                        )
                        AND
                        (
                            @IsPrivileged = 1
                            OR
                            (
                                @IsAllowedUser = 1
                                AND TRY_CONVERT(INT, P.Processed_By) = @LoggedInUserID
                            )
                        )
                    )

                    OR

                    (
                        EXISTS
                        (
                            SELECT 1
                            FROM #QCIds F
                            WHERE F.ID = TRY_CONVERT(INT, P.QC_Createdby)
                        )
                        AND
                        (
                            @IsPrivileged = 1
                            OR
                            (
                                @IsAllowedUser = 1
                                AND TRY_CONVERT(INT, P.QC_Createdby) = @LoggedInUserID
                            )
                        )
                    )
                )
            )
        )

    OPTION (RECOMPILE);

    --------------------------------------------------------------------------
    -- 6. TEMP TABLE INDEX
    --------------------------------------------------------------------------

    CREATE UNIQUE CLUSTERED INDEX IX_FilteredProduction_ProductionID
        ON #FilteredProduction (ProductionID);

    --------------------------------------------------------------------------
    -- 7. UNIFIED CONSOLIDATED REPORT
    --------------------------------------------------------------------------

    SELECT
        --CASE
        --    WHEN P.Client_ID = 6 THEN 'SPLI'
        --    ELSE 'NORMAL'
        --END AS ReportType,

        P.ProductionID AS [Reference ID],

        C.clientname AS Client,

        CONVERT(VARCHAR(10), P.Received_date, 101) AS [Received Date],

        CONVERT(VARCHAR(10), P.Processed_date, 101) AS [Processed Date],

        CASE
            WHEN P.Client_ID = 6 AND NULLIF(LTRIM(RTRIM(P.Task_Type)), '') IS NOT NULL
            THEN SM.Process
            ELSE C1.Process
        END AS Process,

        -- SPLI Task_Type and Normal Sub_Process share this column
        CASE
            WHEN P.Client_ID = 6 AND NULLIF(LTRIM(RTRIM(P.Task_Type)), '') IS NOT NULL
            THEN P.Task_Type
            ELSE C2.Sub_Process
        END AS Subprocess,

        CASE
            WHEN P.Client_ID <> 6 THEN AM.ActivityName
            ELSE NULL
        END AS Activity,

        CASE
            WHEN P.Client_ID = 6 THEN BDM.BDM_Name
            ELSE NULL
        END AS BDM_Name,

        CASE
            WHEN P.Client_ID = 6 THEN Agency.AgencyName
            ELSE NULL
        END AS Agency,

        CASE
            WHEN P.Client_ID = 6 THEN P.Estimated_Payroll
            ELSE NULL
        END AS Estimated_Payroll,

        P.EE_Name AS [Client Name],
        P.Client_Name_Email_Subject AS Reference,
        P.Start_Time AS [Start Time (First Start)],
        P.End_Time AS [End Time (Last End)],
        P.Process_time AS [Total Process Time],
        ISNULL(P.[Count], 0) AS [Production Count],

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

        CASE
            WHEN P.QC_Createdby IS NOT NULL THEN 1
            ELSE 0
        END AS [Audit Count],

        P.Audit_Error AS [Audit Error],
        P.Audit_Error_Count AS [Audit Error Count],
        P.Issue_Description AS [Issue Description],
        P.Audit_Status AS [Audit Status],

        UQC.First_Name + ' ' + UQC.Last_Name AS [Audit Processor Name],
        UQC.Username AS [Audit Processor EmpID],

        -- TOTAL PROCESS TIME + QC TIME (hours can exceed 99)
        CASE
            WHEN T.TotalSeconds / 3600 < 10
            THEN '0' + CAST(T.TotalSeconds / 3600 AS VARCHAR(20))
            ELSE CAST(T.TotalSeconds / 3600 AS VARCHAR(20))
        END
        + ':'
        + RIGHT('00' + CAST((T.TotalSeconds % 3600) / 60 AS VARCHAR(20)), 2)
        + ':'
        + RIGHT('00' + CAST(T.TotalSeconds % 60 AS VARCHAR(20)), 2)
            AS [Total Time],

        ISNULL(P.[Count], 0)
        + CASE WHEN P.QC_Createdby IS NOT NULL THEN 1 ELSE 0 END
            AS [Total Count]

    FROM #FilteredProduction P

    --------------------------------------------------------------------------
    -- 8. MASTER TABLE JOINS
    --------------------------------------------------------------------------

    LEFT JOIN Conn.TBL_CLIENT_COMPILED C1
        ON C1.CompiledID = TRY_CONVERT(INT, P.Process)

    LEFT JOIN Conn.TBL_CLIENT_COMPILED C2
        ON C2.CompiledID = TRY_CONVERT(INT, P.SubProcess)

    LEFT JOIN Conn.TBL_Activity_Master AM
        ON AM.ActivityId = TRY_CONVERT(INT, P.Activity_ID)

    LEFT JOIN Conn.TBL_CLIENT_DETAILS_LIST C
        ON C.ClientId = P.Client_ID

    LEFT JOIN Conn.TBL_USERS_MASTERS U
        ON U.User_ID = TRY_CONVERT(INT, P.Processed_By)

    LEFT JOIN Conn.TBL_USERS_MASTERS UQC
        ON UQC.User_ID = TRY_CONVERT(INT, P.QC_Createdby)

    LEFT JOIN Conn.tbl_PRS_BDM BDM
        ON BDM.BDM_ID = TRY_CONVERT(INT, P.BDM)

    LEFT JOIN Conn.tbl_PRS_Agency Agency
        ON Agency.AgencyID = TRY_CONVERT(INT, P.Agency)

    -- SPLI Process (TOP 1 avoids duplicate report rows)
    OUTER APPLY
    (
        SELECT TOP (1) M.Process
        FROM #SPLIProcessMap M
        WHERE P.Client_ID = 6
          AND M.Sub_Process = LTRIM(RTRIM(P.Task_Type))
        ORDER BY
            CASE WHEN M.ProcessCompiledID IN (SELECT ID FROM #ProcessIds)
                 THEN 0 ELSE 1 END,
            M.ProcessCompiledID
    ) SM

    --------------------------------------------------------------------------
    -- 9. DURATION CALCULATION (accepts HH:MM or HH:MM:SS)
    --------------------------------------------------------------------------

    CROSS APPLY
    (
        SELECT
            CASE
                WHEN LEN(P.Process_time)
                   - LEN(REPLACE(P.Process_time, ':', '')) = 1
                THEN
                    ISNULL(TRY_CONVERT(INT, PARSENAME(REPLACE(P.Process_time, ':', '.'), 2)), 0) * 3600
                  + ISNULL(TRY_CONVERT(INT, PARSENAME(REPLACE(P.Process_time, ':', '.'), 1)), 0) * 60
                ELSE
                    ISNULL(TRY_CONVERT(INT, PARSENAME(REPLACE(P.Process_time, ':', '.'), 3)), 0) * 3600
                  + ISNULL(TRY_CONVERT(INT, PARSENAME(REPLACE(P.Process_time, ':', '.'), 2)), 0) * 60
                  + ISNULL(TRY_CONVERT(INT, PARSENAME(REPLACE(P.Process_time, ':', '.'), 1)), 0)
            END

            +

            CASE
                WHEN LEN(P.QC_Time)
                   - LEN(REPLACE(P.QC_Time, ':', '')) = 1
                THEN
                    ISNULL(TRY_CONVERT(INT, PARSENAME(REPLACE(P.QC_Time, ':', '.'), 2)), 0) * 3600
                  + ISNULL(TRY_CONVERT(INT, PARSENAME(REPLACE(P.QC_Time, ':', '.'), 1)), 0) * 60
                ELSE
                    ISNULL(TRY_CONVERT(INT, PARSENAME(REPLACE(P.QC_Time, ':', '.'), 3)), 0) * 3600
                  + ISNULL(TRY_CONVERT(INT, PARSENAME(REPLACE(P.QC_Time, ':', '.'), 2)), 0) * 60
                  + ISNULL(TRY_CONVERT(INT, PARSENAME(REPLACE(P.QC_Time, ':', '.'), 1)), 0)
            END AS TotalSeconds
    ) T

    --------------------------------------------------------------------------
    -- 10. FINAL SORT
    --------------------------------------------------------------------------

    ORDER BY
        P.Processed_date ASC

    OPTION (RECOMPILE);

END;