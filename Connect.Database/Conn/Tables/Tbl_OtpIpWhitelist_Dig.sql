CREATE TABLE [Conn].[Tbl_OtpIpWhitelist_Dig]
(
    [Id] INT IDENTITY(1,1) NOT NULL,
    [IpAddress] NVARCHAR(45) NOT NULL,
    [Description] NVARCHAR(100) NULL,
    [Active] BIT NOT NULL
        CONSTRAINT [DF_OtpIpWhitelist_Active_Dig] DEFAULT (1),

    CONSTRAINT [PK_OtpIpWhitelist_Dig]
        PRIMARY KEY CLUSTERED ([Id]),

    CONSTRAINT [UQ_OtpIpWhitelist_IpAddress_Dig]
        UNIQUE NONCLUSTERED ([IpAddress])
)