CREATE TABLE [dbo].[TBL_SEARCH_DETAILS] (
    [SID]          INT           IDENTITY (1, 1) NOT NULL,
    [ClientID]     INT           NULL,
    [ProcessorID]  INT           NULL,
    [F_R_Date]     VARCHAR (50)  NULL,
    [F_T_Date]     VARCHAR (50)  NULL,
    [P_F_Date]     VARCHAR (50)  NULL,
    [P_T_Date]     VARCHAR (50)  NULL,
    [Process]      INT           NULL,
    [SubProcess]   INT           NULL,
    [Filename]     INT           NULL,
    [EE_name]      VARCHAR (MAX) NULL,
    [ClientName]   VARCHAR (MAX) NULL,
    [Status]       VARCHAR (50)  NULL,
    [Processed_By] INT           NULL,
    [CreatedDate]  DATETIME      NULL,
    CONSTRAINT [PK_TBL_SEARCH_DETAILS] PRIMARY KEY CLUSTERED ([SID] ASC)
);

