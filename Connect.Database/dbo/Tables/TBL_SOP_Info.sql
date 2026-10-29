CREATE TABLE [dbo].[TBL_SOP_Info] (
    [SId]          INT            IDENTITY (1, 1) NOT NULL,
    [CompiledId]   INT            NULL,
    [ClientName]   NVARCHAR (500) NULL,
    [Process]      NVARCHAR (500) NULL,
    [SubProcess]   NVARCHAR (500) NULL,
    [SOPList]      NVARCHAR (MAX) NULL,
    [SOPPath]      NVARCHAR (MAX) NULL,
    [UploadedDate] DATETIME       NULL,
    [Active]       INT            NULL,
    PRIMARY KEY CLUSTERED ([SId] ASC)
);

