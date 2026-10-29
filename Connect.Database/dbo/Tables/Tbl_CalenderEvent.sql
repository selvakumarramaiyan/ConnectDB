CREATE TABLE [dbo].[Tbl_CalenderEvent] (
    [CId]         INT            IDENTITY (1, 1) NOT NULL,
    [TaskName]    NVARCHAR (500) NULL,
    [Description] NVARCHAR (MAX) NULL,
    [TaskDate]    DATETIME       NULL,
    [ClientID]    INT            NULL,
    [CreatedBy]   INT            NULL,
    [CreatedDate] DATETIME       NULL,
    [Active]      INT            NULL,
    CONSTRAINT [PK_Tbl_CalenderEvent] PRIMARY KEY CLUSTERED ([CId] ASC)
);

