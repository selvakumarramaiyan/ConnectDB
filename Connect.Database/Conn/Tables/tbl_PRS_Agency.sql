CREATE TABLE [Conn].[tbl_PRS_Agency] (
    [AgencyID]   INT           IDENTITY (1, 1) NOT NULL,
    [AgencyName] VARCHAR (MAX) NULL,
    [Active]     INT           NULL,
    CONSTRAINT [PK_tbl_PRS_Agency] PRIMARY KEY CLUSTERED ([AgencyID] ASC)
);

