CREATE TABLE [Conn].[TBL_MSA] (
    [MSAID]         INT            IDENTITY (1, 1) NOT NULL,
    [CID]           INT            NULL,
    [Client]        NVARCHAR (500) NULL,
    [MSA]           NVARCHAR (MAX) NULL,
    [MSAPath]       NVARCHAR (MAX) NULL,
    [CreatedDate]   DATE           NULL,
    [CreatedByID]   INT            NULL,
    [CreatedByName] NVARCHAR (500) NULL,
    [UpdatedDate]   DATE           NULL,
    [UpdatedByID]   INT            NULL,
    [UpdatedByName] NVARCHAR (500) NULL,
    [TermDate]      DATE           NULL,
    [Active]        INT            NULL,
    CONSTRAINT [PK_TBL_MSA] PRIMARY KEY CLUSTERED ([MSAID] ASC)
);

