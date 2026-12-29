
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

    DECLARE @EffectiveHours DECIMAL(10,2);
    DECLARE @AllProcessors BIT =
        CASE WHEN NULLIF(@ProcessorID, '') IS NULL OR @ProcessorID = '0'
             THEN 1 ELSE 0 END;

    /* 1. Effective hours (same rule as before) */
    SELECT @EffectiveHours =
        COUNT(DISTINCT CONVERT(DATE, Processed_date)) * 7.0
    FROM Conn.TBL_PRODUCTION
    WHERE Processed_date >= @FromDate
      AND Processed_date < DATEADD(DAY, 1, @ToDate)
    OPTION (RECOMPILE);

    /* 2. Processor filter */
    CREATE TABLE #ProcessorIds (EmployeeID INT PRIMARY KEY);

    IF @AllProcessors = 0
        INSERT INTO #ProcessorIds (EmployeeID)
        SELECT DISTINCT TRY_CAST(Value AS INT)
        FROM Conn.SplitString_New(@ProcessorID, ',')
        WHERE TRY_CAST(Value AS INT) IS NOT NULL;

 /* 3. Read production ONCE, filter by processor, aggregate early */
    SELECT
        V.EmployeeID,
        P.Client_ID,
        K.TaskType,
        K.Process,
        K.SubProcess,
        SUM(V.ProductionMinutes) AS ProductionMinutes,
        SUM(V.AuditMinutes)      AS AuditMinutes,
        SUM(V.InternalMinutes)   AS InternalMinutes,
        SUM(V.BreakMinutes)      AS BreakMinutes
    INTO #Utilization
    FROM Conn.TBL_PRODUCTION P
    CROSS APPLY
    (   /* Client 6 with Task_Type: group by Task_Type, not by IDs */
        SELECT CASE WHEN P.Client_ID = 6
                    THEN NULLIF(LTRIM(RTRIM(P.Task_Type)), '')
               END AS TaskType
    ) T
    CROSS APPLY
    (
        SELECT T.TaskType,
               CASE WHEN T.TaskType IS NULL THEN P.Process END    AS Process,
               CASE WHEN T.TaskType IS NULL THEN P.SubProcess END AS SubProcess
    ) K
    CROSS APPLY
    (
        VALUES
        (   /* Production / internal / break: Processed_By */
            TRY_CONVERT(INT, P.Processed_By),
            CASE WHEN P.Client_ID = 86 THEN 0
                 WHEN P.Client_ID = 6
                      AND (P.Process_time IS NULL
                           OR P.Process_time = '00:00:00') THEN 0
                 ELSE ISNULL(P.Process_Min_Decimal, 0) END,
            CAST(0 AS DECIMAL(18,6)),
            CASE WHEN P.Client_ID = 86
                  AND P.Activity_ID NOT IN (4155, 4156, 4158, 4653)
                 THEN ISNULL(P.Process_Min_Decimal, 0) ELSE 0 END,
            CASE WHEN P.Client_ID = 86
                  AND P.Activity_ID IN (4155, 4156, 4158, 4653)
                 THEN ISNULL(P.Process_Min_Decimal, 0) ELSE 0 END
        ),
        (   /* Audit: QC_Createdby */
            TRY_CONVERT(INT, P.QC_Createdby),
            0,
            CASE WHEN P.Client_ID <> 86 AND ISDATE(P.QC_Time) = 1
                 THEN DATEDIFF(SECOND, CAST('00:00:00' AS TIME),
                               CAST(P.QC_Time AS TIME)) / 60.0
                 ELSE 0 END,
            0,
            0
        )
    ) V (EmployeeID, ProductionMinutes, AuditMinutes,
         InternalMinutes, BreakMinutes)
    WHERE P.Active = 1
      AND P.Processed_date >= @FromDate
      AND P.Processed_date < DATEADD(DAY, 1, @ToDate)
      AND V.EmployeeID IS NOT NULL
      AND (@AllProcessors = 1
           OR V.EmployeeID IN (SELECT EmployeeID FROM #ProcessorIds))
    GROUP BY V.EmployeeID, P.Client_ID, K.TaskType, K.Process, K.SubProcess
    OPTION (RECOMPILE);

    /* 4. Final report */
    SELECT
        UM.Username                          AS [Processor Employee ID],
        UM.First_Name + ' ' + UM.Last_Name   AS [Processor Name],
        CDL.ClientName                       AS [Client Name],
        ISNULL(CC1.Process, M.Process)       AS [Process Name],
        ISNULL(U.TaskType, CC2.Sub_Process)  AS [Subprocess Name],
        @EffectiveHours                      AS [Effective Hours],
        CAST(ROUND(SUM(U.ProductionMinutes) / 60.0, 2) AS DECIMAL(10,2)) AS [Production Hours],
        CAST(ROUND(SUM(U.AuditMinutes)      / 60.0, 2) AS DECIMAL(10,2)) AS [Audit Hours],
        CAST(ROUND(SUM(U.InternalMinutes)   / 60.0, 2) AS DECIMAL(10,2)) AS [Internal Hours],
        CAST(ROUND(SUM(U.BreakMinutes)      / 60.0, 2) AS DECIMAL(10,2)) AS [Break Hours],
        CAST(ROUND((SUM(U.ProductionMinutes) + SUM(U.InternalMinutes)
                    + SUM(U.AuditMinutes)) / 60.0
                   / NULLIF(@EffectiveHours, 0) * 100, 2) AS DECIMAL(10,2)) AS [Utilization]
    FROM #Utilization U
    INNER JOIN Conn.TBL_CLIENT_DETAILS_LIST CDL
        ON U.Client_ID = CDL.ClientId AND CDL.Active = 1
    INNER JOIN Conn.TBL_USERS_MASTERS UM
        ON U.EmployeeID = UM.User_ID
    LEFT JOIN Conn.TBL_CLIENT_COMPILED CC1
        ON U.Process = CC1.CompiledID AND CC1.Active = 1
    LEFT JOIN Conn.TBL_CLIENT_COMPILED CC2
        ON U.SubProcess = CC2.CompiledID AND CC2.Active = 1
    OUTER APPLY
    (   /* Parent process name for a Client 6 Task_Type */
        SELECT TOP (1) R.Process
        FROM Conn.TBL_CLIENT_COMPILED S
        INNER JOIN Conn.TBL_CLIENT_COMPILED R
            ON R.PSID = S.ParentID
        WHERE R.ClientID = 6
          AND R.Active = 1
          AND ISNULL(R.PSID, '') <> ''
          AND ISNULL(R.Process, '') <> ''
          AND LTRIM(RTRIM(S.Sub_Process)) = U.TaskType
        ORDER BY R.CompiledID
    ) M
    WHERE U.TaskType IS NOT NULL
       OR (CC1.CompiledID IS NOT NULL AND CC2.CompiledID IS NOT NULL)
    GROUP BY
        U.Client_ID, CDL.ClientName, U.TaskType, M.Process,
        U.Process, CC1.Process, U.SubProcess, CC2.Sub_Process,
        UM.User_ID, UM.First_Name, UM.Last_Name, UM.Username
    ORDER BY UM.First_Name;
END;