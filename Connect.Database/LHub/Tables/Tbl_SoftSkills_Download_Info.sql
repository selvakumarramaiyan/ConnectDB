CREATE TABLE [LHub].[Tbl_SoftSkills_Download_Info] (
    [DownID]      INT            IDENTITY (1, 1) NOT NULL,
    [MeetingName] NVARCHAR (500) NULL,
    [SubjectName] NVARCHAR (500) NULL,
    [Filename]    NVARCHAR (100) NULL,
    [FilePath]    NVARCHAR (MAX) NULL,
    [OrderNo]     INT            NULL,
    [CreatedDate] DATETIME       NULL,
    [Notes]       NVARCHAR (MAX) NULL,
    [CreatedBy]   NVARCHAR (100) NULL,
    [Active]      INT            NULL,
    CONSTRAINT [PK_Tbl_SoftSkills_Download_Info] PRIMARY KEY CLUSTERED ([DownID] ASC)
);

