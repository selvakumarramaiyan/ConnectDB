
CREATE PROCEDURE dbo.usp_CAPALog_GetNotifications
(
    @LoggedInUserId INT,
    @RoleId VARCHAR(10)
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @TLReportingManagerId INT = NULL;

    IF @RoleId = '504'
    BEGIN
        SELECT @TLReportingManagerId = Reporting_manager
        FROM dbo.TBL_USERS_MASTERS
        WHERE User_ID = @LoggedInUserId
          AND Active = 1;
    END;

    ;WITH ManagerReportees AS
    (
        SELECT User_ID
        FROM dbo.TBL_USERS_MASTERS
        WHERE Reporting_manager = @LoggedInUserId
          AND Active = 1

        UNION ALL

        SELECT U.User_ID
        FROM dbo.TBL_USERS_MASTERS U
        INNER JOIN ManagerReportees R ON U.Reporting_manager = R.User_ID
        WHERE U.Active = 1
    )
    SELECT
        C.CAPAID,
        C.ReferenceID,
        C.ProcessorId,
        C.ProcessorName,
        UM.Username AS EmployeeID,
        C.Status,
        C.IssueDate,
        C.CreatedDate
    FROM dbo.TBL_CAPA_LOG C
    LEFT JOIN dbo.TBL_USERS_MASTERS UM ON UM.User_ID = C.ProcessorId
    WHERE C.Active = 1
      AND C.Status = 'Open'
      AND
      (
          @RoleId = '500'

          OR
          (
              @RoleId = '505'
              AND
              (
                  C.CreatedBy = @LoggedInUserId
                  OR C.ProcessorId IN (SELECT User_ID FROM ManagerReportees)
              )
          )

          OR
          (
              @RoleId = '504'
              AND
              (
                  C.ProcessorId = @LoggedInUserId
                  OR C.CreatedBy = @TLReportingManagerId
                  OR C.ProcessorId IN
                  (
                      SELECT User_ID
                      FROM dbo.TBL_USERS_MASTERS
                      WHERE Reporting_manager = @LoggedInUserId
                        AND Active = 1
                  )
              )
          )

          OR
          (
              @RoleId NOT IN ('500', '505', '504')
              AND C.ProcessorId = @LoggedInUserId
          )
      )
    ORDER BY C.CreatedDate DESC, C.CAPAID DESC
    OPTION (MAXRECURSION 100);
END;