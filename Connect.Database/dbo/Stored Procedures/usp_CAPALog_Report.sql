
CREATE PROCEDURE dbo.usp_CAPALog_Report
    @LoggedInUserId INT,
    @RoleId VARCHAR(10),
    @FromDate DATE,
    @ToDate DATE,
    @ClientIds VARCHAR(MAX),
    @ProcessorIds VARCHAR(MAX) = NULL,
    @IssueTypes VARCHAR(MAX) = NULL,
    @Statuses VARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @ToDateExclusive DATE = DATEADD(DAY, 1, @ToDate);
    DECLARE @TLReportingManagerId INT = NULL;

    IF @RoleId = '504'
    BEGIN
        SELECT @TLReportingManagerId = Reporting_manager
        FROM dbo.TBL_USERS_MASTERS
        WHERE User_ID = @LoggedInUserId
          AND Active = 1;
    END;

    ;WITH Reportees AS
    (
        SELECT U.User_ID
        FROM dbo.TBL_USERS_MASTERS U
        WHERE U.Reporting_manager = @LoggedInUserId
          AND U.Active = 1

        UNION ALL

        SELECT U.User_ID
        FROM dbo.TBL_USERS_MASTERS U
        INNER JOIN Reportees R ON U.Reporting_manager = R.User_ID
        WHERE U.Active = 1
    )
    SELECT
        C.CAPAID,
        C.ReferenceID,
        C.IssueType,
        C.ErrorCategory,
        C.ErrorSubCategory,
        C.NoOfErrors,
        C.ClientId,
        C.ClientName,
        C.ProcessId,
        C.ProcessName,
        C.SubProcessId,
        C.SubProcessName,
        C.ActivityId,
        C.ActivityName,
        C.TaskType,
        C.IssueDate,
        C.IssueDescription,
        C.RootCause,
        C.CorrectiveAction,
        C.PreventiveAction,
        C.Comments,
        C.Criticality,
        C.FrequencyOfIssue,
        C.ReportedBy,
        C.ProcessorId,
        C.ProcessorName,
        C.IssueCorrectedDate,
        C.EmployeesAffected,
        C.Status,
        C.CreatedBy,
        C.CreatedByName,
        C.CreatedDate,
        C.ModifiedBy,
        C.ModifiedByName,
        C.ModifiedDate
    FROM dbo.TBL_CAPA_LOG C
    WHERE C.Active = 1

      -- Created Date range
      AND C.CreatedDate >= @FromDate
      AND C.CreatedDate < @ToDateExclusive

      -- Mandatory Client multi-select
      AND EXISTS
      (
          SELECT 1
          FROM SplitString_New(@ClientIds, ',') S
          WHERE TRY_CAST(LTRIM(RTRIM(S.value)) AS INT) = C.ClientId
      )

      -- Optional Processor multi-select
      AND
      (
          @ProcessorIds IS NULL
          OR EXISTS
          (
              SELECT 1
              FROM SplitString_New(@ProcessorIds, ',') S
              WHERE TRY_CAST(LTRIM(RTRIM(S.value)) AS INT) = C.ProcessorId
          )
      )

      -- Optional Issue Type multi-select
      AND
      (
          @IssueTypes IS NULL
          OR CHARINDEX(
              ',' + UPPER(LTRIM(RTRIM(ISNULL(C.IssueType, '')))) + ',',
              ',' + UPPER(@IssueTypes) + ','
          ) > 0
      )

      -- Optional Status multi-select
      AND
      (
          @Statuses IS NULL
          OR CHARINDEX(
              ',' + UPPER(LTRIM(RTRIM(ISNULL(C.Status, '')))) + ',',
              ',' + UPPER(@Statuses) + ','
          ) > 0
      )

      -- Same CAPA authorization
      AND
      (
          -- Admin
          @RoleId = '500'

          -- Management
          OR
          (
              @RoleId = '505'
              AND
              (
                  C.CreatedBy = @LoggedInUserId
                  OR C.ProcessorId IN
                  (
                      SELECT User_ID
                      FROM Reportees
                  )
              )
          )

          -- TL
          OR
          (
              @RoleId = '504'
              AND
              (
                  C.ProcessorId = @LoggedInUserId
                  OR C.CreatedBy = @TLReportingManagerId
                  OR C.ProcessorId IN
                  (
                      SELECT U.User_ID
                      FROM dbo.TBL_USERS_MASTERS U
                      WHERE U.Reporting_manager = @LoggedInUserId
                        AND U.Active = 1
                  )
              )
          )
      )
    ORDER BY C.CreatedDate DESC, C.CAPAID DESC
    OPTION (MAXRECURSION 100);
END;