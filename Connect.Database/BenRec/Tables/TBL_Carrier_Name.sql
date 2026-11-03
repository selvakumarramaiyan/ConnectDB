CREATE TABLE [BenRec].[TBL_Carrier_Name] (
    [CarrierId]   INT           IDENTITY (1, 1) NOT NULL,
    [CarrierName] VARCHAR (500) NULL,
    [Active]      INT           NULL,
    PRIMARY KEY CLUSTERED ([CarrierId] ASC)
);

