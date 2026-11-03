CREATE TABLE [BenRec].[TBL_Client_Mapping] (
    [CUId]               INT            IDENTITY (1, 1) NOT NULL,
    [GroupId]            INT            NULL,
    [GroupName]          NVARCHAR (500) NULL,
    [EntityId]           INT            NULL,
    [EntityName]         NVARCHAR (500) NULL,
    [ClientId]           BIGINT         NULL,
    [ClientControlGroup] BIGINT         NULL,
    [ClientName]         NVARCHAR (500) NULL,
    [ClientLegalName]    NVARCHAR (500) NULL,
    [Status]             NVARCHAR (100) NULL,
    [StartDate]          DATE           NULL,
    [EndDate]            DATE           NULL,
    [Uid]                INT            NULL,
    [Active]             INT            NULL,
    CONSTRAINT [PK__TBL_Clie__F46C1589F1F67B5F] PRIMARY KEY CLUSTERED ([CUId] ASC)
);

