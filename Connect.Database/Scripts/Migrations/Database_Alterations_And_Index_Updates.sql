/* ============================================================
   Change:  datatype modification
   Description: Change from DATEto DATETIME2(0)
                Recreate dependent index.
   ============================================================ */

------------------------------------[TBL_CAPA_LOG]-----------------------
-- Drop dependent index
IF EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IX_TBL_CAPA_LOG_IssueDate'
      AND object_id = OBJECT_ID('[Conn].[TBL_CAPA_LOG]')
)
BEGIN
    DROP INDEX [IX_TBL_CAPA_LOG_IssueDate]
    ON [Conn].[TBL_CAPA_LOG];
END
GO

-- Alter column datatype
ALTER TABLE [Conn].[TBL_CAPA_LOG]
ALTER COLUMN [IssueDate] DATETIME2(0) NOT NULL;
GO

-- Recreate index
CREATE NONCLUSTERED INDEX [IX_TBL_CAPA_LOG_IssueDate]
ON [Conn].[TBL_CAPA_LOG] ([IssueDate] ASC);
GO

-----------------Tbl_User_Master--------
ALTER TABLE [Conn].[TBL_USERS_MASTERS]
ALTER COLUMN DOJ DATETIME2(0) ;
GO
--------------------------------------

------------------ [Conn].[TBL_Activity_Master]--------
-- Alter TermDate
ALTER TABLE [Conn].[TBL_Activity_Master]
ALTER COLUMN [TermDate] DATETIME2(0);
GO

-- Alter AddedDate
ALTER TABLE [Conn].[TBL_Activity_Master]
ALTER COLUMN [AddedDate] DATETIME2(0);
GO

-- Alter UpdatedDate
ALTER TABLE [Conn].[TBL_Activity_Master]
ALTER COLUMN [UpdatedDate] DATETIME2(0);
GO
-----------------------------------------------------

-------------------[Conn].[TBL_MSA]---------------------
ALTER TABLE [Conn].[TBL_MSA]
ALTER COLUMN CreatedDate DATETIME2(0);
GO
ALTER TABLE [Conn].[TBL_MSA]
ALTER COLUMN TermDate DATETIME2(0);
GO
ALTER TABLE [Conn].[TBL_MSA]
ALTER COLUMN UpdatedDate DATETIME2(0);
GO
-------------------------------------------------------

-------------------[Conn].[TBL_SOP]---------------------
ALTER TABLE [Conn].TBL_SOP
ALTER COLUMN CreatedDate DATETIME2(0);
GO
ALTER TABLE [Conn].TBL_SOP
ALTER COLUMN TermDate DATETIME2(0);
GO
ALTER TABLE [Conn].TBL_SOP
ALTER COLUMN UpdatedDate DATETIME2(0);
GO
------------------------ [Conn].TBL_SOW-------------------------------

ALTER TABLE [Conn].TBL_SOW
ALTER COLUMN CreatedDate DATETIME2(0);
GO
ALTER TABLE [Conn].TBL_SOW
ALTER COLUMN TermDate DATETIME2(0);
GO
ALTER TABLE [Conn].TBL_SOW
ALTER COLUMN UpdatedDate DATETIME2(0);
GO

--------------------------------------------------------------
-------------------------[Conn].[TBL_Connect_OtherDocs]------------------------------------
ALTER TABLE [Conn].[TBL_Connect_OtherDocs]
ALTER COLUMN CreatedDate DATETIME2(0);
GO
ALTER TABLE [Conn].[TBL_Connect_OtherDocs]
ALTER COLUMN TermDate DATETIME2(0);
GO
ALTER TABLE [Conn].[TBL_Connect_OtherDocs]
ALTER COLUMN UpdatedDate DATETIME2(0);
GO
----------------------------------------------------------
--------------------[Conn].TBL_Client_Contact-------------------------
ALTER TABLE [Conn].TBL_Client_Contact
ALTER COLUMN CreatedDate DATETIME2(0);
GO

ALTER TABLE [Conn].TBL_Client_Contact
ALTER COLUMN UpdatedDate DATETIME2(0);
GO
--------------------------------------------------
---------------------------PRODUCTION_Utilization Index Added----------------------------
/* STEP 1: covering index (run once, off-peak: it blocks writes while building) */
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

IF EXISTS (SELECT 1 FROM sys.indexes
           WHERE name = 'IX_TBL_PRODUCTION_Utilization'
             AND object_id = OBJECT_ID('Conn.TBL_PRODUCTION'))
BEGIN
    CREATE NONCLUSTERED INDEX IX_TBL_PRODUCTION_Utilization
    ON Conn.TBL_PRODUCTION (Processed_date)
    INCLUDE (Active, Client_ID, Process, SubProcess, Processed_By,
             QC_Createdby, Activity_ID, Process_Min_Decimal, QC_Time,
             Task_Type, Process_time)
    WITH (DROP_EXISTING = ON);
END
ELSE
BEGIN
    CREATE NONCLUSTERED INDEX IX_TBL_PRODUCTION_Utilization
    ON Conn.TBL_PRODUCTION (Processed_date)
    INCLUDE (Active, Client_ID, Process, SubProcess, Processed_By,
             QC_Createdby, Activity_ID, Process_Min_Decimal, QC_Time,
             Task_Type, Process_time);
END
GO
-----------------------------------------------------------------------------------------