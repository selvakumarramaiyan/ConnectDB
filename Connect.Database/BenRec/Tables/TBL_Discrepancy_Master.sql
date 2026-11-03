CREATE TABLE [BenRec].[TBL_Discrepancy_Master] (
    [UID]              INT            IDENTITY (1, 1) NOT NULL,
    [Condition]        NVARCHAR (200) NULL,
    [DTId]             INT            NULL,
    [DiscrepancyType]  NVARCHAR (100) NULL,
    [DCId]             NVARCHAR (10)  NOT NULL,
    [DiscrepancyCause] NVARCHAR (200) NOT NULL,
    [Carrier]          NVARCHAR (100) NULL,
    [Employer]         NVARCHAR (100) NULL,
    [Employee]         NVARCHAR (100) NULL,
    [Active]           INT            NULL,
    PRIMARY KEY CLUSTERED ([UID] ASC)
);

