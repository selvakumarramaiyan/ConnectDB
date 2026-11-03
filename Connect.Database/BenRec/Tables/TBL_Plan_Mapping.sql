CREATE TABLE [BenRec].[TBL_Plan_Mapping] (
    [PMId]               INT            IDENTITY (1, 1) NOT NULL,
    [UserId]             INT            NULL,
    [PlanType]           NVARCHAR (500) NULL,
    [ClientLegalName]    NVARCHAR (600) NULL,
    [ClientName]         NVARCHAR (600) NULL,
    [ClientId]           INT            NULL,
    [ClientControlGroup] INT            NULL,
    [GroupId]            INT            NULL,
    [GroupName]          NVARCHAR (500) NULL,
    [EntityId]           INT            NULL,
    [EntityName]         NVARCHAR (500) NULL,
    [CUId]               INT            NULL,
    [CarrierName]        NVARCHAR (500) NULL,
    [RptType]            INT            NULL,
    [StartDate]          DATE           NULL,
    [EndDate]            DATE           NULL,
    [Status]             NVARCHAR (100) NULL,
    [Active]             INT            NULL,
    CONSTRAINT [PK__TBL_Plan__5C86FF46FB18CD78] PRIMARY KEY CLUSTERED ([PMId] ASC)
);

