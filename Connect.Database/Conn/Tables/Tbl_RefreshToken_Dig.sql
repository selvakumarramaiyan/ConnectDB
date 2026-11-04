CREATE TABLE [Conn].[Tbl_RefreshToken_Dig] (
    [RefreshTokenId]      BIGINT    IDENTITY (1, 1) NOT NULL,
    [UserId]              INT       NOT NULL,
    [TokenHash]           CHAR (64) NOT NULL,
    [CreatedAt]           DATETIME  CONSTRAINT [DF_RefreshToken_CreatedAt] DEFAULT (getdate()) NOT NULL,
    [ExpiresAt]           DATETIME  NOT NULL,
    [LastActivityAt]      DATETIME  CONSTRAINT [DF_RefreshToken_LastActivityAt] DEFAULT (getdate()) NOT NULL,
    [RevokedAt]           DATETIME  NULL,
    [ReplacedByTokenHash] CHAR (64) NULL,
    PRIMARY KEY CLUSTERED ([RefreshTokenId] ASC),
    CONSTRAINT [UQ_RefreshToken_TokenHash] UNIQUE NONCLUSTERED ([TokenHash] ASC)
);


GO
CREATE NONCLUSTERED INDEX [IX_RefreshToken_UserId]
    ON [Conn].[Tbl_RefreshToken_Dig]([UserId] ASC);

