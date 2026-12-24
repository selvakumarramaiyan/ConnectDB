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

USE [TargetDatabaseName];
GO

SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    -- Preserve original PrId values
    SET IDENTITY_INSERT [Conn].[TBL_PRACTICE_AREA_MASTER] ON;

    INSERT INTO [Conn].[TBL_PRACTICE_AREA_MASTER]
    (
        PrId,
        Practice,
        Active,
        CreatedOn,
        CreatedById,
        ModifiedOn,
        ModifiedById
    )
    SELECT
        S.PrId,
        S.Practice,
        S.Active,
        S.CreatedOn,
        S.CreatedById,
        S.ModifiedOn,
        S.ModifiedById
    FROM [SourceDatabaseName].[Conn].[TBL_PRACTICE_AREA_MASTER] S
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM [Conn].[TBL_PRACTICE_AREA_MASTER] T
        WHERE T.PrId = S.PrId
    );

    SELECT @@ROWCOUNT AS InsertedRecords;

    SET IDENTITY_INSERT [Conn].[TBL_PRACTICE_AREA_MASTER] OFF;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    BEGIN TRY
        SET IDENTITY_INSERT [Conn].[TBL_PRACTICE_AREA_MASTER] OFF;
    END TRY
    BEGIN CATCH
        -- Preserve the original error
    END CATCH;

    THROW;
END CATCH;
GO

USE [TargetDatabaseName];
GO

SET XACT_ABORT ON;

DECLARE @IsIdentity BIT = 0;
DECLARE @IdentityEnabled BIT = 0;
DECLARE @InsertedCount INT = 0;

BEGIN TRY

    IF OBJECT_ID(N'[SourceDatabaseName].[Conn].[tbl_ClientProcessManager_Dig]', 'U') IS NULL
        THROW 51001, 'Source table does not exist.', 1;

    IF OBJECT_ID(N'[Conn].[tbl_ClientProcessManager_Dig]', 'U') IS NULL
        THROW 51002, 'Target table does not exist.', 1;

    SET @IsIdentity = ISNULL(
        COLUMNPROPERTY(
            OBJECT_ID(N'[Conn].[tbl_ClientProcessManager_Dig]'),
            'Id',
            'IsIdentity'
        ), 0
    );

    BEGIN TRANSACTION;

    IF @IsIdentity = 1
    BEGIN
        SET IDENTITY_INSERT [Conn].[tbl_ClientProcessManager_Dig] ON;
        SET @IdentityEnabled = 1;
    END;

    INSERT INTO [Conn].[tbl_ClientProcessManager_Dig]
    (
        [Id],
        [ClientId],
        [ProcessId],
        [ManagerUserId],
        [UserId],
        [Active],
        [CreatedById],
        [CreatedOn],
        [ModifiedById],
        [ModifiedOn]
    )
    SELECT
        S.[Id],
        S.[ClientId],
        S.[ProcessId],
        S.[ManagerUserId],
        S.[UserId],
        S.[Active],
        S.[CreatedById],
        S.[CreatedOn],
        S.[ModifiedById],
        S.[ModifiedOn]
    FROM [SourceDatabaseName].[Conn].[tbl_ClientProcessManager_Dig] AS S
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM [Conn].[tbl_ClientProcessManager_Dig] AS T
        WHERE T.[Id] = S.[Id]
    );

    SET @InsertedCount = @@ROWCOUNT;

    IF @IdentityEnabled = 1
    BEGIN
        SET IDENTITY_INSERT [Conn].[tbl_ClientProcessManager_Dig] OFF;
        SET @IdentityEnabled = 0;
    END;

    COMMIT TRANSACTION;

    SELECT @InsertedCount AS InsertedRecords;

END TRY
BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    IF @IdentityEnabled = 1
    BEGIN
        SET IDENTITY_INSERT [Conn].[tbl_ClientProcessManager_Dig] OFF;
    END;

    THROW;

END CATCH;
GO

INSERT INTO [Conn].[Tbl_OtpIpWhitelist_Dig]
(
    IpAddress,
    Description,
    Active
)
SELECT
    S.IpAddress,
    S.Description,
    S.Active
FROM
(
    VALUES
        ('122.165.251.234', 'Airtel', 1),
        ('115.240.213.106', 'Jio', 1),
        ('14.194.80.254', 'TATA', 1),
        ('122.15.30.194', 'Vodafone', 1)
) AS S (IpAddress, Description, Active)
WHERE NOT EXISTS
(
    SELECT 1
    FROM [Conn].[Tbl_OtpIpWhitelist_Dig] AS T
    WHERE T.IpAddress = S.IpAddress
);

GO

DECLARE @ClientIDs VARCHAR(MAX);

-- Get all active client IDs
SELECT @ClientIDs = STRING_AGG(CONVERT(VARCHAR(MAX), ClientId), ',')
FROM [Conn].[TBL_CLIENT_DETAILS_LIST]
WHERE ISNULL(Active, 0) = 1;

-- Check if the user assignment already exists
IF EXISTS
(
    SELECT 1
    FROM [Conn].[TBL_USER_CLIENT_ASSIGN]
    WHERE UserID = 1
)
BEGIN
    -- Update existing assignment
    UPDATE [Conn].[TBL_USER_CLIENT_ASSIGN]
    SET
        ClientID = @ClientIDs,
        Active = 1
    WHERE UserID = 1;
END
ELSE
BEGIN
    -- Insert new assignment
    INSERT INTO [Conn].[TBL_USER_CLIENT_ASSIGN]
    (
        UserID,
        ClientID,
        Active,
        CreatedBy,
        Createddate
    )
    VALUES
    (
        1,
        @ClientIDs,
        1,
        'System',
        GETDATE()
    );
END;
GO