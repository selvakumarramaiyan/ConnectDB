CREATE TABLE [Conn].[Tbl_Process_Master_Dig] (
    [Id]         INT            IDENTITY (1, 1) NOT NULL,
    [Process]    NVARCHAR (500) NOT NULL,
    [Active]     INT            CONSTRAINT [DF_Tbl_Process_Master_Dig_Active] DEFAULT ((1)) NOT NULL,
    [CreatedOn]  DATETIME       CONSTRAINT [DF_Tbl_Process_Master_Dig_CreatedOn] DEFAULT (getdate()) NOT NULL,
    [CreatedBy]  INT            NOT NULL,
    [ModifiedOn] DATETIME       NULL,
    [ModifiedBy] INT            NULL,
    CONSTRAINT [PK_Tbl_Process_Master_Dig] PRIMARY KEY CLUSTERED ([Id] ASC),
    CONSTRAINT [CK_Tbl_Process_Master_Dig_Active] CHECK ([Active]=(1) OR [Active]=(0))
);


GO
CREATE NONCLUSTERED INDEX [IX_Tbl_Process_Master_Active_Process]
    ON [Conn].[Tbl_Process_Master_Dig]([Active] ASC, [Process] ASC);


GO
CREATE UNIQUE NONCLUSTERED INDEX [UX_Tbl_Process_Master_Dig_Process]
    ON [Conn].[Tbl_Process_Master_Dig]([Process] ASC);

