CREATE TABLE [dbo].[TBL_CAPA_TASK_TYPE_MASTER] (
    [TaskTypeId] INT            IDENTITY (1, 1) NOT NULL,
    [ClientId]   INT            NOT NULL,
    [TaskType]   NVARCHAR (250) NOT NULL,
    [SortOrder]  INT            NULL,
    [Active]     BIT            CONSTRAINT [DF_CAPA_TASK_TYPE_Active] DEFAULT ((1)) NOT NULL,
    PRIMARY KEY CLUSTERED ([TaskTypeId] ASC)
);

