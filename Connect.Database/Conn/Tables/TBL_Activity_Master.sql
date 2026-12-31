CREATE TABLE [Conn].[TBL_Activity_Master] (
    [AId]              INT           IDENTITY (1, 1) NOT NULL,
    [CID]              INT           NULL,
    [PID]              INT           NULL,
    [SPID]             INT           NULL,
    [ActivityId]       INT           NULL,
    [ActivityName]     VARCHAR (MAX) NULL,
    [Active]           INT           NULL,
    [AddedById]        INT           NULL,
    [AddedDate]        DATETIME2 (0) NULL,
    [UpdatedById]      INT           NULL,
    [UpdatedDate]      DATETIME2 (0) NULL,
    [Frequency]        VARCHAR (500) NULL,
    [Description]      VARCHAR (MAX) NULL,
    [Eff_Date]         DATETIME      NULL,
    [SLA_TAT]          VARCHAR (500) NULL,
    [SLA_Accuracy]     DECIMAL (18)  NULL,
    [IsStdTime]        INT           NULL,
    [Std_Time]         VARCHAR (50)  NULL,
    [FTE]              VARCHAR (500) NULL,
    [BulkTime]         INT           NULL,
    [Audit_Billing]    INT           NULL,
    [ClientSPOC_One]   VARCHAR (500) NULL,
    [ClientSPOC_Two]   VARCHAR (500) NULL,
    [ClientSPOC_Three] VARCHAR (500) NULL,
    [TermDate]         DATETIME2 (0) NULL,
    [ClientSPOC]       INT           NULL,
    CONSTRAINT [PK_TBL_Activity_Master] PRIMARY KEY CLUSTERED ([AId] ASC)
);






GO
CREATE NONCLUSTERED INDEX [IX_ACTIVITY_CID_SPID_ACTIVE]
    ON [Conn].[TBL_Activity_Master]([CID] ASC, [SPID] ASC, [Active] ASC)
    INCLUDE([ActivityId], [ActivityName]);


GO
CREATE NONCLUSTERED INDEX [IX_ACTIVITY_ActivityID]
    ON [Conn].[TBL_Activity_Master]([ActivityId] ASC);

