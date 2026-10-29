CREATE TABLE [dbo].[AuthTokens] (
    [TokenID]    INT            IDENTITY (1, 1) NOT NULL,
    [UserID]     NVARCHAR (50)  NULL,
    [Token]      NVARCHAR (500) NULL,
    [ExpiryDate] DATETIME       NULL,
    PRIMARY KEY CLUSTERED ([TokenID] ASC)
);

