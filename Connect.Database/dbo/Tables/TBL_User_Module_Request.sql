CREATE TABLE [dbo].[TBL_User_Module_Request] (
    [UId]                  INT            IDENTITY (1, 1) NOT NULL,
    [EmpId]                VARCHAR (50)   NULL,
    [EmpName]              VARCHAR (500)  NULL,
    [UserID]               INT            NULL,
    [VId]                  INT            NULL,
    [ModuleName]           VARCHAR (500)  NULL,
    [ReportingManagerID]   INT            NULL,
    [ReportingManagerName] VARCHAR (500)  NULL,
    [StatusID]             INT            NULL,
    [Status]               VARCHAR (50)   CONSTRAINT [DF_User_Module_Request_Status] DEFAULT ('Open') NULL,
    [AdminStatus]          INT            NULL,
    [LMSAdminID]           INT            NULL,
    [LMSAdminName]         NVARCHAR (500) NULL,
    [RequestedDate]        DATETIME       NULL,
    [ApprovedDate]         DATETIME       NULL,
    [Active]               INT            NULL,
    CONSTRAINT [PK__TBL_User__C5DF235B2AAC59EB] PRIMARY KEY CLUSTERED ([UId] ASC)
);

