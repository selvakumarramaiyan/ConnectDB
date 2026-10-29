CREATE TABLE [dbo].[TBL_Video_Gallery] (
    [Tid]          INT            IDENTITY (1, 1) NOT NULL,
    [Process]      NVARCHAR (500) NULL,
    [ProcessId]    INT            NULL,
    [SubProcess]   NVARCHAR (500) NULL,
    [SubProcessId] INT            NULL,
    [Filename]     NVARCHAR (MAX) NULL,
    [URL]          NVARCHAR (MAX) NULL,
    [Active]       INT            NULL,
    CONSTRAINT [PK_TBL_Video_Gallery] PRIMARY KEY CLUSTERED ([Tid] ASC)
);

