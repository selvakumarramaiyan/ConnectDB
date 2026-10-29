CREATE PROCEDURE SP_Utilization_Report
(
    @FromDate DATE,
    @ToDate DATE,
    @ProcessorID VARCHAR(MAX) = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    /* =========================================================
       Calculate unique working dates using only the date range.

       No employee, client, process, subprocess, Active status,
       or other conditions are checked.
    ========================================================= */
    DECLARE @UniqueProcessedDays INT;
    DECLARE @EffectiveHours DECIMAL(10,2);

    SELECT
        @UniqueProcessedDays = COUNT(DISTINCT CONVERT(DATE, Processed_date))
    FROM TBL_PRODUCTION
    WHERE Processed_date >= @FromDate
      AND Processed_date < DATEADD(DAY, 1, @ToDate);

    SET @EffectiveHours = ISNULL(@UniqueProcessedDays, 0) * 7.0;


    ;WITH UtilizationData AS
    (
        /* =====================================================
           1. PRODUCTION / INTERNAL / BREAK HOURS
           Based on Processed_By
        ===================================================== */
        SELECT
            P.Processed_By AS EmployeeID,
            P.Client_ID,
            P.Process,
            P.SubProcess,
            CONVERT(DATE, P.Processed_date) AS WorkDate,

            -- Production Minutes
            CASE
                WHEN P.Client_ID <> 86
                THEN ISNULL(P.Process_Min_Decimal, 0)
                ELSE 0
            END AS ProductionMinutes,

            -- Audit Minutes
            CAST(0 AS DECIMAL(18,2)) AS AuditMinutes,

            -- Internal Minutes
            CASE
                WHEN P.Client_ID = 86
                     AND P.Activity_ID NOT IN (4155, 4156, 4158, 4653)
                THEN ISNULL(P.Process_Min_Decimal, 0)
                ELSE 0
            END AS InternalMinutes,

            -- Break Minutes
            CASE
                WHEN P.Client_ID = 86
                     AND P.Activity_ID IN (4155, 4156, 4158, 4653)
                THEN ISNULL(P.Process_Min_Decimal, 0)
                ELSE 0
            END AS BreakMinutes

        FROM TBL_PRODUCTION P
        WHERE P.Active = 1
          AND P.Processed_date >= @FromDate
          AND P.Processed_date < DATEADD(DAY, 1, @ToDate)
          AND
          (
              @ProcessorID IS NULL
              OR @ProcessorID = ''
              OR @ProcessorID = '0'
              OR P.Processed_By IN
              (
                  SELECT Value
                  FROM dbo.SplitString_New(@ProcessorID, ',')
              )
          )


        UNION ALL


        /* =====================================================
           2. AUDIT HOURS
           Based on QC_Createdby
        ===================================================== */
        SELECT
            P.QC_Createdby AS EmployeeID,
            P.Client_ID,
            P.Process,
            P.SubProcess,
            CONVERT(DATE, P.Processed_date) AS WorkDate,

            -- Production Minutes
            CAST(0 AS DECIMAL(18,2)) AS ProductionMinutes,

            -- Audit Minutes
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
            END AS AuditMinutes,

            -- Internal Minutes
            CAST(0 AS DECIMAL(18,2)) AS InternalMinutes,

            -- Break Minutes
            CAST(0 AS DECIMAL(18,2)) AS BreakMinutes

        FROM TBL_PRODUCTION P
        WHERE P.Active = 1
          AND P.QC_Createdby IS NOT NULL
          AND P.Processed_date >= @FromDate
          AND P.Processed_date < DATEADD(DAY, 1, @ToDate)
          AND
          (
              @ProcessorID IS NULL
              OR @ProcessorID = ''
              OR @ProcessorID = '0'
              OR P.QC_Createdby IN
              (
                  SELECT Value
                  FROM dbo.SplitString_New(@ProcessorID, ',')
              )
          )
    )

    SELECT
        UM.Username AS [Processor Employee ID],

        UM.First_Name + ' ' + UM.Last_Name AS [Processor Name],

        CDL.ClientName AS [Client Name],

        CC1.Process AS [Process Name],

        CC2.Sub_Process AS [Subprocess Name],

        /* Effective hours are calculated using all unique
           Processed_date values in the selected date range. */
        CAST(@EffectiveHours AS DECIMAL(10,2)) AS [Effective Hours],

        -- Production Hours
        CAST
        (
            ROUND
            (
                SUM(U.ProductionMinutes) / 60.0,
                2
            )
            AS DECIMAL(10,2)
        ) AS [Production Hours],

        -- Audit Hours
        CAST
        (
            ROUND
            (
                SUM(U.AuditMinutes) / 60.0,
                2
            )
            AS DECIMAL(10,2)
        ) AS [Audit Hours],

        -- Internal Hours
        CAST
        (
            ROUND
            (
                SUM(U.InternalMinutes) / 60.0,
                2
            )
            AS DECIMAL(10,2)
        ) AS [Internal Hours],

        -- Break Hours
        CAST
        (
            ROUND
            (
                SUM(U.BreakMinutes) / 60.0,
                2
            )
            AS DECIMAL(10,2)
        ) AS [Break Hours],

        /* Utilization calculation uses the same common
           effective hours for every grouped row. */
        CAST
        (
            ROUND
            (
                (
                    SUM(U.ProductionMinutes)
                    + SUM(U.InternalMinutes)
                    + SUM(U.AuditMinutes)
                ) / 60.0
                / NULLIF(@EffectiveHours, 0)
                * 100,
                2
            )
            AS DECIMAL(10,2)
        ) AS [Utilization]

    FROM UtilizationData U

    INNER JOIN TBL_CLIENT_DETAILS_LIST CDL
        ON U.Client_ID = CDL.ClientId
       AND CDL.Active = 1

    INNER JOIN TBL_CLIENT_COMPILED CC1
        ON U.Process = CC1.CompiledID
       AND CC1.Active = 1

    INNER JOIN TBL_CLIENT_COMPILED CC2
        ON U.SubProcess = CC2.CompiledID
       AND CC2.Active = 1

    INNER JOIN TBL_USERS_MASTERS UM
        ON U.EmployeeID = UM.User_ID

    GROUP BY
        U.Client_ID,
        CDL.ClientName,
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
END;

--EXEC SP_Utilization_Report
--    @FromDate = '2026-06-01',
--    @ToDate = '2026-06-15',
--    @ProcessorID = '767';   Jency