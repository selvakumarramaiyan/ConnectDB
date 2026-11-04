CREATE TABLE [BenRec].[TBL_Beginning_Ending_Balance] (
    [BId]              INT            IDENTITY (1, 1) NOT NULL,
    [EmpId]            NVARCHAR (100) NULL,
    [BRId]             INT            NULL,
    [PMId]             INT            NULL,
    [PNId]             INT            NULL,
    [PlanName]         NVARCHAR (500) NULL,
    [Month]            INT            NULL,
    [Year]             INT            NULL,
    [BeginningBalance] DECIMAL (18)   NULL,
    [EndingBalance]    DECIMAL (18)   NULL,
    [Active]           INT            NULL,
    PRIMARY KEY CLUSTERED ([BId] ASC)
);

