
CREATE VIEW [dbo].[vw_SkillCheck_Clients]
AS
SELECT C.ClientId,C.ClientName,
       CAST(CASE WHEN ISNULL(C.Active,0)=1 THEN 1 ELSE 0 END AS BIT) AS Active
FROM Conn.TBL_CLIENT_DETAILS_LIST C;