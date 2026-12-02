CREATE TABLE [LHub].[TBL_TDS_Menulists_Master] (
    [VId]             INT            IDENTITY (1, 1) NOT NULL,
    [Training]        NVARCHAR (100) NULL,
    [ProcessTraining] INT            NULL,
    [Path]            NVARCHAR (500) NULL,
    [VideoId]         NVARCHAR (100) NULL,
    [VFlag]           INT            NULL,
    [OrderId]         INT            NULL,
    [ModuleId]        INT            NULL,
    [ParentId]        INT            NULL,
    [Active]          INT            NULL,
    CONSTRAINT [PK_TBL_TDS_Menulists_Master] PRIMARY KEY CLUSTERED ([VId] ASC)
);

