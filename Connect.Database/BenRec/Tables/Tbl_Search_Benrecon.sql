CREATE TABLE [BenRec].[Tbl_Search_Benrecon] (
    [SId]    INT IDENTITY (1, 1) NOT NULL,
    [Month]  INT NULL,
    [Year]   INT NULL,
    [Uid]    INT NULL,
    [BenId]  INT NULL,
    [Active] INT NULL,
    CONSTRAINT [PK_Tbl_Search_Benrecon] PRIMARY KEY CLUSTERED ([SId] ASC)
);

