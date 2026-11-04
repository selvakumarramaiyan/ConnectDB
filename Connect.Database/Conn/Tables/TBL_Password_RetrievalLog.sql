CREATE TABLE [Conn].[TBL_Password_RetrievalLog] (
    [ID]                INT            IDENTITY (1, 1) NOT NULL,
    [EmailID]           NVARCHAR (250) NOT NULL,
    [GivenPassword]     NVARCHAR (250) NOT NULL,
    [RetrievalDateTime] DATETIME       DEFAULT (getdate()) NOT NULL,
    [Active]            BIT            DEFAULT ((1)) NOT NULL,
    PRIMARY KEY CLUSTERED ([ID] ASC)
);

