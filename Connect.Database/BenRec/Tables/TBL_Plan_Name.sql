CREATE TABLE [BenRec].[TBL_Plan_Name] (
    [PlanNameId] INT           IDENTITY (1, 1) NOT NULL,
    [PlanName]   VARCHAR (500) NULL,
    [Active]     INT           NULL,
    PRIMARY KEY CLUSTERED ([PlanNameId] ASC)
);

