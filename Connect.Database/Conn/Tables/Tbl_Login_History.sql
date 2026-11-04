CREATE TABLE [Conn].[Tbl_Login_History] (
    [Lid]            INT            IDENTITY (1, 1) NOT NULL,
    [Userid]         INT            NULL,
    [Username]       NVARCHAR (50)  NULL,
    [LoginDate]      DATETIME       NULL,
    [IpAddress]      NVARCHAR (50)  NULL,
    [Active]         INT            NULL,
    [Country]        NVARCHAR (100) NULL,
    [City]           NVARCHAR (100) NULL,
    [PostalCode]     NVARCHAR (20)  NULL,
    [Network]        NVARCHAR (40)  NULL,
    [Connectiontype] NVARCHAR (30)  NULL,
    [UserType]       NVARCHAR (30)  NULL,
    [ISP]            NVARCHAR (30)  NULL,
    [TimeZone]       NVARCHAR (30)  NULL,
    CONSTRAINT [PK_LOGIN_HISTORY] PRIMARY KEY CLUSTERED ([Lid] ASC)
);

