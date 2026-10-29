CREATE TABLE [dbo].[TBL_LMS_ProcessUpdates] (
    [UpdateId]      INT             IDENTITY (1, 1) NOT NULL,
    [Content]       NVARCHAR (MAX)  NULL,
    [ProcessName]   NVARCHAR (500)  NULL,
    [EffectiveDate] DATE            NULL,
    [Status]        VARCHAR (20)    DEFAULT ('Draft') NOT NULL,
    [CreatedById]   INT             NULL,
    [CreatedByName] NVARCHAR (500)  NULL,
    [CreatedDate]   DATETIME        DEFAULT (getdate()) NOT NULL,
    [SentById]      INT             NULL,
    [SentByName]    NVARCHAR (300)  NULL,
    [SentDate]      DATETIME        NULL,
    [Active]        BIT             DEFAULT ((1)) NOT NULL,
    [EmailSubject]  NVARCHAR (500)  NULL,
    [EmailContent]  NVARCHAR (MAX)  NULL,
    [ImagePath]     NVARCHAR (1000) NULL,
    [ImageName]     NVARCHAR (500)  NULL,
    PRIMARY KEY CLUSTERED ([UpdateId] ASC)
);

