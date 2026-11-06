
CREATE VIEW [dbo].[vw_SkillCheck_EmployeeHierarchy]
AS
SELECT U.User_ID AS EmployeeId,
       COALESCE(RM.User_ID,NULLIF(U.SuperManager,0)) AS ManagerId
FROM Conn.TBL_USERS_MASTERS U
LEFT JOIN Conn.TBL_USERS_MASTERS RM
  ON LTRIM(RTRIM(ISNULL(U.Reporting_manager,''))) = CONVERT(VARCHAR(50),RM.User_ID)
WHERE U.Active=1;