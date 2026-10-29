CREATE TABLE [dbo].[TBL_FILE_ATTACH] (
    [FileId]       INT            IDENTITY (1, 1) NOT NULL,
    [ClientID]     INT            NULL,
    [ProcessID]    INT            NULL,
    [SubProcessID] INT            NULL,
    [FileName]     NVARCHAR (200) NULL,
    [FileSize]     FLOAT (53)     NULL,
    [FileType]     NVARCHAR (200) NULL,
    [FileCat]      NVARCHAR (200) NULL,
    [FilePath]     NVARCHAR (300) NULL,
    [CreatedDate]  NVARCHAR (100) NULL,
    [CreatedBy]    NVARCHAR (50)  NULL,
    [UserID]       INT            NULL,
    [Active]       INT            NULL,
    CONSTRAINT [PK_TBL_FILE_ATTACH] PRIMARY KEY CLUSTERED ([FileId] ASC)
);

