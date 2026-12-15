CREATE TABLE [Conn].[TBL_CAPA_LOG] (
    [CAPAID]             BIGINT         IDENTITY (1, 1) NOT NULL,
    [ReferenceID]        BIGINT         NULL,
    [IssueType]          VARCHAR (20)   NOT NULL,
    [ErrorCategory]      NVARCHAR (200) NULL,
    [ErrorSubCategory]   NVARCHAR (200) NULL,
    [NoOfErrors]         INT            NOT NULL,
    [ClientId]           INT            NOT NULL,
    [ClientName]         NVARCHAR (250) NOT NULL,
    [ProcessId]          INT            NULL,
    [ProcessName]        NVARCHAR (250) NULL,
    [SubProcessId]       INT            NULL,
    [SubProcessName]     NVARCHAR (250) NULL,
    [ActivityId]         INT            NULL,
    [ActivityName]       NVARCHAR (250) NULL,
    [IssueDate]          DATETIME2 (0)  NOT NULL,
    [IssueDescription]   NVARCHAR (MAX) NULL,
    [CorrectiveAction]   NVARCHAR (MAX) NULL,
    [PreventiveAction]   NVARCHAR (MAX) NULL,
    [Comments]           NVARCHAR (MAX) NULL,
    [Criticality]        VARCHAR (20)   NULL,
    [FrequencyOfIssue]   NVARCHAR (100) NULL,
    [ReportedBy]         NVARCHAR (200) NOT NULL,
    [ProcessorId]        INT            NOT NULL,
    [ProcessorName]      NVARCHAR (250) NULL,
    [IssueCorrectedDate] DATE           NULL,
    [EmployeesAffected]  INT            NULL,
    [Status]             VARCHAR (30)   NOT NULL,
    [CreatedBy]          INT            NULL,
    [CreatedByName]      NVARCHAR (200) NULL,
    [CreatedDate]        DATETIME       CONSTRAINT [DF_CAPA_LOG_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]         INT            NULL,
    [ModifiedByName]     NVARCHAR (200) NULL,
    [ModifiedDate]       DATETIME       NULL,
    [DeletedBy]          INT            NULL,
    [DeletedByName]      NVARCHAR (200) NULL,
    [DeletedDate]        DATETIME       NULL,
    [Active]             BIT            CONSTRAINT [DF_CAPA_LOG_Active] DEFAULT ((1)) NOT NULL,
    [RootCause]          NVARCHAR (MAX) NULL,
    [TaskType]           NVARCHAR (250) NULL,
    PRIMARY KEY CLUSTERED ([CAPAID] ASC)
);




GO
CREATE NONCLUSTERED INDEX [IX_TBL_CAPA_LOG_ClientId]
    ON [Conn].[TBL_CAPA_LOG]([ClientId] ASC);


GO
CREATE NONCLUSTERED INDEX [IX_TBL_CAPA_LOG_IssueDate]
    ON [Conn].[TBL_CAPA_LOG]([IssueDate] ASC);


GO
CREATE NONCLUSTERED INDEX [IX_TBL_CAPA_LOG_Active_Status]
    ON [Conn].[TBL_CAPA_LOG]([Active] ASC, [Status] ASC);

