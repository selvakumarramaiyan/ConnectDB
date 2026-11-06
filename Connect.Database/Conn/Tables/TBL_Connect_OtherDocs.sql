CREATE TABLE [Conn].[TBL_Connect_OtherDocs] (
    [ODSID]         INT            IDENTITY (1, 1) NOT NULL,
    [CID]           INT            NULL,
    [Client]        NVARCHAR (500) NULL,
    [OtherDocs]     NVARCHAR (MAX) NULL,
    [OtherDocsPath] NVARCHAR (MAX) NULL,
    [CreatedDate]   DATE           NULL,
    [CreatedByID]   INT            NULL,
    [CreatedByName] NVARCHAR (500) NULL,
    [UpdatedDate]   DATE           NULL,
    [UpdatedByID]   INT            NULL,
    [UpdatedByName] NVARCHAR (500) NULL,
    [TermDate]      DATE           NULL,
    [Active]        INT            NULL,
    CONSTRAINT [PK_TBL_Connect_OtherDocs] PRIMARY KEY CLUSTERED ([ODSID] ASC)
);

