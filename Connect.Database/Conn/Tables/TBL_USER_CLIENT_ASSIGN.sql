CREATE TABLE [Conn].[TBL_USER_CLIENT_ASSIGN] (
    [CID]         INT           IDENTITY (1, 1) NOT NULL,
    [UserID]      INT           NULL,
    [ClientID]    VARCHAR (MAX) NULL,
    [Active]      BIT           NULL,
    [CreatedBy]   VARCHAR (MAX) NULL,
    [Createddate] DATETIME      NULL,
    CONSTRAINT [PK_TBL_USER_CLIENT_ASSIGN] PRIMARY KEY CLUSTERED ([CID] ASC)
);

