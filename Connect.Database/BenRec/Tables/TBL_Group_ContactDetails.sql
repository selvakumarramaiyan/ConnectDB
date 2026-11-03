CREATE TABLE [BenRec].[TBL_Group_ContactDetails] (
    [GrpCntID]    INT            IDENTITY (1, 1) NOT NULL,
    [GroupID]     INT            NULL,
    [Name]        NVARCHAR (100) NULL,
    [Designation] NVARCHAR (100) NULL,
    [Department]  NVARCHAR (100) NULL,
    [Email]       NVARCHAR (100) NULL,
    [Phone]       NVARCHAR (50)  NULL,
    [Active]      INT            NULL,
    CONSTRAINT [PK_TBL_Group_ContactDetails] PRIMARY KEY CLUSTERED ([GrpCntID] ASC)
);

