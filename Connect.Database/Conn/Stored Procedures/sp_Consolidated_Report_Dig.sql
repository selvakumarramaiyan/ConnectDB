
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
        CASE WHEN @RoleID IN (500, 504, 505)
             THEN 1 ELSE 0 END;

    DECLARE @HasClientFilter BIT =
        CASE WHEN NULLIF(LTRIM(RTRIM(@ClientID)), '') IS NULL
                   OR LTRIM(RTRIM(@ClientID)) = '0'
             THEN 0 ELSE 1 END;

    DECLARE @HasProcessFilter BIT =
        CASE WHEN NULLIF(LTRIM(RTRIM(@ProcessID)), '') IS NULL
                   OR LTRIM(RTRIM(@ProcessID)) = '0'
             THEN 0 ELSE 1 END;

    DECLARE @HasSubProcessFilter BIT =
        CASE WHEN NULLIF(LTRIM(RTRIM(@SubProcessID)), '') IS NULL
                   OR LTRIM(RTRIM(@SubProcessID)) = '0'
             THEN 0 ELSE 1 END;

    DECLARE @HasProcessorFilter BIT =
        CASE WHEN NULLIF(LTRIM(RTRIM(@ProcessorID)), '') IS NULL
                   OR LTRIM(RTRIM(@ProcessorID)) = '0'
             THEN 0 ELSE 1 END;

    DECLARE @HasQCFilter BIT =
        CASE WHEN NULLIF(LTRIM(RTRIM(@QCBy)), '') IS NULL
                   OR LTRIM(RTRIM(@QCBy)) = '0'
             THEN 0 ELSE 1 END;

    --------------------------------------------------------------------------
    -- 2. CSV FILTER TABLES
    --------------------------------------------------------------------------

    CREATE TABLE #ClientIds
    (
        ID INT NOT NULL PRIMARY KEY
    );

    CREATE TABLE #ProcessIds
    (
        ID INT NOT NULL PRIMARY KEY
    );

    CREATE TABLE #SubProcessIds
    (
        ID INT NOT NULL PRIMARY KEY
    );

    CREATE TABLE #ProcessorIds
    (
        ID INT NOT NULL PRIMARY KEY
    );

    CREATE TABLE #QCIds
    (
        ID INT NOT NULL PRIMARY KEY
    );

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
    -- 3. USER AUTHORIZATION
    --------------------------------------------------------------------------

    DECLARE @IsAllowedUser BIT = 1;

    IF @IsPrivileged = 0
    BEGIN
        SET @IsAllowedUser =
            CASE WHEN EXISTS
            (
                SELECT 1
                FROM Conn.TBL_USERS_MASTERS
                WHERE User_ID = @LoggedInUserID
                  AND Active = 1
            )
            THEN 1 ELSE 0 END;
    END;

    --------------------------------------------------------------------------
    -- 4. FILTER PRODUCTION RECORDS FIRST
    --------------------------------------------------------------------------

    SELECT
        P.ProductionID,
        P.Client_ID,
        P.Received_date,
        P.Processed_date,
        P.Process,
        P.SubProcess,
        P.Activity_ID,
        P.EE_Name,
        P.Client_Name_Email_Subject,
        P.Start_Time,
        P.End_Time,
        P.Process_time,
        P.[Count],
        P.Process_Comments,
        P.[Status],
        P.Processed_By,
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

        AND P.Process_time IS NOT NULL
        AND P.Process_time <> '00:00:00'

        AND P.Processed_date >= @FromDate
        AND P.Processed_date < DATEADD(DAY, 1, @ToDate)

        ----------------------------------------------------------------------
        -- CLIENT
        ----------------------------------------------------------------------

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

        ----------------------------------------------------------------------
        -- PROCESS
        ----------------------------------------------------------------------

        AND
        (
            @HasProcessFilter = 0
            OR EXISTS
            (
                SELECT 1
                FROM #ProcessIds F
                WHERE F.ID = TRY_CONVERT(INT, P.Process)
            )
        )

        ----------------------------------------------------------------------
        -- SUBPROCESS
        ----------------------------------------------------------------------

        AND
        (
            @HasSubProcessFilter = 0
            OR EXISTS
            (
                SELECT 1
                FROM #SubProcessIds F
                WHERE F.ID = TRY_CONVERT(INT, P.SubProcess)
            )
        )

        ----------------------------------------------------------------------
        -- PROCESSOR / QC / AUTHORIZATION
        ----------------------------------------------------------------------

        AND
        (
            --------------------------------------------------------------
            -- Neither processor nor QC filter
            --------------------------------------------------------------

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
                            TRY_CONVERT(INT, P.Processed_By)
                                = @LoggedInUserID

                            OR

                            TRY_CONVERT(INT, P.QC_Createdby)
                                = @LoggedInUserID
                        )
                    )
                )
            )

            OR

            --------------------------------------------------------------
            -- Processor only
            --------------------------------------------------------------

            (
                @HasProcessorFilter = 1
                AND @HasQCFilter = 0

                AND EXISTS
                (
                    SELECT 1
                    FROM #ProcessorIds F
                    WHERE F.ID =
                        TRY_CONVERT(INT, P.Processed_By)
                )

                AND
                (
                    @IsPrivileged = 1

                    OR
                    (
                        @IsAllowedUser = 1

                        AND TRY_CONVERT(INT, P.Processed_By)
                            = @LoggedInUserID
                    )
                )
            )

            OR

            --------------------------------------------------------------
            -- QC only
            --------------------------------------------------------------

            (
                @HasQCFilter = 1
                AND @HasProcessorFilter = 0

                AND EXISTS
                (
                    SELECT 1
                    FROM #QCIds F
                    WHERE F.ID =
                        TRY_CONVERT(INT, P.QC_Createdby)
                )

                AND
                (
                    @IsPrivileged = 1

                    OR
                    (
                        @IsAllowedUser = 1

                        AND TRY_CONVERT(INT, P.QC_Createdby)
                            = @LoggedInUserID
                    )
                )
            )

            OR

            --------------------------------------------------------------
            -- Both processor and QC
            --------------------------------------------------------------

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
                            WHERE F.ID =
                                TRY_CONVERT(INT, P.Processed_By)
                        )

                        AND
                        (
                            @IsPrivileged = 1

                            OR
                            (
                                @IsAllowedUser = 1

                                AND TRY_CONVERT(INT, P.Processed_By)
                                    = @LoggedInUserID
                            )
                        )
                    )

                    OR

                    (
                        EXISTS
                        (
                            SELECT 1
                            FROM #QCIds F
                            WHERE F.ID =
                                TRY_CONVERT(INT, P.QC_Createdby)
                        )

                        AND
                        (
                            @IsPrivileged = 1

                            OR
                            (
                                @IsAllowedUser = 1

                                AND TRY_CONVERT(INT, P.QC_Createdby)
                                    = @LoggedInUserID
                            )
                        )
                    )
                )
            )
        )
    OPTION (RECOMPILE);

    --------------------------------------------------------------------------
    -- 5. TEMP TABLE INDEX
    --------------------------------------------------------------------------

    CREATE UNIQUE CLUSTERED INDEX IX_FilteredProduction_ProductionID
        ON #FilteredProduction (ProductionID);

    --------------------------------------------------------------------------
    -- 6. CALCULATE DURATION AND RETURN REPORT
    --------------------------------------------------------------------------

    SELECT
        P.ProductionID AS [Reference ID],

        C.clientname AS Client,

        CONVERT(VARCHAR(10), P.Received_date, 101)
            AS [Received Date],

        CONVERT(VARCHAR(10), P.Processed_date, 101)
            AS [Processed Date],

        C1.Process,

        C2.Sub_Process AS Subprocess,

        AM.ActivityName AS Activity,

        P.EE_Name AS [Client Name],

        P.Client_Name_Email_Subject AS Reference,

        P.Start_Time AS [Start Time (First Start)],

        P.End_Time AS [End Time (Last End)],

        P.Process_time AS [Total Process Time],

        P.[Count] AS [Production Count],

        LTRIM(RTRIM(
            REPLACE(
                REPLACE(P.Process_Comments, CHAR(13), ' '),
                CHAR(10), ' '
            )
        )) AS [Process Comments],

        P.[Status] AS [Production Status],

        U.First_Name + ' ' + U.Last_Name
            AS [Processor Name],

        U.Username AS [Processor EmpID],

        CAST(P.QC_Createddate AS DATE)
            AS [Audited Date],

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

        UQC.First_Name + ' ' + UQC.Last_Name
            AS [Audit Processor Name],

        UQC.Username AS [Audit Processor EmpID],

        ----------------------------------------------------------------------
        -- PROCESS TIME + QC TIME
        ----------------------------------------------------------------------

        RIGHT(
            '00' + CAST(T.TotalSeconds / 3600 AS VARCHAR(20)),
            2
        )
        + ':'
        + RIGHT(
            '00' + CAST((T.TotalSeconds % 3600) / 60 AS VARCHAR(20)),
            2
        )
        + ':'
        + RIGHT(
            '00' + CAST(T.TotalSeconds % 60 AS VARCHAR(20)),
            2
        ) AS [Total Time],

        (
            ISNULL(P.[Count], 0)
            +
            CASE
                WHEN P.QC_Createdby IS NOT NULL THEN 1
                ELSE 0
            END
        ) AS [Total Count]

    FROM #FilteredProduction P

    --------------------------------------------------------------------------
    -- MASTER TABLE JOINS
    --------------------------------------------------------------------------

    LEFT JOIN Conn.TBL_CLIENT_COMPILED C1
        ON C1.CompiledID =
            TRY_CONVERT(INT, P.Process)

    LEFT JOIN Conn.TBL_CLIENT_COMPILED C2
        ON C2.CompiledID =
            TRY_CONVERT(INT, P.SubProcess)

    LEFT JOIN Conn.TBL_Activity_Master AM
        ON AM.ActivityId =
            TRY_CONVERT(INT, P.Activity_ID)

    LEFT JOIN Conn.TBL_CLIENT_DETAILS_LIST C
        ON C.ClientId = P.Client_ID

    LEFT JOIN Conn.TBL_USERS_MASTERS U
        ON U.User_ID =
            TRY_CONVERT(INT, P.Processed_By)

    LEFT JOIN Conn.TBL_USERS_MASTERS UQC
        ON UQC.User_ID =
            TRY_CONVERT(INT, P.QC_Createdby)

    --------------------------------------------------------------------------
    -- DURATION CALCULATION
    --------------------------------------------------------------------------

    CROSS APPLY
    (
        SELECT
            ------------------------------------------------------------------
            -- PROCESS TIME
            ------------------------------------------------------------------

            CASE
                WHEN LEN(P.Process_time)
                   - LEN(REPLACE(P.Process_time, ':', '')) = 1

                THEN
                    ISNULL(
                        TRY_CONVERT(
                            INT,
                            PARSENAME(
                                REPLACE(P.Process_time, ':', '.'),
                                2
                            )
                        ), 0
                    ) * 3600

                    +

                    ISNULL(
                        TRY_CONVERT(
                            INT,
                            PARSENAME(
                                REPLACE(P.Process_time, ':', '.'),
                                1
                            )
                        ), 0
                    ) * 60

                ELSE
                    ISNULL(
                        TRY_CONVERT(
                            INT,
                            PARSENAME(
                                REPLACE(P.Process_time, ':', '.'),
                                3
                            )
                        ), 0
                    ) * 3600

                    +

                    ISNULL(
                        TRY_CONVERT(
                            INT,
                            PARSENAME(
                                REPLACE(P.Process_time, ':', '.'),
                                2
                            )
                        ), 0
                    ) * 60

                    +

                    ISNULL(
                        TRY_CONVERT(
                            INT,
                            PARSENAME(
                                REPLACE(P.Process_time, ':', '.'),
                                1
                            )
                        ), 0
                    )
            END

            +

            ------------------------------------------------------------------
            -- QC TIME
            ------------------------------------------------------------------

            CASE
                WHEN LEN(P.QC_Time)
                   - LEN(REPLACE(P.QC_Time, ':', '')) = 1

                THEN
                    ISNULL(
                        TRY_CONVERT(
                            INT,
                            PARSENAME(
                                REPLACE(P.QC_Time, ':', '.'),
                                2
                            )
                        ), 0
                    ) * 3600

                    +

                    ISNULL(
                        TRY_CONVERT(
                            INT,
                            PARSENAME(
                                REPLACE(P.QC_Time, ':', '.'),
                                1
                            )
                        ), 0
                    ) * 60

                ELSE
                    ISNULL(
                        TRY_CONVERT(
                            INT,
                            PARSENAME(
                                REPLACE(P.QC_Time, ':', '.'),
                                3
                            )
                        ), 0
                    ) * 3600

                    +

                    ISNULL(
                        TRY_CONVERT(
                            INT,
                            PARSENAME(
                                REPLACE(P.QC_Time, ':', '.'),
                                2
                            )
                        ), 0
                    ) * 60

                    +

                    ISNULL(
                        TRY_CONVERT(
                            INT,
                            PARSENAME(
                                REPLACE(P.QC_Time, ':', '.'),
                                1
                            )
                        ), 0
                    )
            END AS TotalSeconds
    ) T

    --------------------------------------------------------------------------
    -- 7. FINAL SORT
    --------------------------------------------------------------------------

    ORDER BY
        P.Processed_date ASC

    OPTION (RECOMPILE);

END;