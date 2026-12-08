CREATE TABLE [Conn].[Tbl_MfaChallenge_Dig] (
    [MfaChallengeId] UNIQUEIDENTIFIER NOT NULL,
    [UserId]         INT              NOT NULL,
    [Channel]        VARCHAR (20)     NOT NULL,
    [OtpHash]        CHAR (64)        NOT NULL,
    [Destination]    VARCHAR (320)    NULL,
    [ExpiresOn]      DATETIME         NOT NULL,
    [VerifiedOn]     DATETIME         NULL,
    [FailedAttempts] INT              DEFAULT ((0)) NOT NULL,
    [ResendCount]    INT              DEFAULT ((0)) NOT NULL,
    [LastSentOn]     DATETIME         NULL,
    [IsUsed]         BIT              DEFAULT ((0)) NOT NULL,
    [Active]         BIT              DEFAULT ((1)) NOT NULL,
    [CreatedOn]      DATETIME         DEFAULT (getdate()) NOT NULL,
    [ModifiedOn]     DATETIME         NULL,
    [Purpose]        VARCHAR (30)     CONSTRAINT [DF_MfaChallenge_Purpose] DEFAULT ('LOGIN') NOT NULL,
    [Otp]            VARCHAR (6)      NULL,
    PRIMARY KEY CLUSTERED ([MfaChallengeId] ASC)
);

