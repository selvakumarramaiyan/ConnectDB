CREATE TABLE [Conn].[TBL_CLIENT_DETAILS_LIST] (
    [ClientId]            INT            IDENTITY (1, 1) NOT NULL,
    [ClientName]          NVARCHAR (MAX) NULL,
    [Industry]            NVARCHAR (500) NULL,
    [Address]             NVARCHAR (500) NULL,
    [City]                NVARCHAR (500) NULL,
    [State]               NVARCHAR (50)  NULL,
    [Zip]                 NVARCHAR (50)  NULL,
    [PhoneNo]             NVARCHAR (50)  NULL,
    [Logos]               NVARCHAR (500) NULL,
    [Status]              INT            NULL,
    [StartDate]           DATETIME       NULL,
    [EndDate]             DATETIME       NULL,
    [Active]              INT            NULL,
    [Createdby]           INT            NULL,
    [Createddate]         DATETIME       NULL,
    [Updatedby]           INT            NULL,
    [Updateddate]         DATETIME       NULL,
    [Contact_First_Name]  VARCHAR (MAX)  NULL,
    [Contact_Last_Name]   VARCHAR (MAX)  NULL,
    [Contact_Email]       VARCHAR (MAX)  NULL,
    [Contact_Phone]       VARCHAR (MAX)  NULL,
    [TypeOfClient]        VARCHAR (MAX)  NULL,
    [Contact_Updatedby]   INT            NULL,
    [Contact_Updateddate] DATETIME       NULL,
    CONSTRAINT [PK_TBL_CLIENT_DETAILS_LIST] PRIMARY KEY CLUSTERED ([ClientId] ASC)
);


GO
CREATE NONCLUSTERED INDEX [IX_CLIENT_ClientID]
    ON [Conn].[TBL_CLIENT_DETAILS_LIST]([ClientId] ASC);

