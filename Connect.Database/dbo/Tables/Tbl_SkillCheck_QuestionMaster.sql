CREATE TABLE [dbo].[Tbl_SkillCheck_QuestionMaster] (
    [QuestionId]     INT             IDENTITY (1, 1) NOT NULL,
    [ClientId]       INT             NOT NULL,
    [ClientName]     NVARCHAR (250)  NOT NULL,
    [ProcessId]      INT             NOT NULL,
    [ProcessName]    NVARCHAR (250)  NOT NULL,
    [SubProcessId]   INT             NOT NULL,
    [SubProcessName] NVARCHAR (250)  NOT NULL,
    [QuestionText]   NVARCHAR (MAX)  NOT NULL,
    [Option1]        NVARCHAR (1000) NOT NULL,
    [Option2]        NVARCHAR (1000) NOT NULL,
    [Option3]        NVARCHAR (1000) NOT NULL,
    [Option4]        NVARCHAR (1000) NOT NULL,
    [CorrectOption]  TINYINT         NOT NULL,
    [Active]         BIT             CONSTRAINT [DF_SkillCheck_QM_Active] DEFAULT ((1)) NOT NULL,
    [CreatedBy]      INT             NULL,
    [CreatedDate]    DATETIME2 (0)   CONSTRAINT [DF_SkillCheck_QM_Created] DEFAULT (sysdatetime()) NOT NULL,
    [UpdatedBy]      INT             NULL,
    [UpdatedDate]    DATETIME2 (0)   NULL,
    [TypeId]         INT             CONSTRAINT [DF_SkillCheck_QM_TypeId] DEFAULT ((3)) NOT NULL,
    CONSTRAINT [PK_SkillCheck_QuestionMaster] PRIMARY KEY CLUSTERED ([QuestionId] ASC),
    CONSTRAINT [CK_SkillCheck_QM_CorrectOption] CHECK ([CorrectOption]>=(1) AND [CorrectOption]<=(4))
);

