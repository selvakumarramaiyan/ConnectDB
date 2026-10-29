CREATE TABLE [dbo].[TBL_User_Subprocess_Video_Library] (
    [Vid]             INT            IDENTITY (1, 1) NOT NULL,
    [SubId]           INT            NULL,
    [UId]             INT            NULL,
    [Training]        NVARCHAR (MAX) NULL,
    [ProcessTraining] INT            NULL,
    [Path]            NVARCHAR (MAX) NULL,
    [Active]          INT            NULL,
    CONSTRAINT [PK_TBL_User_Subprocess_Video_Library] PRIMARY KEY CLUSTERED ([Vid] ASC)
);

