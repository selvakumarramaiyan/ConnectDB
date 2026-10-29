CREATE TABLE [dbo].[TBL_Subprocess_Video_Library] (
    [Vid]             INT            IDENTITY (1, 1) NOT NULL,
    [Training]        NVARCHAR (MAX) NULL,
    [ProcessTraining] INT            NULL,
    [Path]            NVARCHAR (MAX) NULL,
    [VideoId]         NVARCHAR (100) NULL,
    [VFlag]           INT            NULL,
    [Active]          INT            NULL,
    CONSTRAINT [PK_TBL_Subprocess_Video_Library] PRIMARY KEY CLUSTERED ([Vid] ASC)
);

