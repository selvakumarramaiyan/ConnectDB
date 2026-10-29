CREATE PROCEDURE dbo.usp_CAPALog_CheckAccess  
(  
    @CAPAID BIGINT,  
    @LoggedInUserId INT,  
    @RoleId VARCHAR(10)  
)  
AS  
BEGIN  
    SET NOCOUNT ON;  
  
    DECLARE @TLReportingManagerId INT = NULL;  
  
    -- Get TL's Reporting Manager  
    IF @RoleId = '504'  
    BEGIN  
        SELECT @TLReportingManagerId = Reporting_manager  
        FROM dbo.TBL_USERS_MASTERS  
        WHERE User_ID = @LoggedInUserId AND Active = 1;  
    END;  
  
    ;WITH ManagerReportees AS  
    (  
        -- Manager's direct reportees  
        SELECT User_ID  
        FROM dbo.TBL_USERS_MASTERS  
        WHERE Reporting_manager = @LoggedInUserId AND Active = 1  
  
        UNION ALL  
  
        -- Manager's indirect reportees  
        SELECT U.User_ID  
        FROM dbo.TBL_USERS_MASTERS U  
        INNER JOIN ManagerReportees R ON U.Reporting_manager = R.User_ID  
        WHERE U.Active = 1  
    )  
    SELECT CASE  
        WHEN EXISTS  
        (  
            SELECT 1  
            FROM dbo.TBL_CAPA_LOG C  
            WHERE C.CAPAID = @CAPAID  
              AND C.Active = 1  
              AND  
              (  
                    -- ADMIN  
                    @RoleId = '500'  
  
                    -- MANAGEMENT  
                    OR  
                    (  
                        @RoleId = '505'  
                        AND  
                        (  
                            C.CreatedBy = @LoggedInUserId  
                            OR C.ProcessorId IN (SELECT User_ID FROM ManagerReportees)  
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
                                WHERE Reporting_manager = @LoggedInUserId AND Active = 1  
                            )  
                        )  
                    )  
  
                    -- OTHER USERS  
                    OR  
                    (  
                        @RoleId NOT IN ('500','505','504')  
                        AND C.ProcessorId = @LoggedInUserId  
                    )  
              )  
        )  
        THEN 1  
        ELSE 0  
    END  
    OPTION (MAXRECURSION 100);  
END;