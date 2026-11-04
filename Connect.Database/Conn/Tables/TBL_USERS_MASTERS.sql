CREATE TABLE [Conn].[TBL_USERS_MASTERS] (
    [User_ID]            INT            IDENTITY (1, 1) NOT NULL,
    [Username]           VARCHAR (MAX)  NULL,
    [Password]           VARCHAR (MAX)  NULL,
    [First_Name]         VARCHAR (MAX)  NULL,
    [Last_Name]          VARCHAR (MAX)  NULL,
    [Title]              VARCHAR (MAX)  NULL,
    [Email]              VARCHAR (MAX)  NULL,
    [Phone]              VARCHAR (MAX)  NULL,
    [Reporting_manager]  VARCHAR (MAX)  NULL,
    [Is_Manager]         VARCHAR (MAX)  NULL,
    [Notification_Email] VARCHAR (MAX)  NULL,
    [Role_Id]            INT            NULL,
    [Active]             BIT            NULL,
    [Createdby]          VARCHAR (MAX)  NULL,
    [Createddate]        DATETIME       NULL,
    [UpdatedBy]          VARCHAR (MAX)  NULL,
    [Updateddate]        DATETIME       NULL,
    [Login_Status]       BIT            NULL,
    [Location]           VARCHAR (500)  NULL,
    [PerUnit]            FLOAT (53)     NULL,
    [PA]                 NVARCHAR (500) NULL,
    [Photo]              NVARCHAR (MAX) NULL,
    [DOJ]                DATE           NULL,
    [ShiftType]          VARCHAR (50)   NULL,
    [SuperManager]       INT            NULL,
    [IsMIS]              BIT            NULL,
    [Entity]             VARCHAR (50)   NULL,
    [IsSPLI]             BIT            NULL,
    [RoleName]           VARCHAR (200)  NULL,
    [IsMFA]              BIT            CONSTRAINT [DF_TBL_USERS_MASTERS_IsMFA] DEFAULT ((0)) NOT NULL,
    [PwdModifiedOn]      DATETIME       NULL,
    [TextNotify]         BIT            CONSTRAINT [DF_TBL_USERS_MASTERS_TextNotify] DEFAULT ((0)) NULL,
    [EmailNotify]        BIT            CONSTRAINT [DF_TBL_USERS_MASTERS_EmailNotify] DEFAULT ((0)) NULL,
    [CountryCode]        VARCHAR (5)    NULL,
    CONSTRAINT [PK_TBL_USERS_MASTERS] PRIMARY KEY CLUSTERED ([User_ID] ASC)
);


GO
CREATE NONCLUSTERED INDEX [IX_USERS_UserID]
    ON [Conn].[TBL_USERS_MASTERS]([User_ID] ASC);

