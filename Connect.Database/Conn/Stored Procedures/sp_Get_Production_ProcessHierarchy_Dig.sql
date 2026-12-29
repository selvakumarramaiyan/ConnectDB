/*
====================================================================
Stored Procedure : [Conn].[sp_Get_Production_ProcessHierarchy_Dig]
Module           : Connect API - Production Management
Created By       : Pragadeesh
Created Date     : 2026-12-23
Modified Date    : 2026-12-23

Purpose:
    Retrieves client-specific Process, Subprocess, and Activity
    hierarchy details for downloading the Process Hierarchy
    Excel report.

Parameters:
    @ClientId - Selected Client ID.

Output:
    Client_Name, Process_ID, Process_Name,
    Subprocess_ID, Subprocess_Name,
    Activity_ID, Activity_Name.

API Endpoint:
    GET /api/Production/process-hierarchy/download

Sample Execution:
    EXEC [Conn].[sp_Get_Production_ProcessHierarchy_Dig]
        @ClientId = 75;
====================================================================
*/


CREATE PROCEDURE [Conn].[sp_Get_Production_ProcessHierarchy_Dig]
    @ClientId INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        CDL.ClientName AS Client_Name,
        AM.PID AS Process_ID,
        CC1.Process AS Process_Name,
        AM.SPID AS Subprocess_ID,
        CC2.Sub_Process AS Subprocess_Name,
        AM.ActivityId AS Activity_ID,
        AM.ActivityName AS Activity_Name
    FROM Conn.TBL_Activity_Master AM
    LEFT JOIN Conn.TBL_CLIENT_DETAILS_LIST CDL
        ON AM.CID = CDL.ClientId
    LEFT JOIN Conn.TBL_CLIENT_COMPILED CC1
        ON AM.PID = CC1.CompiledID
    LEFT JOIN Conn.TBL_CLIENT_COMPILED CC2
        ON AM.SPID = CC2.CompiledID
    WHERE
        AM.Active = 1
        AND CDL.Active = 1
        AND AM.CID IS NOT NULL
        AND CDL.ClientName IS NOT NULL
        AND AM.PID IS NOT NULL
        AND CC1.Process IS NOT NULL
        AND AM.SPID IS NOT NULL
        AND CC2.Sub_Process IS NOT NULL
        AND AM.ActivityId IS NOT NULL
        AND AM.ActivityName IS NOT NULL
        AND AM.CID = @ClientId;
END;