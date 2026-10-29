CREATE TABLE [dbo].[TBL_Predomain_Question_Ans_Master] (
    [Preid]          INT            IDENTITY (1, 1) NOT NULL,
    [ProcessName]    NVARCHAR (500) NULL,
    [ProcessId]      INT            NULL,
    [SubprocessName] NVARCHAR (500) NULL,
    [SubProcessID]   INT            NULL,
    [Description]    NVARCHAR (MAX) NULL,
    [TypeId]         INT            NULL,
    [Option1]        NVARCHAR (500) NULL,
    [Option2]        NVARCHAR (500) NULL,
    [Option3]        NVARCHAR (500) NULL,
    [Option4]        NVARCHAR (500) NULL,
    [Ans1]           INT            NULL,
    [Ans2]           INT            NULL,
    [Ans3]           INT            NULL,
    [Ans4]           INT            NULL,
    [Active]         INT            NULL,
    CONSTRAINT [PK_TBL_Predomain_Question_Ans_Master] PRIMARY KEY CLUSTERED ([Preid] ASC)
);

