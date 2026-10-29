CREATE TABLE [dbo].[TBL_EE_Performance_Score] (
    [EEid]   INT           IDENTITY (1, 1) NOT NULL,
    [EmpId]  NVARCHAR (50) NULL,
    [Score]  REAL          NULL,
    [Month]  INT           NULL,
    [Year]   INT           NULL,
    [Active] INT           NULL,
    CONSTRAINT [PK_TBL_EE_Performance_Score] PRIMARY KEY CLUSTERED ([EEid] ASC)
);

