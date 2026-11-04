CREATE TABLE [BenRec].[TBL_Plan_Type] (
    [PlanTypeId] INT           IDENTITY (1, 1) NOT NULL,
    [PlanType]   VARCHAR (500) NULL,
    [Active]     INT           NULL,
    PRIMARY KEY CLUSTERED ([PlanTypeId] ASC)
);

