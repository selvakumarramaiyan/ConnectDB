CREATE TABLE [dbo].[TBL_LMS_MenuLists_Users] (
    [UniqueId]        INT            IDENTITY (1, 1) NOT NULL,
    [VId]             INT            NULL,
    [UserId]          INT            NULL,
    [Training]        NVARCHAR (100) NULL,
    [ProcessTraining] INT            NULL,
    [Path]            NCHAR (500)    NULL,
    [VideoId]         NCHAR (100)    NULL,
    [VFlag]           INT            NULL,
    [OrderId]         INT            NULL,
    [ModuleId]        INT            NULL,
    [ParentId]        INT            NULL,
    [GrandParentId]   INT            NULL,
    [Description]     NVARCHAR (MAX) NULL,
    [Active]          INT            NULL,
    [AssignDate]      DATE           NULL,
    [AssignTime]      TIME (7)       NULL,
    [IsMail]          INT            NULL,
    [IsCompleted]     INT            NULL,
    CONSTRAINT [PK_TBL_LMS_MenuLists_Users] PRIMARY KEY CLUSTERED ([UniqueId] ASC)
);

