CREATE TABLE [dbo].[Tbl_Process_Master_Dig] (
    [Id]         INT            IDENTITY (1, 1) NOT NULL,
    [Process]    NVARCHAR (500) NOT NULL,
    [Active]     INT            NOT NULL CONSTRAINT [DF_Tbl_Process_Master_Dig_Active] DEFAULT (1),
    [CreatedOn]  DATETIME       NOT NULL CONSTRAINT [DF_Tbl_Process_Master_Dig_CreatedOn] DEFAULT (GETDATE()),
    [CreatedBy]  INT            NOT NULL,
    [ModifiedOn] DATETIME       NULL,
    [ModifiedBy] INT            NULL,
    CONSTRAINT [PK_Tbl_Process_Master_Dig] PRIMARY KEY CLUSTERED ([Id] ASC),
    CONSTRAINT [CK_Tbl_Process_Master_Dig_Active] CHECK ([Active] IN (0, 1))
);
GO

-- Process names are unique, matching the duplicate check in the service.
-- This also stops two simultaneous requests from adding the same name.
CREATE UNIQUE NONCLUSTERED INDEX [UX_Tbl_Process_Master_Dig_Process]
    ON [dbo].[Tbl_Process_Master_Dig] ([Process] ASC);
GO

-- Supports the list query (active rows, ordered by name).
CREATE NONCLUSTERED INDEX [IX_Tbl_Process_Master_Active_Process]
    ON [dbo].[Tbl_Process_Master_Dig] ([Active] ASC, [Process] ASC);
GO

