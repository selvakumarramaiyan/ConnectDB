CREATE TABLE [dbo].[tbl_PRS_Assigned_By] (
    [UID]        INT           IDENTITY (1, 1) NOT NULL,
    [AssignedBy] VARCHAR (150) NULL,
    [Active]     INT           NULL,
    [Type]       INT           NULL,
    CONSTRAINT [PK_tbl_PRS_Assigned_By] PRIMARY KEY CLUSTERED ([UID] ASC)
);

