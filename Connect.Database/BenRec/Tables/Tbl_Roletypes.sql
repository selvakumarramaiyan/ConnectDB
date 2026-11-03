CREATE TABLE [BenRec].[Tbl_Roletypes] (
    [RoleID]   INT            IDENTITY (500, 1) NOT NULL,
    [RoleName] NVARCHAR (100) NULL,
    [Active]   INT            NULL,
    CONSTRAINT [PK_tbl_RoleTypes] PRIMARY KEY CLUSTERED ([RoleID] ASC)
);

