CREATE TABLE [dbo].[TBL_Users_TimeSpend] (
    [UniqueId]       INT            IDENTITY (1, 1) NOT NULL,
    [VId]            INT            NULL,
    [UserId]         INT            NULL,
    [Training]       NVARCHAR (100) NULL,
    [Module]         NVARCHAR (100) NULL,
    [SubModule]      NVARCHAR (100) NULL,
    [SubProcess]     NVARCHAR (100) NULL,
    [ParentId]       INT            NULL,
    [VideoLastDate]  DATE           NULL,
    [VideoTimeSpend] TIME (7)       NULL,
    [TestLastDate]   DATE           NULL,
    [TestTimeSpend]  TIME (7)       NULL,
    [TotalTimeSpend] TIME (7)       NULL,
    [Active]         INT            NULL,
    PRIMARY KEY CLUSTERED ([UniqueId] ASC)
);

