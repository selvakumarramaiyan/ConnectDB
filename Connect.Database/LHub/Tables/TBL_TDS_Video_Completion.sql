CREATE TABLE [LHub].[TBL_TDS_Video_Completion] (
    [Id]          INT      IDENTITY (1, 1) NOT NULL,
    [UserId]      INT      NOT NULL,
    [VId]         INT      NOT NULL,
    [CompletedOn] DATETIME DEFAULT (getdate()) NOT NULL,
    [Active]      BIT      DEFAULT ((1)) NOT NULL,
    PRIMARY KEY CLUSTERED ([Id] ASC),
    CONSTRAINT [UQ_TDS_Video_Completion] UNIQUE NONCLUSTERED ([UserId] ASC, [VId] ASC)
);

