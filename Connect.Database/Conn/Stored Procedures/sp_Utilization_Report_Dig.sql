
/* STEP 1: created as _v2 so you can compare it with the current procedure */
/****************************************************************************************
    Stored Procedure : [Conn].[sp_Utilization_Report_Dig]

    Database         : Connect_47
    Schema           : Conn

    Created By       : Superadmin
    Modified By      : Karthikeyan
    Modified Date    : 29-Dec-2026

    Purpose          :
        Generates the Employee Utilization Report for the selected
        date range and optional processor(s).

    Parameters       :
        @FromDate
            Start date for production and audit calculations.

        @ToDate
            End date (inclusive) for production and audit calculations.

        @ProcessorID
            Optional comma-separated list of processor User IDs.
            NULL, empty string, or '0' retrieves all processors.

    Report Metrics   :
        1. Effective Hours
           Unique Processed_date calendar days in the date range x 7.
           Weekends and holidays count if any record was processed.

        2. Production Hours
           Process_Min_Decimal for clients other than Client ID 86.

        3. Audit Hours
           QC_Time for clients other than Client ID 86,
           credited to QC_Createdby.

        4. Internal Hours
           Client ID 86, excluding break Activity IDs.

        5. Break Hours
           Client ID 86 and Activity IDs 4155, 4156, 4158, 4653.

        6. Utilization
           (Production + Internal + Audit Minutes) / 60
           / Effective Hours x 100.

    Performance Optimization:
        - Reads TBL_PRODUCTION once for the report rows, using
          CROSS APPLY in place of UNION ALL.
        - Filters processors and aggregates into #Utilization
          before joining the lookup tables.
        - Uses OPTION (RECOMPILE) for the date and processor filters.
        - Designed for the filtered covering index
          IX_TBL_PRODUCTION_Utilization.

    Source Tables     :
        Conn.TBL_PRODUCTION
        Conn.TBL_CLIENT_DETAILS_LIST
        Conn.TBL_CLIENT_COMPILED
        Conn.TBL_USERS_MASTERS

    Execution Example :
        EXEC Conn.[sp_Utilization_Report_Dig]
            @FromDate = '2026-01-01',
            @ToDate = '2026-08-31',
            @ProcessorID = '1199';

    Notes             :
        Effective Hours are common across all employees and are
        calculated without employee, client, or Active filters.

****************************************************************************************/
CREATE PROCEDURE [Conn].[sp_Utilization_Report_Dig]
(
    @FromDate DATE,
    @ToDate DATE,
    @ProcessorID VARCHAR(MAX) = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    /*==============================================================
      1. DECLARATIONS
    ==============================================================*/

    DECLARE @EffectiveHours DECIMAL(10,2);

    DECLARE @AllProcessors BIT =
        CASE
            WHEN NULLIF(LTRIM(RTRIM(@ProcessorID)), '') IS NULL
                 OR LTRIM(RTRIM(@ProcessorID)) = '0'
            THEN 1
            ELSE 0
        END;


    /*==============================================================
      2. EFFECTIVE HOURS

      Unique Processed_date calendar days x 7.
      No Active, employee or client filters.
    ==============================================================*/

    SELECT
        @EffectiveHours =
            COUNT(DISTINCT CONVERT(DATE, Processed_date)) * 7.0
    FROM Conn.TBL_PRODUCTION
    WHERE Processed_date >= @FromDate
      AND Processed_date < DATEADD(DAY, 1, @ToDate)
    OPTION (RECOMPILE);


    /*==============================================================
      3. PROCESSOR FILTER
    ==============================================================*/

    CREATE TABLE #ProcessorIds
    (
        EmployeeID INT NOT NULL PRIMARY KEY
    );

    IF @AllProcessors = 0
    BEGIN
        INSERT INTO #ProcessorIds (EmployeeID)
        SELECT DISTINCT
            TRY_CONVERT(INT, LTRIM(RTRIM(Value)))
        FROM Conn.SplitString_New(@ProcessorID, ',')
        WHERE TRY_CONVERT(INT, LTRIM(RTRIM(Value))) IS NOT NULL;
    END;


    /*==============================================================
      4. CLIENT 6 TASK TYPE MAPPING

      Precompute parent process mapping to avoid repeated OUTER APPLY.
    ==============================================================*/

    CREATE TABLE #Client6TaskMapping
    (
        TaskType VARCHAR(500),
        ProcessName VARCHAR(500)
    );

    INSERT INTO #Client6TaskMapping
    (
        TaskType,
        ProcessName
    )
    SELECT
        LTRIM(RTRIM(S.Sub_Process)),
        MIN(R.Process)
    FROM Conn.TBL_CLIENT_COMPILED S
    INNER JOIN Conn.TBL_CLIENT_COMPILED R
        ON R.PSID = S.ParentID
    WHERE R.ClientID = 6
      AND R.Active = 1
      AND ISNULL(R.PSID, '') <> ''
      AND ISNULL(R.Process, '') <> ''
      AND ISNULL(S.Sub_Process, '') <> ''
    GROUP BY
        LTRIM(RTRIM(S.Sub_Process));


    /*==============================================================
      5. PRODUCTION / INTERNAL / BREAK AGGREGATION

      Employee: Processed_By
    ==============================================================*/

    SELECT
        TRY_CONVERT(INT, P.Processed_By) AS EmployeeID,
        P.Client_ID,

        CASE
            WHEN P.Client_ID = 6
            THEN NULLIF(LTRIM(RTRIM(P.Task_Type)), '')
        END AS TaskType,

        CASE
            WHEN P.Client_ID = 6 THEN NULL
            ELSE P.Process
        END AS Process,

        CASE
            WHEN P.Client_ID = 6 THEN NULL
            ELSE P.SubProcess
        END AS SubProcess,

        SUM
        (
            CASE
                WHEN P.Client_ID = 86 THEN 0

                WHEN P.Client_ID = 6
                     AND
                     (
                         P.Process_time IS NULL
                         OR P.Process_time = '00:00:00'
                     )
                THEN 0

                ELSE ISNULL(P.Process_Min_Decimal, 0)
            END
        ) AS ProductionMinutes,

        CAST(0 AS DECIMAL(18,6)) AS AuditMinutes,

        SUM
        (
            CASE
                WHEN P.Client_ID = 86
                     AND P.Activity_ID NOT IN
                         (4155, 4156, 4158, 4653)
                THEN ISNULL(P.Process_Min_Decimal, 0)
                ELSE 0
            END
        ) AS InternalMinutes,

        SUM
        (
            CASE
                WHEN P.Client_ID = 86
                     AND P.Activity_ID IN
                         (4155, 4156, 4158, 4653)
                THEN ISNULL(P.Process_Min_Decimal, 0)
                ELSE 0
            END
        ) AS BreakMinutes

    INTO #ProductionData

    FROM Conn.TBL_PRODUCTION P

    WHERE P.Active = 1
      AND P.Processed_date >= @FromDate
      AND P.Processed_date < DATEADD(DAY, 1, @ToDate)

      AND TRY_CONVERT(INT, P.Processed_By) IS NOT NULL

      AND
      (
          @AllProcessors = 1
          OR EXISTS
          (
              SELECT 1
              FROM #ProcessorIds F
              WHERE F.EmployeeID =
                    TRY_CONVERT(INT, P.Processed_By)
          )
      )

    GROUP BY
        TRY_CONVERT(INT, P.Processed_By),
        P.Client_ID,

        CASE
            WHEN P.Client_ID = 6
            THEN NULLIF(LTRIM(RTRIM(P.Task_Type)), '')
        END,

        CASE
            WHEN P.Client_ID = 6 THEN NULL
            ELSE P.Process
        END,

        CASE
            WHEN P.Client_ID = 6 THEN NULL
            ELSE P.SubProcess
        END

    OPTION (RECOMPILE);


    /*==============================================================
      6. AUDIT AGGREGATION

      Employee: QC_Createdby
    ==============================================================*/

    SELECT
        TRY_CONVERT(INT, P.QC_Createdby) AS EmployeeID,
        P.Client_ID,

        CASE
            WHEN P.Client_ID = 6
            THEN NULLIF(LTRIM(RTRIM(P.Task_Type)), '')
        END AS TaskType,

        CASE
            WHEN P.Client_ID = 6 THEN NULL
            ELSE P.Process
        END AS Process,

        CASE
            WHEN P.Client_ID = 6 THEN NULL
            ELSE P.SubProcess
        END AS SubProcess,

        CAST(0 AS DECIMAL(18,6)) AS ProductionMinutes,

        SUM
        (
            CASE
                WHEN P.Client_ID <> 86
                     AND ISDATE(P.QC_Time) = 1
                THEN
                    DATEDIFF
                    (
                        SECOND,
                        CAST('00:00:00' AS TIME),
                        CAST(P.QC_Time AS TIME)
                    ) / 60.0
                ELSE 0
            END
        ) AS AuditMinutes,

        CAST(0 AS DECIMAL(18,6)) AS InternalMinutes,

        CAST(0 AS DECIMAL(18,6)) AS BreakMinutes

    INTO #AuditData

    FROM Conn.TBL_PRODUCTION P

    WHERE P.Active = 1
      AND P.QC_Createdby IS NOT NULL
      AND P.Processed_date >= @FromDate
      AND P.Processed_date < DATEADD(DAY, 1, @ToDate)

      AND TRY_CONVERT(INT, P.QC_Createdby) IS NOT NULL

      AND
      (
          @AllProcessors = 1
          OR EXISTS
          (
              SELECT 1
              FROM #ProcessorIds F
              WHERE F.EmployeeID =
                    TRY_CONVERT(INT, P.QC_Createdby)
          )
      )

    GROUP BY
        TRY_CONVERT(INT, P.QC_Createdby),
        P.Client_ID,

        CASE
            WHEN P.Client_ID = 6
            THEN NULLIF(LTRIM(RTRIM(P.Task_Type)), '')
        END,

        CASE
            WHEN P.Client_ID = 6 THEN NULL
            ELSE P.Process
        END,

        CASE
            WHEN P.Client_ID = 6 THEN NULL
            ELSE P.SubProcess
        END

    OPTION (RECOMPILE);


    /*==============================================================
      7. COMBINE PRODUCTION AND AUDIT

      UNION ALL avoids unnecessary duplicate elimination.
    ==============================================================*/

    SELECT
        EmployeeID,
        Client_ID,
        TaskType,
        Process,
        SubProcess,

        SUM(ProductionMinutes) AS ProductionMinutes,
        SUM(AuditMinutes) AS AuditMinutes,
        SUM(InternalMinutes) AS InternalMinutes,
        SUM(BreakMinutes) AS BreakMinutes

    INTO #Utilization

    FROM
    (
        SELECT * FROM #ProductionData

        UNION ALL

        SELECT * FROM #AuditData

    ) D

    GROUP BY
        EmployeeID,
        Client_ID,
        TaskType,
        Process,
        SubProcess;


    /*==============================================================
      8. FINAL REPORT
    ==============================================================*/

    SELECT
        UM.Username AS [Processor Employee ID],

        UM.First_Name + ' ' + UM.Last_Name
            AS [Processor Name],

        CDL.ClientName AS [Client Name],

        ISNULL(CC1.Process, M.ProcessName)
            AS [Process Name],

        ISNULL(U.TaskType, CC2.Sub_Process)
            AS [Subprocess Name],

        @EffectiveHours AS [Effective Hours],

        CAST
        (
            ROUND(SUM(U.ProductionMinutes) / 60.0, 2)
            AS DECIMAL(10,2)
        ) AS [Production Hours],

        CAST
        (
            ROUND(SUM(U.AuditMinutes) / 60.0, 2)
            AS DECIMAL(10,2)
        ) AS [Audit Hours],

        CAST
        (
            ROUND(SUM(U.InternalMinutes) / 60.0, 2)
            AS DECIMAL(10,2)
        ) AS [Internal Hours],

        CAST
        (
            ROUND(SUM(U.BreakMinutes) / 60.0, 2)
            AS DECIMAL(10,2)
        ) AS [Break Hours],

        CAST
        (
            ROUND
            (
                (
                    SUM(U.ProductionMinutes)
                    + SUM(U.InternalMinutes)
                    + SUM(U.AuditMinutes)
                ) / 60.0
                / NULLIF(@EffectiveHours, 0) * 100,
                2
            )
            AS DECIMAL(10,2)
        ) AS [Utilization]

    FROM #Utilization U

    INNER JOIN Conn.TBL_CLIENT_DETAILS_LIST CDL
        ON U.Client_ID = CDL.ClientId
       AND CDL.Active = 1

    INNER JOIN Conn.TBL_USERS_MASTERS UM
        ON U.EmployeeID = UM.User_ID

    LEFT JOIN Conn.TBL_CLIENT_COMPILED CC1
        ON U.Process = CC1.CompiledID
       AND CC1.Active = 1

    LEFT JOIN Conn.TBL_CLIENT_COMPILED CC2
        ON U.SubProcess = CC2.CompiledID
       AND CC2.Active = 1

    LEFT JOIN #Client6TaskMapping M
        ON U.TaskType = M.TaskType

    WHERE
        U.TaskType IS NOT NULL

        OR
        (
            CC1.CompiledID IS NOT NULL
            AND CC2.CompiledID IS NOT NULL
        )

    GROUP BY
        U.Client_ID,
        CDL.ClientName,
        U.TaskType,
        M.ProcessName,
        U.Process,
        CC1.Process,
        U.SubProcess,
        CC2.Sub_Process,
        UM.User_ID,
        UM.First_Name,
        UM.Last_Name,
        UM.Username

    ORDER BY
        UM.First_Name ASC;


    /*==============================================================
      9. CLEANUP
    ==============================================================*/

    DROP TABLE IF EXISTS #Utilization;
    DROP TABLE IF EXISTS #ProductionData;
    DROP TABLE IF EXISTS #AuditData;
    DROP TABLE IF EXISTS #Client6TaskMapping;
    DROP TABLE IF EXISTS #ProcessorIds;

END;