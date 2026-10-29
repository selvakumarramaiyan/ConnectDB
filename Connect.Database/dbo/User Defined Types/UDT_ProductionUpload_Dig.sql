CREATE TYPE [dbo].[UDT_ProductionUpload_Dig] AS TABLE (
    [RowNumber]                 INT             NOT NULL,
    [Received_date]             DATETIME        NOT NULL,
    [Processed_date]            DATETIME        NOT NULL,
    [Process]                   VARCHAR (MAX)   NOT NULL,
    [SubProcess]                VARCHAR (MAX)   NOT NULL,
    [EE_Name]                   VARCHAR (MAX)   NULL,
    [Client_Name_Email_Subject] VARCHAR (MAX)   NULL,
    [Count]                     INT             NOT NULL,
    [Status]                    VARCHAR (MAX)   NULL,
    [Start_Time]                VARCHAR (50)    NOT NULL,
    [End_Time]                  VARCHAR (50)    NOT NULL,
    [Process_time]              VARCHAR (50)    NOT NULL,
    [Processed_By]              VARCHAR (50)    NOT NULL,
    [Process_Comments]          VARCHAR (MAX)   NULL,
    [Activity_ID]               VARCHAR (50)    NOT NULL,
    [Process_Min]               INT             NOT NULL,
    [Process_Min_Decimal]       DECIMAL (18, 2) NOT NULL);

