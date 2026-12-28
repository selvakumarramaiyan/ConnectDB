
/***************************************************************
 Object Name : PConn.sp_GetRequiredFTE_Dig

 Description : Saves missing completed-month snapshots and returns
               Required FTE for all 12 months.

 Data Source : Snapshot = completed months (never overwritten)
               Live     = current month
               Future   = zero

 SPLI (Client ID 6):
     Task_Type present : Task_Type = Sub_Process, and its parent
                         (ParentID = PSID) is an active process.
     Task_Type blank   : Process / SubProcess IDs.

 Formula     : RequiredFTE = (TotalMinutes / 60) / AvailableHours
 Created By   : Karthikeyan
 Created Date : 2026-12-28
 Modified     :

 Sample      : EXEC PConn.sp_GetRequiredFTE_Dig
                    @ClientID = 12, @Year = 2026;
***************************************************************/
CREATE   PROCEDURE [PConn].[sp_GetRequiredFTE_Dig]
(
    @ClientID INT,
    @Year INT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    ----------------------------------------------------------------
    -- 1. Current year and month configuration
    ----------------------------------------------------------------

    DECLARE @CurrentYear INT = YEAR(GETDATE());
    DECLARE @CurrentMonth INT = MONTH(GETDATE());

    DECLARE @ThroughMonth INT =
        CASE
            WHEN @Year < @CurrentYear THEN 12
            WHEN @Year = @CurrentYear THEN @CurrentMonth - 1
            ELSE 0
        END;

    ----------------------------------------------------------------
    -- 2. Identify months requiring production calculation
    --
    -- Completed months:
    -- Calculate only when snapshot is missing.
    --
    -- Current month:
    -- Always calculate live.
    --
    -- Future months:
    -- No calculation.
    ----------------------------------------------------------------

    CREATE TABLE #MonthsToCalculate
    (
        MonthId INT NOT NULL PRIMARY KEY
    );

    -- Missing completed-month snapshots
    INSERT INTO #MonthsToCalculate (MonthId)
    SELECT M.MonthId
    FROM
    (
        VALUES
            (1),(2),(3),(4),(5),(6),
            (7),(8),(9),(10),(11),(12)
    ) M(MonthId)
    WHERE M.MonthId <= @ThroughMonth
      AND NOT EXISTS
      (
          SELECT 1
          FROM PConn.TBL_Required_FTE_Monthly_Dig S
          WHERE S.ClientID = @ClientID
            AND S.[Year] = @Year
            AND S.MonthId = M.MonthId
      );

    -- Current month is always live and never read from snapshot.
    IF @Year = @CurrentYear
    BEGIN
        INSERT INTO #MonthsToCalculate (MonthId)
        VALUES (@CurrentMonth);
    END;

    ----------------------------------------------------------------
    -- 3. Active processes for the client
    ----------------------------------------------------------------

    CREATE TABLE #ProcessList
    (
        ProcessID INT NOT NULL PRIMARY KEY
    );

    INSERT INTO #ProcessList (ProcessID)
    SELECT DISTINCT TRY_CONVERT(INT, C.CompiledID)
    FROM Conn.TBL_CLIENT_COMPILED C
    WHERE C.ClientID = @ClientID
      AND C.Active = 1
      AND ISNULL(C.PSID, '') <> ''
      AND ISNULL(C.Process, '') <> ''
      AND TRY_CONVERT(INT, C.CompiledID) IS NOT NULL;

    ----------------------------------------------------------------
    -- 4. SPLI Task Types (Client ID 6)
    ----------------------------------------------------------------

    CREATE TABLE #SPLITaskTypes
    (
        Sub_Process NVARCHAR(500) NOT NULL PRIMARY KEY
    );

    IF @ClientID = 6
    BEGIN
        INSERT INTO #SPLITaskTypes (Sub_Process)
        SELECT DISTINCT
            LTRIM(RTRIM(S.Sub_Process))
        FROM Conn.TBL_CLIENT_COMPILED S
        INNER JOIN Conn.TBL_CLIENT_COMPILED R
            ON R.PSID = S.ParentID
        INNER JOIN #ProcessList PL
            ON PL.ProcessID =
                TRY_CONVERT(INT, R.CompiledID)
        WHERE S.Sub_Process IS NOT NULL
          AND LTRIM(RTRIM(S.Sub_Process)) <> '';
    END;

    ----------------------------------------------------------------
    -- 5. Calculate production only for required months
    ----------------------------------------------------------------

    CREATE TABLE #MonthlyCalculated
    (
        MonthId INT NOT NULL PRIMARY KEY,
        TotalMinutes DECIMAL(18,2) NOT NULL,
        AvailableHours DECIMAL(18,2) NOT NULL,
        RequiredFTE DECIMAL(18,2) NOT NULL
    );

    ;WITH Production AS
    (
        SELECT
            CM.MonthId,

            SUM(
                ISNULL(
                    TRY_CONVERT(DECIMAL(18,2), P.Process_Min),
                    0
                )
            ) AS TotalMinutes

        FROM #MonthsToCalculate CM

        INNER JOIN Conn.TBL_PRODUCTION P
            ON P.Processed_date >=
                DATEFROMPARTS(@Year, CM.MonthId, 1)

           AND P.Processed_date <
                DATEADD(
                    MONTH,
                    1,
                    DATEFROMPARTS(@Year, CM.MonthId, 1)
                )

        WHERE P.Client_ID = @ClientID
          AND P.Active = 1

          AND
          (
              ------------------------------------------------------
              -- Normal clients
              ------------------------------------------------------
              (
                  @ClientID <> 6
                  AND ISNULL(P.SubProcess, 0) <> 0

                  AND EXISTS
                  (
                      SELECT 1
                      FROM #ProcessList PL
                      WHERE PL.ProcessID =
                            TRY_CONVERT(INT, P.Process)
                  )
              )

              OR

              ------------------------------------------------------
              -- SPLI: Task_Type present
              ------------------------------------------------------
              (
                  @ClientID = 6

                  AND NULLIF(
                      LTRIM(RTRIM(P.Task_Type)), ''
                  ) IS NOT NULL

                  AND EXISTS
                  (
                      SELECT 1
                      FROM #SPLITaskTypes T
                      WHERE T.Sub_Process =
                            LTRIM(RTRIM(P.Task_Type))
                  )
              )

              OR

              ------------------------------------------------------
              -- SPLI: Task_Type blank
              -- Use Process / SubProcess IDs
              ------------------------------------------------------
              (
                  @ClientID = 6

                  AND NULLIF(
                      LTRIM(RTRIM(P.Task_Type)), ''
                  ) IS NULL

                  AND ISNULL(P.SubProcess, 0) <> 0

                  AND EXISTS
                  (
                      SELECT 1
                      FROM #ProcessList PL
                      WHERE PL.ProcessID =
                            TRY_CONVERT(INT, P.Process)
                  )
              )
          )

        GROUP BY CM.MonthId
    ),

    ----------------------------------------------------------------
    -- 6. Monthly available hours
    ----------------------------------------------------------------

    Availability AS
    (
        SELECT
            H.MonthId,

            MAX(
                ISNULL(
                    TRY_CONVERT(DECIMAL(18,2), H.HrsAvl),
                    0
                )
            ) AS AvailableHours

        FROM PConn.TBL_Hours_Availability H

        INNER JOIN #MonthsToCalculate CM
            ON CM.MonthId = H.MonthId

        WHERE H.ClientID = @ClientID
          AND H.[Year] = @Year
          AND H.Active = 1

        GROUP BY H.MonthId
    )

    ----------------------------------------------------------------
    -- 7. Calculate Required FTE
    ----------------------------------------------------------------

    INSERT INTO #MonthlyCalculated
    (
        MonthId,
        TotalMinutes,
        AvailableHours,
        RequiredFTE
    )
    SELECT
        CM.MonthId,

        CAST(
            ISNULL(P.TotalMinutes, 0)
            AS DECIMAL(18,2)
        ),

        CAST(
            ISNULL(A.AvailableHours, 0)
            AS DECIMAL(18,2)
        ),

        CAST(
            CASE
                WHEN ISNULL(A.AvailableHours, 0) > 0
                THEN ROUND(
                    (ISNULL(P.TotalMinutes, 0) / 60.0)
                    / A.AvailableHours,
                    2
                )
                ELSE 0
            END
            AS DECIMAL(18,2)
        )

    FROM #MonthsToCalculate CM

    LEFT JOIN Production P
        ON P.MonthId = CM.MonthId

    LEFT JOIN Availability A
        ON A.MonthId = CM.MonthId;

    ----------------------------------------------------------------
    -- 8. Save missing completed-month snapshots only
    --
    -- Existing snapshots are never overwritten.
    -- Current month is never saved.
    ----------------------------------------------------------------

    INSERT INTO PConn.TBL_Required_FTE_Monthly_Dig
    (
        ClientID,
        [Year],
        MonthId,
        TotalMinutes,
        AvailableHours,
        RequiredFTE
    )
    SELECT
        @ClientID,
        @Year,
        M.MonthId,
        M.TotalMinutes,
        M.AvailableHours,
        M.RequiredFTE

    FROM #MonthlyCalculated M

    WHERE M.MonthId <= @ThroughMonth

      AND NOT EXISTS
      (
          SELECT 1
          FROM PConn.TBL_Required_FTE_Monthly_Dig S
               WITH (UPDLOCK, HOLDLOCK)

          WHERE S.ClientID = @ClientID
            AND S.[Year] = @Year
            AND S.MonthId = M.MonthId
      );

   ----------------------------------------------------------------
-- 9. Return months as columns + Yearly Total FTE
----------------------------------------------------------------

;WITH Months AS
(
    SELECT MonthId, MonthName
    FROM
    (
        VALUES
            (1, 'January'),
            (2, 'February'),
            (3, 'March'),
            (4, 'April'),
            (5, 'May'),
            (6, 'June'),
            (7, 'July'),
            (8, 'August'),
            (9, 'September'),
            (10, 'October'),
            (11, 'November'),
            (12, 'December')
    ) V(MonthId, MonthName)
),
FinalResult AS
(
    SELECT
        M.MonthId,

        CAST(
            CASE
                WHEN M.MonthId <= @ThroughMonth
                    THEN ISNULL(S.RequiredFTE, 0)

                WHEN @Year = @CurrentYear
                 AND M.MonthId = @CurrentMonth
                    THEN ISNULL(L.RequiredFTE, 0)

                ELSE 0
            END
            AS DECIMAL(18,2)
        ) AS RequiredFTE

    FROM Months M

    LEFT JOIN PConn.TBL_Required_FTE_Monthly_Dig S
        ON S.ClientID = @ClientID
       AND S.[Year] = @Year
       AND S.MonthId = M.MonthId

    LEFT JOIN #MonthlyCalculated L
        ON L.MonthId = M.MonthId
)
SELECT
    @ClientID AS ClientID,
    @Year AS [Year],

    SUM(CASE WHEN MonthId = 1 THEN RequiredFTE ELSE 0 END) AS January,
    SUM(CASE WHEN MonthId = 2 THEN RequiredFTE ELSE 0 END) AS February,
    SUM(CASE WHEN MonthId = 3 THEN RequiredFTE ELSE 0 END) AS March,
    SUM(CASE WHEN MonthId = 4 THEN RequiredFTE ELSE 0 END) AS April,
    SUM(CASE WHEN MonthId = 5 THEN RequiredFTE ELSE 0 END) AS May,
    SUM(CASE WHEN MonthId = 6 THEN RequiredFTE ELSE 0 END) AS June,
    SUM(CASE WHEN MonthId = 7 THEN RequiredFTE ELSE 0 END) AS July,
    SUM(CASE WHEN MonthId = 8 THEN RequiredFTE ELSE 0 END) AS August,
    SUM(CASE WHEN MonthId = 9 THEN RequiredFTE ELSE 0 END) AS September,
    SUM(CASE WHEN MonthId = 10 THEN RequiredFTE ELSE 0 END) AS October,
    SUM(CASE WHEN MonthId = 11 THEN RequiredFTE ELSE 0 END) AS November,
    SUM(CASE WHEN MonthId = 12 THEN RequiredFTE ELSE 0 END) AS December,

    CAST(SUM(RequiredFTE) AS DECIMAL(18,2)) AS YearlyTotalFTE

FROM FinalResult;

END;