
CREATE VIEW [dbo].[vw_SkillCheck_Processes]
AS
SELECT X.ClientId,X.ProcessId,X.ProcessName,CAST(1 AS BIT) AS Active
FROM
(
    SELECT C.ClientID AS ClientId,
           MIN(C.CompiledID) AS ProcessId,
           CONVERT(NVARCHAR(500),LTRIM(RTRIM(C.Process))) AS ProcessName
    FROM Conn.TBL_CLIENT_COMPILED C
    WHERE ISNULL(C.Active,0)=1
      AND C.ClientID IS NOT NULL
      AND NULLIF(LTRIM(RTRIM(C.Process)),'') IS NOT NULL
    GROUP BY C.ClientID,CONVERT(NVARCHAR(500),LTRIM(RTRIM(C.Process)))
) X;