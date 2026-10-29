CREATE TABLE [dbo].[Tbl_SkillCheck_AuditLog] (
    [AuditId]      BIGINT          IDENTITY (1, 1) NOT NULL,
    [EmployeeId]   INT             NULL,
    [CycleId]      BIGINT          NULL,
    [AttemptId]    BIGINT          NULL,
    [EventType]    VARCHAR (80)    NOT NULL,
    [EventDetails] NVARCHAR (2000) NULL,
    [CreatedBy]    INT             NULL,
    [CreatedDate]  DATETIME2 (0)   CONSTRAINT [DF_SkillCheck_Audit_Created] DEFAULT (sysdatetime()) NOT NULL,
    CONSTRAINT [PK_SkillCheck_Audit] PRIMARY KEY CLUSTERED ([AuditId] ASC)
);

