CREATE TABLE [Conn].[tbl_ClientProcessManager_Dig] (
    [Id]            INT      IDENTITY (1, 1) NOT NULL,
    [ClientId]      INT      NOT NULL,
    [ProcessId]     INT      NOT NULL,
    [ManagerUserId] INT      NOT NULL,
    [UserId]        INT      NOT NULL,
    [Active]        INT      DEFAULT ((1)) NOT NULL,
    [CreatedById]   INT      NULL,
    [CreatedOn]     DATETIME DEFAULT (getdate()) NOT NULL,
    [ModifiedById]  INT      NULL,
    [ModifiedOn]    DATETIME NULL,
    PRIMARY KEY CLUSTERED ([Id] ASC)
);

