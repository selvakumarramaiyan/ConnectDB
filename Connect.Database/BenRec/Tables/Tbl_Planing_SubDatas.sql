CREATE TABLE [BenRec].[Tbl_Planing_SubDatas] (
    [PLId]            INT            IDENTITY (1, 1) NOT NULL,
    [PlanID]          INT            NULL,
    [PlanNameID]      INT            NULL,
    [PlanName]        NVARCHAR (500) NULL,
    [CarrierGroup]    NVARCHAR (500) NULL,
    [CarrierPlanCode] NVARCHAR (500) NULL,
    [EnrollPlanCode]  NVARCHAR (500) NULL,
    [Active]          INT            NULL,
    CONSTRAINT [PK_Tbl_Planing_SubDatas] PRIMARY KEY CLUSTERED ([PLId] ASC)
);

