CREATE TABLE [dbo].[TBL_LMS_MenuLists_Master] (
    [VId]             INT            IDENTITY (1, 1) NOT NULL,
    [Training]        NVARCHAR (100) NULL,
    [ProcessTraining] INT            NULL,
    [Path]            NVARCHAR (500) NULL,
    [VideoId]         NVARCHAR (100) NULL,
    [VFlag]           INT            NULL,
    [OrderId]         INT            NULL,
    [ModuleId]        INT            NULL,
    [ParentId]        INT            NULL,
    [GrandParentId]   INT            NULL,
    [Description]     NVARCHAR (MAX) NULL,
    [IsMail]          INT            NULL,
    [Active]          INT            NULL,
    [IsCompleted]     INT            NULL,
    CONSTRAINT [PK_TBL_LMS_MenuLists_Master] PRIMARY KEY CLUSTERED ([VId] ASC)
);

