CREATE TABLE [BenRec].[TBL_Plan_List] (
    [PUId]     INT            IDENTITY (1, 1) NOT NULL,
    [PlanName] NVARCHAR (500) NULL,
    [Active]   INT            NULL,
    PRIMARY KEY CLUSTERED ([PUId] ASC)
);

