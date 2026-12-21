CREATE TABLE [Conn].[TBL_SOP] (
    [SOPID]         INT            IDENTITY (1, 1) NOT NULL,
    [CID]           INT            NULL,
    [Client]        NVARCHAR (500) NULL,
    [PSID]          INT            NULL,
    [Process]       NVARCHAR (500) NULL,
    [SPID]          INT            NULL,
    [SubProcess]    NVARCHAR (500) NULL,
    [ActivityId]    INT            NULL,
    [ActivityName]  NVARCHAR (500) NULL,
    [SOPName]       NVARCHAR (MAX) NULL,
    [SOPPath]       NVARCHAR (MAX) NULL,
    [CreatedDate]   DATETIME2 (0)  NULL,
    [CreatedByID]   INT            NULL,
    [CreatedByName] NVARCHAR (500) NULL,
    [UpdatedDate]   DATETIME2 (0)  NULL,
    [UpdatedByID]   INT            NULL,
    [UpdatedByName] NVARCHAR (500) NULL,
    [TermDate]      DATETIME2 (0)  NULL,
    [Active]        INT            NULL,
    [Description]   NVARCHAR(1000) NULL,
    CONSTRAINT [PK__TBL_SOP___CA19595099DD5668_NEW] PRIMARY KEY CLUSTERED ([SOPID] ASC)
);

