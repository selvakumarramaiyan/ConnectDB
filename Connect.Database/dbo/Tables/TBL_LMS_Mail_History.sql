CREATE TABLE [dbo].[TBL_LMS_Mail_History] (
    [HId]                  INT           IDENTITY (1, 1) NOT NULL,
    [UserId]               INT           NULL,
    [EmpId]                VARCHAR (50)  NULL,
    [EmpName]              VARCHAR (500) NULL,
    [Description]          VARCHAR (500) NULL,
    [From]                 VARCHAR (100) NULL,
    [To]                   VARCHAR (100) NULL,
    [CarbonCopy]           VARCHAR (100) NULL,
    [ReportingManagerID]   INT           NULL,
    [ReportingManagerName] VARCHAR (500) NULL,
    [ProcessDate]          DATETIME      NULL,
    [Active]               INT           NULL,
    CONSTRAINT [PK__TBL_LMS___C75515478227345A] PRIMARY KEY CLUSTERED ([HId] ASC)
);

