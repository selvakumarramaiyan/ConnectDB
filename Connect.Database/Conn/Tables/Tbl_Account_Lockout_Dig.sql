CREATE TABLE [Conn].[Tbl_Account_Lockout_Dig] (
    [Lockout_ID]      INT           IDENTITY (1, 1) NOT NULL,
    [User_ID]         INT           NOT NULL,
    [Failed_Attempts] INT           DEFAULT ((0)) NOT NULL,
    [Is_Locked]       BIT           DEFAULT ((0)) NOT NULL,
    [Locked_On]       DATETIME2 (7) NULL,
    [Last_Failed_On]  DATETIME2 (7) NULL,
    [Unlocked_On]     DATETIME2 (7) NULL,
    PRIMARY KEY CLUSTERED ([Lockout_ID] ASC),
    CONSTRAINT [UQ_ACCOUNT_LOCKOUT_USER] UNIQUE NONCLUSTERED ([User_ID] ASC)
);

