CREATE TABLE [dbo].[TBL_LMS_ProcessUpdate_Acknowledgement] (
    [AckId]                 INT            IDENTITY (1, 1) NOT NULL,
    [UpdateId]              INT            NOT NULL,
    [UserId]                INT            NOT NULL,
    [EmpId]                 NVARCHAR (50)  NOT NULL,
    [EmployeeName]          NVARCHAR (500) NULL,
    [IsAcknowledged]        BIT            DEFAULT ((0)) NOT NULL,
    [AcknowledgedDate]      DATETIME       NULL,
    [AcknowledgedIpAddress] NVARCHAR (100) NULL,
    PRIMARY KEY CLUSTERED ([AckId] ASC),
    CONSTRAINT [FK_ProcessUpdate_Ack_Update] FOREIGN KEY ([UpdateId]) REFERENCES [dbo].[TBL_LMS_ProcessUpdates] ([UpdateId])
);

