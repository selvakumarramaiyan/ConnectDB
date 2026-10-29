CREATE TABLE [dbo].[TBL_TDS_Menulists_Users] (
    [UniqueId]        INT            IDENTITY (1, 1) NOT NULL,
    [VId]             INT            NULL,
    [UserId]          INT            NULL,
    [Training]        NVARCHAR (100) NULL,
    [ProcessTraining] INT            NULL,
    [Path]            NCHAR (500)    NULL,
    [VideoId]         NCHAR (100)    NULL,
    [VFlag]           INT            NULL,
    [OrderId]         INT            NULL,
    [ParentId]        INT            NULL,
    [Active]          INT            NULL
);

