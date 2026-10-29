CREATE TABLE [dbo].[TBL_Result_Details_History] (
    [UId]            INT            IDENTITY (1, 1) NOT NULL,
    [RId]            INT            NOT NULL,
    [UserID]         INT            NOT NULL,
    [Process]        INT            NULL,
    [ProcessName]    NVARCHAR (500) NULL,
    [Subprocess]     INT            NOT NULL,
    [SubprocessName] NVARCHAR (500) NULL,
    [Mark]           REAL           NULL,
    [Total]          REAL           NOT NULL,
    [Attempt]        INT            NULL,
    [Award]          NVARCHAR (20)  NULL,
    [Status]         NVARCHAR (50)  NULL,
    [EmpId]          NVARCHAR (50)  NOT NULL,
    [EmpName]        NVARCHAR (500) NOT NULL,
    [CreatedDate]    DATETIME       NULL,
    [Active]         INT            NOT NULL,
    CONSTRAINT [PK_TBL_Result_Details_History_UId] PRIMARY KEY CLUSTERED ([UId] ASC)
);

