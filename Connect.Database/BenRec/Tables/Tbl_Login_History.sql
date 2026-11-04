CREATE TABLE [BenRec].[Tbl_Login_History] (
    [LId]       INT           IDENTITY (1, 1) NOT NULL,
    [UserId]    INT           NULL,
    [Username]  NVARCHAR (50) NULL,
    [LoginDate] DATETIME      NULL,
    [IpAddress] NVARCHAR (50) NULL,
    [Active]    INT           NULL,
    CONSTRAINT [PK_Login_History_LId] PRIMARY KEY CLUSTERED ([LId] ASC)
);

