CREATE TABLE [dbo].[TBL_Result_Details] (
    [RId]            INT            IDENTITY (1, 1) NOT NULL,
    [UserID]         INT            NULL,
    [Process]        INT            NULL,
    [ProcessName]    NVARCHAR (500) NULL,
    [Subprocess]     INT            NULL,
    [SubprocessName] NVARCHAR (500) NULL,
    [Mark]           REAL           NULL,
    [Total]          REAL           NULL,
    [Attempt]        INT            NULL,
    [Award]          NVARCHAR (20)  NULL,
    [Status]         NVARCHAR (50)  NULL,
    [EmpId]          NVARCHAR (50)  NULL,
    [EmpName]        NVARCHAR (500) NULL,
    [Filepath]       NVARCHAR (MAX) NULL,
    [CreatedDate]    DATETIME       NULL,
    [PathHide]       INT            CONSTRAINT [DF_ResultDts_PathHide] DEFAULT ((1)) NULL,
    [Active]         INT            NULL,
    CONSTRAINT [PK_TBL_Result_Details] PRIMARY KEY CLUSTERED ([RId] ASC)
);

