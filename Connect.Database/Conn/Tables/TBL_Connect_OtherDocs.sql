CREATE TABLE [Conn].[TBL_Connect_OtherDocs] (
    [ODSID]         INT            IDENTITY (1, 1) NOT NULL,
    [CID]           INT            NULL,
    [Client]        NVARCHAR (500) NULL,
    [OtherDocs]     NVARCHAR (MAX) NULL,
    [OtherDocsPath] NVARCHAR (MAX) NULL,
    [CreatedDate]   DATETIME2 (0)  NULL,
    [CreatedByID]   INT            NULL,
    [CreatedByName] NVARCHAR (500) NULL,
    [UpdatedDate]   DATETIME2 (0)  NULL,
    [UpdatedByID]   INT            NULL,
    [UpdatedByName] NVARCHAR (500) NULL,
    [TermDate]      DATETIME2 (0)  NULL,
    [Active]        INT            NULL,
    CONSTRAINT [PK_TBL_Connect_OtherDocs] PRIMARY KEY CLUSTERED ([ODSID] ASC)
);

