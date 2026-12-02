----------------------------------------------------------------------
-- Insert the masters records from source database to target database

-- Change the database name before select and insert the records
    -- From [TargetDatabaseName] to [ActualName]
    -- From [SourceDatabaseName] to [ActualName]
----------------------------------------------------------------------
INSERT INTO [TargetDatabaseName].[Conn].[Tbl_MiscellaneousMaster_Dig]
(
    [MasterType],
    [MasterCode],
    [MasterName],
    [DisplayOrder],
    [IsActive],
    [CreatedBy],
    [ModifiedBy],
    [ModifiedOn]
)
SELECT    
    [MasterType],
    [MasterCode],
    [MasterName],
    [DisplayOrder],
    [IsActive],
    [CreatedBy],
    [ModifiedBy],
    [ModifiedOn]
FROM [SourceDatabaseName].[Conn].[Tbl_MiscellaneousMaster_Dig];

INSERT INTO [TargetDatabaseName].[Conn].[Tbl_Process_Master_Dig]
(
    [Process],
    [Active],
    [CreatedBy],
    [ModifiedOn],
    [ModifiedBy]
)
SELECT
    [Process],
    [Active],
    [CreatedBy],
    [ModifiedOn],
    [ModifiedBy]
FROM [SourceDatabaseName].[Conn].[Tbl_Process_Master_Dig];