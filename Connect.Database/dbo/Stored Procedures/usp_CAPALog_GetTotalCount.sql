
CREATE PROCEDURE dbo.usp_CAPALog_GetTotalCount
    @LoggedInUserId INT,
    @RoleId VARCHAR(10)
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

    ;WITH Reportees AS
    (
        SELECT U.User_ID
        FROM dbo.TBL_USERS_MASTERS U
        WHERE U.Reporting_manager = @LoggedInUserId
          AND U.Active = 1

        UNION ALL

        SELECT U.User_ID
        FROM dbo.TBL_USERS_MASTERS U
        INNER JOIN Reportees R
            ON U.Reporting_manager = R.User_ID
        WHERE U.Active = 1
    )
    SELECT COUNT(1)
    FROM dbo.TBL_CAPA_LOG C
    WHERE C.Active = 1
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
                      SELECT User_ID
                      FROM dbo.TBL_USERS_MASTERS
                      WHERE Reporting_manager = @LoggedInUserId
                        AND Active = 1
                  )
              )
          )

          -- Other Users
          OR
          (
              @RoleId NOT IN ('500', '505', '504')
              AND C.ProcessorId = @LoggedInUserId
          )
      )
    OPTION (MAXRECURSION 100);
END;