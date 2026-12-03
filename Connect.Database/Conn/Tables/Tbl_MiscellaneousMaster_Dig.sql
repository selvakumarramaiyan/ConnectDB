CREATE TABLE [Conn].[Tbl_MiscellaneousMaster_Dig] (
    [MiscellaneousId] INT            IDENTITY (1, 1) NOT NULL,
    [MasterType]      VARCHAR (100)  NOT NULL,
    [MasterCode]      VARCHAR (50)   NOT NULL,
    [MasterName]      NVARCHAR (200) NOT NULL,
    [DisplayOrder]    INT            DEFAULT ((0)) NOT NULL,
    [IsActive]        BIT            DEFAULT ((1)) NOT NULL,
    [CreatedBy]       INT            NULL,
    [CreatedOn]       DATETIME       DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]      INT            NULL,
    [ModifiedOn]      DATETIME       NULL,
    PRIMARY KEY CLUSTERED ([MiscellaneousId] ASC)
);

