CREATE TABLE [Conn].[TBL_USER_PROCESS_ASSIGN] (
    [ID]              INT           IDENTITY (1, 1) NOT NULL,
    [EmpID]           VARCHAR (50)  NOT NULL,
    [UserID]          VARCHAR (50)  NOT NULL,
    [ClientID]        INT           NOT NULL,
    [ClientName]      VARCHAR (200) NOT NULL,
    [ProcessAssigned] VARCHAR (MAX) NOT NULL,
    [Active]          BIT           DEFAULT ((1)) NOT NULL,
    [CreatedDate]     DATETIME      NULL,
    [CreatedBy]       VARCHAR (50)  NULL,
    [UpdatedDate]     DATETIME      NULL,
    [UpdatedBy]       VARCHAR (50)  NULL,
    PRIMARY KEY CLUSTERED ([ID] ASC)
);

