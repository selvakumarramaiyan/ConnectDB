CREATE TABLE [PConn].[TBL_Required_FTE_Monthly_Dig] (
    [RequiredFTEID]  BIGINT          IDENTITY (1, 1) NOT NULL,
    [ClientID]       INT             NOT NULL,
    [Year]           INT             NOT NULL,
    [MonthId]        TINYINT         NOT NULL,
    [TotalMinutes]   DECIMAL (18, 2) CONSTRAINT [DF_RequiredFTE_TotalMinutes] DEFAULT ((0)) NOT NULL,
    [AvailableHours] DECIMAL (18, 2) CONSTRAINT [DF_RequiredFTE_AvailableHours] DEFAULT ((0)) NOT NULL,
    [RequiredFTE]    DECIMAL (18, 2) CONSTRAINT [DF_RequiredFTE_RequiredFTE] DEFAULT ((0)) NOT NULL,
    [CreatedDate]    DATETIME2 (0)   CONSTRAINT [DF_RequiredFTE_CreatedDate] DEFAULT (sysdatetime()) NOT NULL,
    [UpdatedDate]    DATETIME2 (0)   NULL,
    CONSTRAINT [PK_RequiredFTE_Monthly] PRIMARY KEY CLUSTERED ([RequiredFTEID] ASC),
    CONSTRAINT [CK_RequiredFTE_MonthId] CHECK ([MonthId]>=(1) AND [MonthId]<=(12)),
    CONSTRAINT [UQ_RequiredFTE_Client_Year_Month] UNIQUE NONCLUSTERED ([ClientID] ASC, [Year] ASC, [MonthId] ASC)
);

