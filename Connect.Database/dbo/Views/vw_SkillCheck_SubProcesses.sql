
CREATE VIEW [dbo].[vw_SkillCheck_SubProcesses]
AS
SELECT S.ClientId,S.ProcessId,S.SubProcessId,S.SubProcessName,CAST(1 AS BIT) AS Active
FROM
(
    /* Layout A: Process and Sub_Process on the same row */
    SELECT C.ClientID AS ClientId,
           P.ProcessId,
           MIN(C.CompiledID) AS SubProcessId,
           CONVERT(NVARCHAR(500),LTRIM(RTRIM(C.Sub_Process))) AS SubProcessName
    FROM Conn.TBL_CLIENT_COMPILED C
    INNER JOIN dbo.vw_SkillCheck_Processes P
      ON P.ClientId=C.ClientID
     AND P.ProcessName=CONVERT(NVARCHAR(500),LTRIM(RTRIM(C.Process)))
    WHERE ISNULL(C.Active,0)=1
      AND NULLIF(LTRIM(RTRIM(C.Sub_Process)),'') IS NOT NULL
      AND NULLIF(LTRIM(RTRIM(C.Process)),'') IS NOT NULL
    GROUP BY C.ClientID,P.ProcessId,CONVERT(NVARCHAR(500),LTRIM(RTRIM(C.Sub_Process)))

    UNION

    /* Layout B: child row ParentID points to a process row */
    SELECT C.ClientID AS ClientId,
           P.ProcessId,
           MIN(C.CompiledID) AS SubProcessId,
           CONVERT(NVARCHAR(500),LTRIM(RTRIM(C.Sub_Process))) AS SubProcessName
    FROM Conn.TBL_CLIENT_COMPILED C
    INNER JOIN Conn.TBL_CLIENT_COMPILED ParentRow
      ON ParentRow.CompiledID=C.ParentID
     AND ParentRow.ClientID=C.ClientID
    INNER JOIN dbo.vw_SkillCheck_Processes P
      ON P.ClientId=ParentRow.ClientID
     AND P.ProcessName=CONVERT(NVARCHAR(500),LTRIM(RTRIM(ParentRow.Process)))
    WHERE ISNULL(C.Active,0)=1
      AND NULLIF(LTRIM(RTRIM(C.Sub_Process)),'') IS NOT NULL
      AND C.ParentID IS NOT NULL
      AND C.ParentID>0
    GROUP BY C.ClientID,P.ProcessId,CONVERT(NVARCHAR(500),LTRIM(RTRIM(C.Sub_Process)))
) S;