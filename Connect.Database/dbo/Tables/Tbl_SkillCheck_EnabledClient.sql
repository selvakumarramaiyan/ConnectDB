CREATE TABLE [dbo].[Tbl_SkillCheck_EnabledClient] (
    [SkillCheckClientId] INT            IDENTITY (1, 1) NOT NULL,
    [ClientId]           INT            NOT NULL,
    [ClientName]         NVARCHAR (250) NOT NULL,
    [Active]             BIT            CONSTRAINT [DF_SkillCheck_EnabledClient_Active] DEFAULT ((1)) NOT NULL,
    [CreatedBy]          INT            NULL,
    [CreatedDate]        DATETIME2 (0)  CONSTRAINT [DF_SkillCheck_EnabledClient_Created] DEFAULT (sysdatetime()) NOT NULL,
    CONSTRAINT [PK_SkillCheck_EnabledClient] PRIMARY KEY CLUSTERED ([SkillCheckClientId] ASC),
    CONSTRAINT [UQ_SkillCheck_EnabledClient] UNIQUE NONCLUSTERED ([ClientId] ASC)
);

