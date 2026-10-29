CREATE PROCEDURE SP_LMS_GetProcessUpdates_Admin
AS
BEGIN
    SET NOCOUNT ON;

    ;WITH EligibleEmployees AS
    (
        SELECT
            User_ID
        FROM TBL_USERS_MASTERS
        WHERE Active = 1
          AND Role_Id IN (500, 501, 502, 504, 505)
          AND
          (
              Username LIKE 'C%'
              OR Username LIKE 'G%'
              OR Username LIKE 'johns@cognethro.com'
              OR Username LIKE 'jeffd@cognethro.com'
              OR Username LIKE 'Traine%'
          )
    )
    SELECT
        U.UpdateId,
        U.ProcessName,
        U.EffectiveDate,

        U.EmailSubject,
        U.EmailContent,

        U.Content,
        U.ImagePath,
        U.ImageName,

        U.[Status],
        U.CreatedByName,
        U.CreatedDate,
        U.SentByName,
        U.SentDate,

        (SELECT COUNT(*) FROM EligibleEmployees) AS TotalEmployees,

        ISNULL(SUM(
            CASE
                WHEN A.IsAcknowledged = 1
                     AND E.User_ID IS NOT NULL
                THEN 1
                ELSE 0
            END
        ), 0) AS AcknowledgedCount,

        ISNULL(SUM(
            CASE
                WHEN A.IsAcknowledged = 0
                     AND E.User_ID IS NOT NULL
                THEN 1
                ELSE 0
            END
        ), 0) AS PendingCount

    FROM TBL_LMS_ProcessUpdates U

    LEFT JOIN TBL_LMS_ProcessUpdate_Acknowledgement A
        ON U.UpdateId = A.UpdateId

    LEFT JOIN EligibleEmployees E
        ON A.UserId = E.User_ID

    WHERE U.Active = 1

    GROUP BY
        U.UpdateId,
        U.ProcessName,
        U.EffectiveDate,

        U.EmailSubject,
        U.EmailContent,

        U.Content,
        U.ImagePath,
        U.ImageName,

        U.[Status],
        U.CreatedByName,
        U.CreatedDate,
        U.SentByName,
        U.SentDate

    ORDER BY U.CreatedDate DESC;
END;