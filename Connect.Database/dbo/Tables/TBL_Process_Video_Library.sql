CREATE TABLE [dbo].[TBL_Process_Video_Library] (
    [VId]      INT            IDENTITY (1, 1) NOT NULL,
    [Training] NVARCHAR (MAX) NULL,
    [Path]     NVARCHAR (MAX) NULL,
    [Active]   INT            NULL,
    CONSTRAINT [PK_TBL_Process_Video_Library] PRIMARY KEY CLUSTERED ([VId] ASC)
);

