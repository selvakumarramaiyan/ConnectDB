
CREATE VIEW [dbo].[vw_SkillCheck_Employees]
AS
SELECT
    U.User_ID AS EmployeeId,
    LTRIM(RTRIM(ISNULL(U.First_Name,'') + CASE WHEN NULLIF(LTRIM(RTRIM(ISNULL(U.Last_Name,''))),'') IS NULL THEN '' ELSE ' ' END + ISNULL(U.Last_Name,''))) AS EmployeeName,
    COALESCE(NULLIF(LTRIM(RTRIM(U.Notification_Email)),''),NULLIF(LTRIM(RTRIM(U.Email)),'')) AS Email,
    U.Role_Id AS RoleId,
    COALESCE(RM.User_ID,NULLIF(U.SuperManager,0)) AS ManagerId,
    CAST(CASE WHEN ISNULL(U.Active,0)=1 THEN 1 ELSE 0 END AS BIT) AS Active
FROM Conn.TBL_USERS_MASTERS U
LEFT JOIN Conn.TBL_USERS_MASTERS RM
  ON LTRIM(RTRIM(ISNULL(U.Reporting_manager,''))) = CONVERT(VARCHAR(50),RM.User_ID);