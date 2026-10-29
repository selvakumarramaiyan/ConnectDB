CREATE TABLE [dbo].[TBL_BILLING_DETAILS] (
    [FileId]      INT            IDENTITY (1, 1) NOT NULL,
    [ClientID]    INT            NULL,
    [FileName]    NVARCHAR (200) NULL,
    [FileSize]    FLOAT (53)     NULL,
    [FileType]    NVARCHAR (200) NULL,
    [FilePath]    NVARCHAR (300) NULL,
    [BillMonth]   INT            NULL,
    [BillYear]    INT            NULL,
    [InvoiceNo]   NVARCHAR (500) NULL,
    [Amount]      REAL           NULL,
    [Status]      INT            NULL,
    [CreatedDate] NVARCHAR (100) NULL,
    [CreatedBy]   NVARCHAR (50)  NULL,
    [Active]      INT            NULL,
    CONSTRAINT [PK_TBL_BILLING_DETAILS] PRIMARY KEY CLUSTERED ([FileId] ASC)
);

