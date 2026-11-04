
CREATE VIEW [dbo].[vw_SkillCheck_EmployeeClientAssignment]
AS
SELECT DISTINCT
    A.UserID AS EmployeeId,
    C.ClientId,
    CAST(
        CASE
            WHEN ISNULL(A.Active, 0) = 1 THEN 1
            ELSE 0
        END
        AS BIT
    ) AS Active
FROM Conn.TBL_USER_CLIENT_ASSIGN A
INNER JOIN Conn.TBL_CLIENT_DETAILS_LIST C
    ON ',' + REPLACE(ISNULL(A.ClientID, ''), ' ', '') + ','
       LIKE '%,' + CONVERT(VARCHAR(20), C.ClientId) + ',%'
WHERE A.UserID IS NOT NULL;