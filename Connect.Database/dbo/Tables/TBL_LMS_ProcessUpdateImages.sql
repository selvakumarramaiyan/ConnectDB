CREATE TABLE [dbo].[TBL_LMS_ProcessUpdateImages] (
    [ImageId]      INT             IDENTITY (1, 1) NOT NULL,
    [UpdateId]     INT             NOT NULL,
    [ImagePath]    NVARCHAR (1000) NOT NULL,
    [ImageName]    NVARCHAR (500)  NULL,
    [DisplayOrder] INT             NULL,
    [CreatedDate]  DATETIME        DEFAULT (getdate()) NOT NULL,
    [Active]       BIT             DEFAULT ((1)) NOT NULL,
    PRIMARY KEY CLUSTERED ([ImageId] ASC),
    CONSTRAINT [FK_LMS_ProcessUpdateImages_UpdateId] FOREIGN KEY ([UpdateId]) REFERENCES [dbo].[TBL_LMS_ProcessUpdates] ([UpdateId])
);

