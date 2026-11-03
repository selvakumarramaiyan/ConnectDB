CREATE TABLE [BenRec].[TBL_Carrier_Interlink] (
    [UId]                INT           IDENTITY (1, 1) NOT NULL,
    [PlanType]           VARCHAR (200) NULL,
    [ClientId]           INT           NULL,
    [ClientName]         VARCHAR (600) NULL,
    [CarrierName]        VARCHAR (600) NULL,
    [PlanName]           VARCHAR (600) NULL,
    [CarrierPlanCode]    VARCHAR (400) NULL,
    [EnrollmentPlanCode] VARCHAR (400) NULL,
    [StartDate]          DATE          NULL,
    [EndDate]            DATE          NULL,
    [Status]             VARCHAR (100) NULL,
    [InvoiceType]        VARCHAR (300) NULL,
    [Active]             INT           NULL,
    PRIMARY KEY CLUSTERED ([UId] ASC)
);

