CREATE TABLE [Conn].[TBL_PRODUCTION] (
    [ProductionID]                 INT             IDENTITY (1, 1) NOT NULL,
    [Client_ID]                    INT             NULL,
    [User_ID]                      INT             NULL,
    [PrevProdID]                   INT             NULL,
    [Received_date]                DATETIME        NULL,
    [Processed_date]               DATETIME        NULL,
    [Process]                      VARCHAR (MAX)   NULL,
    [SubProcess]                   VARCHAR (MAX)   NULL,
    [Client_Name_Email_Subject]    VARCHAR (MAX)   NULL,
    [Count]                        INT             NULL,
    [Start_Time]                   VARCHAR (50)    NULL,
    [End_Time]                     VARCHAR (50)    NULL,
    [Process_time]                 VARCHAR (50)    NULL,
    [Status]                       VARCHAR (MAX)   NULL,
    [Processed_By]                 VARCHAR (MAX)   NULL,
    [Process_Comments]             VARCHAR (MAX)   NULL,
    [QC_Start]                     VARCHAR (MAX)   NULL,
    [QC_End]                       VARCHAR (MAX)   NULL,
    [QC_Time]                      VARCHAR (50)    NULL,
    [QC_Createdby]                 VARCHAR (50)    NULL,
    [Issue_Description]            VARCHAR (MAX)   NULL,
    [QC_Createddate]               DATETIME        NULL,
    [Audit_Error]                  VARCHAR (50)    NULL,
    [Audit_Error_Count]            INT             NULL,
    [Audit_Status]                 VARCHAR (50)    NULL,
    [Audit_Pause_Comments]         VARCHAR (100)   NULL,
    [AuditPrevProdID]              VARCHAR (MAX)   NULL,
    [Root_Cause]                   VARCHAR (MAX)   NULL,
    [Corrective_Preventive_Action] VARCHAR (MAX)   NULL,
    [Corrected_On]                 VARCHAR (50)    NULL,
    [No_of_Errors]                 VARCHAR (50)    NULL,
    [Internal_Error]               VARCHAR (50)    NULL,
    [External_Error]               VARCHAR (50)    NULL,
    [No_of_Employee_Affected]      VARCHAR (50)    NULL,
    [Comments]                     VARCHAR (MAX)   NULL,
    [Active]                       BIT             NULL,
    [Createdby]                    VARCHAR (50)    NULL,
    [Createddate]                  DATETIME        NULL,
    [Insured_Payroll_Date]         DATETIME        NULL,
    [EE_Name]                      VARCHAR (MAX)   NULL,
    [File_Name]                    VARCHAR (MAX)   NULL,
    [Queries]                      VARCHAR (MAX)   NULL,
    [Task_Type]                    VARCHAR (250)   NULL,
    [BDM]                          VARCHAR (300)   NULL,
    [Estimated_Payroll]            DECIMAL (18, 2) NULL,
    [SP_Std_Time]                  VARCHAR (MAX)   NULL,
    [Audit_Count]                  INT             NULL,
    [Agency]                       INT             NULL,
    [QC_Date]                      DATETIME        NULL,
    [Process_Min]                  INT             NULL,
    [Std_Min]                      INT             NULL,
    [Activity_ID]                  VARCHAR (50)    NULL,
    [PracticeArea]                 VARCHAR (100)   NULL,
    [Shift]                        VARCHAR (20)    NULL,
    [Process_Min_Decimal]          DECIMAL (18, 2) NULL,
    CONSTRAINT [PK_TBL_PRODUCTION] PRIMARY KEY CLUSTERED ([ProductionID] ASC)
);








GO
CREATE NONCLUSTERED INDEX [IDX_PROD_QC]
    ON [Conn].[TBL_PRODUCTION]([QC_Createdby] ASC);


GO
CREATE NONCLUSTERED INDEX [IDX_PROD_DATE]
    ON [Conn].[TBL_PRODUCTION]([Processed_date] ASC);


GO
CREATE NONCLUSTERED INDEX [IDX_PROD_CLIENT]
    ON [Conn].[TBL_PRODUCTION]([Client_ID] ASC);


GO
CREATE NONCLUSTERED INDEX [INDEX_PROD_ClientIDProcessDateNBY]
    ON [Conn].[TBL_PRODUCTION]([Active] ASC)
    INCLUDE([Client_ID], [Processed_date], [Processed_By]);


GO
CREATE NONCLUSTERED INDEX [NonClutster_TBL_PRODUCTION_Active]
    ON [Conn].[TBL_PRODUCTION]([Active] ASC)
    INCLUDE([Client_ID], [Processed_date], [Count], [Processed_By], [Process_Min]);


GO
CREATE NONCLUSTERED INDEX [<Name of Missing Index, sysname,>]
    ON [Conn].[TBL_PRODUCTION]([Client_ID] ASC, [Active] ASC)
    INCLUDE([Processed_date], [Process], [SubProcess], [Process_Min]);


GO
CREATE NONCLUSTERED INDEX [IX_TBL_PRODUCTION_Grid_ClientDate_Dig]
    ON [Conn].[TBL_PRODUCTION]([Client_ID] ASC, [Active] ASC, [Processed_date] ASC)
    INCLUDE([Processed_By], [QC_Createdby], [Process], [SubProcess], [Status]);


GO
CREATE NONCLUSTERED INDEX [IX_TBL_PRODUCTION_QCReport]
    ON [Conn].[TBL_PRODUCTION]([QC_Createddate] ASC, [QC_Createdby] ASC)
    INCLUDE([Active], [QC_Time]) WHERE ([Active]=(1) AND [QC_CreatedBy] IS NOT NULL);


GO
CREATE NONCLUSTERED INDEX [IX_TBL_PRODUCTION_Report_DateClient]
    ON [Conn].[TBL_PRODUCTION]([Active] ASC, [Processed_date] ASC, [Client_ID] ASC, [QC_Createdby] ASC)
    INCLUDE([ProductionID], [Received_date], [Activity_ID], [EE_Name], [Client_Name_Email_Subject], [Start_Time], [End_Time], [Process_time], [Process_Comments], [Status], [QC_Start], [QC_End], [QC_Time], [Audit_Error], [Audit_Error_Count], [Issue_Description], [Audit_Status], [Count]);

