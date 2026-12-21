CREATE TABLE [Conn].[TBL_Client_Contact] (
    [CCID]          INT            IDENTITY (1, 1) NOT NULL,
    [ClientID]      INT            NULL,
    [ContactName]   NVARCHAR (500) NOT NULL,
    [Designation]   NVARCHAR (400) NULL,
    [ContactNumber] NVARCHAR (20)  NULL,
    [EmailID]       NVARCHAR (150) NULL,
    [CreatedDate]   DATETIME2 (0)  NULL,
    [CreatedByID]   INT            NULL,
    [CreatedByName] NVARCHAR (500) NULL,
    [UpdatedDate]   DATETIME2 (0)  NULL,
    [UpdatedByID]   INT            NULL,
    [UpdatedByName] NVARCHAR (500) NULL,
    [Active]        INT            NULL,
    [Code]          VARCHAR (10)   NULL,
    [Extension]     VARCHAR (10)   NULL,
    [Description]   NVARCHAR (1000) NULL,
    CONSTRAINT [PK__TBL_Clie__A9561A421E38E7DF] PRIMARY KEY CLUSTERED ([CCID] ASC)
);

