CREATE TABLE [dbo].[TBL_TDS_Result_Details] (
    [RId]            INT            IDENTITY (1, 1) NOT NULL,
    [UserID]         INT            NULL,
    [Process]        INT            NULL,
    [ProcessName]    NVARCHAR (500) NULL,
    [Subprocess]     INT            NULL,
    [SubprocessName] NVARCHAR (500) NULL,
    [Mark]           REAL           NULL,
    [Total]          REAL           NULL,
    [Attempt]        INT            NULL,
    [Status]         NVARCHAR (50)  NULL,
    [EmpId]          NVARCHAR (50)  NULL,
    [Empname]        NVARCHAR (500) NULL,
    [FilePath]       NVARCHAR (MAX) NULL,
    [CreatedDate]    DATETIME       NULL,
    [Active]         INT            NULL
);

