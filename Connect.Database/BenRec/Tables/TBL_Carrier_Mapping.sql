CREATE TABLE [BenRec].[TBL_Carrier_Mapping] (
    [CUId]        INT            IDENTITY (1, 1) NOT NULL,
    [CarrierName] NVARCHAR (500) NULL,
    [Active]      INT            NULL,
    PRIMARY KEY CLUSTERED ([CUId] ASC)
);

