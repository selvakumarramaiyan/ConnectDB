CREATE TABLE [BenRec].[TBL_Excel_Path] (
    [PHId]        INT            IDENTITY (1, 1) NOT NULL,
    [PMId]        INT            NULL,
    [PlanType]    NVARCHAR (500) NULL,
    [CUId]        INT            NULL,
    [CarrierName] NVARCHAR (500) NULL,
    [Month]       INT            NULL,
    [Year]        INT            NULL,
    [ReportId]    INT            NULL,
    [Report]      NVARCHAR (200) NULL,
    [Path]        NVARCHAR (MAX) NULL,
    [DateTime]    DATETIME       NULL,
    [Active]      INT            NULL,
    CONSTRAINT [PK_Table_1] PRIMARY KEY CLUSTERED ([PHId] ASC)
);

