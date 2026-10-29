CREATE TABLE [dbo].[TBL_Notification_Updates_Security_Pro] (
    [UId]      INT            IDENTITY (1, 1) NOT NULL,
    [Quote]    NVARCHAR (600) NULL,
    [Message2] NVARCHAR (300) NULL,
    [Message3] NVARCHAR (300) NULL,
    [Active]   INT            NULL,
    CONSTRAINT [PK_TBL_Notification_Updates_Security_Pro] PRIMARY KEY CLUSTERED ([UId] ASC)
);

