CREATE TABLE [Conn].[tbl_PRS_BDM] (
    [BDM_ID]   INT           IDENTITY (1, 1) NOT NULL,
    [BDM_Name] VARCHAR (MAX) NULL,
    [Active]   INT           NULL,
    CONSTRAINT [PK_tbl_PRS_BDM] PRIMARY KEY CLUSTERED ([BDM_ID] ASC)
);

