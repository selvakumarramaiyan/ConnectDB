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
    [CreatedDate]   DATE           NULL,
    [CreatedByID]   INT            NULL,
    [CreatedByName] NVARCHAR (500) NULL,
    [UpdatedDate]   DATE           NULL,
    [UpdatedByID]   INT            NULL,
    [UpdatedByName] NVARCHAR (500) NULL,
    [TermDate]      DATE           NULL,
    [Active]        INT            NULL,
    CONSTRAINT [PK__TBL_SOP___CA19595099DD5668_NEW] PRIMARY KEY CLUSTERED ([SOPID] ASC)
);

