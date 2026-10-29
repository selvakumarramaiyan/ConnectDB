CREATE TABLE [dbo].[Tbl_SkillCheck_AssessmentCycle] (
    [CycleId]        BIGINT         IDENTITY (1, 1) NOT NULL,
    [EmployeeId]     INT            NOT NULL,
    [ClientId]       INT            NOT NULL,
    [ClientName]     NVARCHAR (250) NOT NULL,
    [ProcessId]      INT            NOT NULL,
    [ProcessName]    NVARCHAR (250) NOT NULL,
    [SubProcessId]   INT            NOT NULL,
    [SubProcessName] NVARCHAR (250) NOT NULL,
    [CycleMonth]     TINYINT        NOT NULL,
    [CycleYear]      SMALLINT       NOT NULL,
    [OpenDate]       DATE           NOT NULL,
    [CompletionDate] DATETIME2 (0)  NULL,
    [NextOpenDate]   DATE           NULL,
    [Status]         VARCHAR (40)   CONSTRAINT [DF_SkillCheck_Cycle_Status] DEFAULT ('OPEN') NOT NULL,
    [FinalScore]     INT            NULL,
    [FinalResult]    VARCHAR (10)   NULL,
    [CreatedDate]    DATETIME2 (0)  CONSTRAINT [DF_SkillCheck_Cycle_Created] DEFAULT (sysdatetime()) NOT NULL,
    [ModifiedDate]   DATETIME2 (0)  NULL,
    CONSTRAINT [PK_SkillCheck_Cycle] PRIMARY KEY CLUSTERED ([CycleId] ASC),
    CONSTRAINT [CK_SkillCheck_Cycle_Month] CHECK ([CycleMonth]>=(1) AND [CycleMonth]<=(12)),
    CONSTRAINT [UQ_SkillCheck_Cycle] UNIQUE NONCLUSTERED ([EmployeeId] ASC, [ClientId] ASC, [ProcessId] ASC, [SubProcessId] ASC, [CycleMonth] ASC, [CycleYear] ASC)
);

