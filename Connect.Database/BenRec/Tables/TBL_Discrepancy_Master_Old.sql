CREATE TABLE [BenRec].[TBL_Discrepancy_Master_Old] (
    [DTUId]              INT            IDENTITY (1, 1) NOT NULL,
    [DTId]               INT            NULL,
    [DiscrepancyType]    NVARCHAR (50)  NULL,
    [Scenario]           NVARCHAR (255) NULL,
    [DCId]               NVARCHAR (20)  NULL,
    [DiscrepancyCause]   NVARCHAR (255) NULL,
    [RAId]               NVARCHAR (20)  NULL,
    [RecommendedActions] NVARCHAR (MAX) NULL,
    [ATId]               NVARCHAR (20)  NULL,
    [ActionTaken]        NVARCHAR (MAX) NULL,
    [SolutionFix2]       NVARCHAR (MAX) NULL,
    [SolutionFix3]       NVARCHAR (MAX) NULL,
    [Active]             INT            NULL,
    CONSTRAINT [PK__TBL_Disc__FCCB406DF1830B7E] PRIMARY KEY CLUSTERED ([DTUId] ASC)
);

