CREATE TABLE [dbo].[tbl_PRS_Details] (
    [ProductionID]      INT             IDENTITY (1, 1) NOT NULL,
    [Client_ID]         INT             NULL,
    [Received_date]     DATETIME        NULL,
    [Processed_date]    DATETIME        NULL,
    [Client_Name]       VARCHAR (MAX)   NULL,
    [Task_Type]         VARCHAR (150)   NULL,
    [Assigned_By]       VARCHAR (250)   NULL,
    [BDM]               INT             NULL,
    [Agency]            INT             NULL,
    [SubAgency]         VARCHAR (50)    NULL,
    [Estimated_Payroll] DECIMAL (18, 2) NULL,
    [Start_Time]        VARCHAR (50)    NULL,
    [End_Time]          VARCHAR (50)    NULL,
    [Process_time]      VARCHAR (50)    NULL,
    [Status]            VARCHAR (MAX)   NULL,
    [Processed_By]      VARCHAR (MAX)   NULL,
    [Process_Comments]  VARCHAR (MAX)   NULL,
    [QC_Start]          VARCHAR (50)    NULL,
    [QC_End]            VARCHAR (50)    NULL,
    [QC_Time]           VARCHAR (50)    NULL,
    [Internal_Error]    INT             NULL,
    [External_Error]    INT             NULL,
    [QC_Date]           DATETIME        NULL,
    [QC_Comments]       VARCHAR (MAX)   NULL,
    [QC_Createdby]      VARCHAR (50)    NULL,
    [QC_Createddate]    DATETIME        NULL,
    [Active]            BIT             NULL,
    [Createdby]         VARCHAR (50)    NULL,
    [Createddate]       DATETIME        NULL,
    [SubType]           VARCHAR (150)   NULL,
    [Manager_Status]    INT             NULL,
    [Process_Min]       INT             NULL,
    [Std_Min]           VARCHAR (50)    NULL,
    CONSTRAINT [PK_tbl_PRS_Details] PRIMARY KEY CLUSTERED ([ProductionID] ASC)
);


GO
CREATE NONCLUSTERED INDEX [<Name of Missing Index, sysname,>]
    ON [dbo].[tbl_PRS_Details]([Client_ID] ASC, [Active] ASC)
    INCLUDE([Processed_date], [Task_Type], [Process_Min]);

