CREATE TABLE [dbo].[TBL_Security_Protocol_Master] (
    [VId]                 INT            IDENTITY (1, 1) NOT NULL,
    [Training]            NVARCHAR (100) NULL,
    [Path]                NVARCHAR (500) NULL,
    [VideoId]             NVARCHAR (100) NULL,
    [VFlag]               INT            NULL,
    [OrderId]             INT            NULL,
    [ModuleId]            INT            NULL,
    [ParentId]            INT            NULL,
    [Description]         NVARCHAR (MAX) NULL,
    [IsMail]              INT            NULL,
    [IsAppLocked]         BIT            NULL,
    [IsRefresherRequired] BIT            NULL,
    [Active]              INT            NULL,
    [IsCompleted]         INT            NULL,
    CONSTRAINT [PK_TBL_Security_Protocol_Master] PRIMARY KEY CLUSTERED ([VId] ASC)
);

