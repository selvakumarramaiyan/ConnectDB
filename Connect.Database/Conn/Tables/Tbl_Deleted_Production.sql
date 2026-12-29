CREATE TABLE [Conn].[Tbl_Deleted_Production] (
    [Bid]          INT            IDENTITY (1, 1) NOT NULL,
    [ProdID]       INT            NULL,
    [ClientId]     NVARCHAR (500) NULL,
    [Process]      NVARCHAR (50)  NULL,
    [Subprocess]   NVARCHAR (50)  NULL,
    [EmailSubject] NVARCHAR (500) NULL,
    [ProcessedBy]  NVARCHAR (50)  NULL,
    [Deleteby]     NVARCHAR (50)  NULL,
    [DeleteDate]   NVARCHAR (50)  NULL,
    [Active]       INT            NULL,
    CONSTRAINT [PK_Tbl_Deleted_Production] PRIMARY KEY CLUSTERED ([Bid] ASC)
);

