CREATE TABLE [BenRec].[TBL_Entity_ContactDetails] (
    [EntCntId]    INT            IDENTITY (1, 1) NOT NULL,
    [GroupId]     INT            NULL,
    [EntityId]    INT            NULL,
    [Name]        NVARCHAR (300) NULL,
    [Designation] NVARCHAR (100) NULL,
    [Department]  NVARCHAR (100) NULL,
    [Email]       NVARCHAR (100) NULL,
    [Phone]       NVARCHAR (50)  NULL,
    [Active]      INT            NULL,
    CONSTRAINT [PK__TBL_Enti__B563CAD833A93304] PRIMARY KEY CLUSTERED ([EntCntId] ASC)
);

