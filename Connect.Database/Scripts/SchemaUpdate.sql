--------------------------------------------
-- Create Conn schema if it does not exist
--------------------------------------------
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'Conn')
BEGIN
    EXEC('CREATE SCHEMA [Conn] AUTHORIZATION [dbo]');
END;
GO

-- Move tables from dbo to Conn
ALTER SCHEMA [Conn] TRANSFER [dbo].[TBL_Activity_Master];
ALTER SCHEMA [Conn] TRANSFER [dbo].[TBL_CAPA_ERROR_MASTER];
ALTER SCHEMA [Conn] TRANSFER [dbo].[TBL_CAPA_LOG];
ALTER SCHEMA [Conn] TRANSFER [dbo].[TBL_CLIENT_COMPILED];
ALTER SCHEMA [Conn] TRANSFER [dbo].[TBL_Client_Contact];
ALTER SCHEMA [Conn] TRANSFER [dbo].[TBL_CLIENT_DETAILS_LIST];
ALTER SCHEMA [Conn] TRANSFER [dbo].[TBL_Connect_OtherDocs];
ALTER SCHEMA [Conn] TRANSFER [dbo].[Tbl_Login_History];
ALTER SCHEMA [Conn] TRANSFER [dbo].[TBL_MSA];
ALTER SCHEMA [Conn] TRANSFER [dbo].[TBL_Password_RetrievalLog];
ALTER SCHEMA [Conn] TRANSFER [dbo].[TBL_Reporting_Manager_Master];
ALTER SCHEMA [Conn] TRANSFER [dbo].[TBL_SOP];
ALTER SCHEMA [Conn] TRANSFER [dbo].[TBL_SOW];
ALTER SCHEMA [Conn] TRANSFER [dbo].[TBL_USER_CLIENT_ASSIGN];
ALTER SCHEMA [Conn] TRANSFER [dbo].[TBL_USER_CLIENT_ASSIGN_AVAILABILITY];
ALTER SCHEMA [Conn] TRANSFER [dbo].[TBL_USER_PROCESS_ASSIGN];
ALTER SCHEMA [Conn] TRANSFER [dbo].[TBL_USERS_MASTERS];
ALTER SCHEMA [Conn] TRANSFER [dbo].[TBL_ROLETYPES];
ALTER SCHEMA [Conn] TRANSFER [dbo].[TBL_PRODUCTION];
ALTER SCHEMA [Conn] TRANSFER [dbo].[tbl_PRS_Agency];
ALTER SCHEMA [Conn] TRANSFER [dbo].[tbl_PRS_BDM];
ALTER SCHEMA [Conn] TRANSFER [dbo].[TBL_Security_Protocol_Users];
ALTER SCHEMA [Conn] TRANSFER [dbo].[Tbl_Deleted_Production];
GO

-- Move stored procedures from dbo to Conn
ALTER SCHEMA [Conn] TRANSFER [dbo].[SP_User_Client_Assign];
ALTER SCHEMA [Conn] TRANSFER [dbo].[SP_User_Client_Update];
GO

-- Move functions from dbo to Conn
ALTER SCHEMA [Conn] TRANSFER [dbo].[SplitString_New];

GO


--------------------------------------------
-- Create PConn schema if it does not exist
--------------------------------------------
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'PConn')
BEGIN
    EXEC('CREATE SCHEMA [PConn] AUTHORIZATION [dbo]');
END;
GO

-- Move tables from dbo to PConn
ALTER SCHEMA [PConn] TRANSFER [dbo].[TBL_Attendance_History];
ALTER SCHEMA [PConn] TRANSFER [dbo].[TBL_Hours_Availability];
GO

-- Move stored procedures from dbo to PConn





-- Verify tables
SELECT
    s.name AS SchemaName,
    t.name AS TableName
FROM sys.tables t
INNER JOIN sys.schemas s
    ON t.schema_id = s.schema_id
WHERE s.name = 'Conn'
ORDER BY t.name;

-- Verify stored procedures
SELECT
    SCHEMA_NAME(schema_id) AS SchemaName,
    name AS ProcedureName
FROM sys.procedures
WHERE SCHEMA_NAME(schema_id) = 'Conn'
ORDER BY name;

--------------------------------------------
-- Create LHub schema if it does not exist
--------------------------------------------
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'LHub')
BEGIN
    EXEC('CREATE SCHEMA [LHub] AUTHORIZATION [dbo]');
END;
GO

-- Move Tables from dbo to LHub
ALTER SCHEMA [LHub] TRANSFER [dbo].[TBL_TDS_MenuLists_Master];
ALTER SCHEMA [LHub] TRANSFER [dbo].[TBL_TDS_Video_Completion];
ALTER SCHEMA [LHub] TRANSFER [dbo].[Tbl_SoftSkills_Download_Info];

GO

-- Verify tables
SELECT
    SCHEMA_NAME(schema_id) AS SchemaName,
    name AS TableName
FROM sys.tables
WHERE schema_id = SCHEMA_ID('LHub')
ORDER BY name;

--------------------------------------------
-- Create PConn schema if it does not exist
--------------------------------------------
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'PConn')
BEGIN
    EXEC('CREATE SCHEMA [PConn] AUTHORIZATION [dbo]');
END;
GO