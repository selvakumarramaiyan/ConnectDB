CREATE TABLE [BenRec].[TBL_Insert_PDF] (
    [UId]          INT            IDENTITY (1, 1) NOT NULL,
    [PMId]         INT            NULL,
    [PDFName]      NVARCHAR (600) NULL,
    [PDFPath]      NVARCHAR (600) NULL,
    [UploadedDate] DATE           NULL,
    [CSVName]      NVARCHAR (600) NULL,
    [CSVPath]      NVARCHAR (600) NULL,
    [CreatedDate]  DATETIME       NULL,
    [Active]       INT            NULL,
    CONSTRAINT [PK_TBL_Insert_PDF] PRIMARY KEY CLUSTERED ([UId] ASC)
);

