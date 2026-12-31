CREATE TABLE [PConn].[TBL_Hours_Availability] (
    [HId]       INT           IDENTITY (1, 1) NOT NULL,
    [MonthId]   INT           NULL,
    [Month]     NVARCHAR (50) NULL,
    [Year]      INT           NULL,
    [HrsAvl]    INT           NULL,
    [FTEBilled] REAL          NULL,
    [ClientId]  INT           NULL,
    [Active]    INT           NULL,
    CONSTRAINT [PK_TBL_Hours_Availability] PRIMARY KEY CLUSTERED ([HId] ASC)
);

