CREATE TABLE [dbo].[Tbl_SkillCheck_ThirdAttemptApproval] (
    [ApprovalId]    BIGINT          IDENTITY (1, 1) NOT NULL,
    [CycleId]       BIGINT          NOT NULL,
    [EmployeeId]    INT             NOT NULL,
    [ManagerId]     INT             NULL,
    [RequestedDate] DATETIME2 (0)   CONSTRAINT [DF_SkillCheck_Approval_Requested] DEFAULT (sysdatetime()) NOT NULL,
    [Status]        VARCHAR (20)    CONSTRAINT [DF_SkillCheck_Approval_Status] DEFAULT ('PENDING') NOT NULL,
    [ActionDate]    DATETIME2 (0)   NULL,
    [ActionBy]      INT             NULL,
    [Comments]      NVARCHAR (1000) NULL,
    CONSTRAINT [PK_SkillCheck_Approval] PRIMARY KEY CLUSTERED ([ApprovalId] ASC),
    CONSTRAINT [FK_SkillCheck_Approval_Cycle] FOREIGN KEY ([CycleId]) REFERENCES [dbo].[Tbl_SkillCheck_AssessmentCycle] ([CycleId]),
    CONSTRAINT [UQ_SkillCheck_Approval_Cycle] UNIQUE NONCLUSTERED ([CycleId] ASC)
);

