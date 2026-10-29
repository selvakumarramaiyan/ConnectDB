CREATE TABLE [dbo].[TBL_Process_TermDate] (
    [TDID]       INT            IDENTITY (1, 1) NOT NULL,
    [CompiledID] INT            NULL,
    [ClientID]   INT            NULL,
    [Process]    NVARCHAR (500) NULL,
    [TermDate]   DATE           NULL,
    [Active]     INT            NULL,
    CONSTRAINT [PK_TBL_Process_TermDate] PRIMARY KEY CLUSTERED ([TDID] ASC)
);

