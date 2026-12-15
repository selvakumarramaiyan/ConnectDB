CREATE TABLE [Conn].[TBL_SOW] (
    [SOWID]         INT            IDENTITY (1, 1) NOT NULL,
    [CID]           INT            NULL,
    [Client]        NVARCHAR (500) NULL,
    [PID]           INT            NULL,
    [Process]       NVARCHAR (500) NULL,
    [FTE]           NVARCHAR (100) NULL,
    [HRLY]          NVARCHAR (100) NULL,
    [FlatFee]       NVARCHAR (100) NULL,
    [SOW]           NVARCHAR (MAX) NULL,
    [SOWPath]       NVARCHAR (MAX) NULL,
    [CreatedDate]   DATETIME2 (0)  NULL,
    [CreatedByID]   INT            NULL,
    [CreatedByName] NVARCHAR (500) NULL,
    [UpdatedDate]   DATETIME2 (0)  NULL,
    [UpdatedByID]   INT            NULL,
    [UpdatedByName] NVARCHAR (500) NULL,
    [TermDate]      DATETIME2 (0)  NULL,
    [Active]        INT            NULL,
    CONSTRAINT [PK_TBL_SOW] PRIMARY KEY CLUSTERED ([SOWID] ASC)
);

