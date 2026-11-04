CREATE TABLE [Conn].[TBL_USER_CLIENT_ASSIGN_AVAILABILITY] (
    [AvailabilityID]         INT          IDENTITY (1, 1) NOT NULL,
    [CID]                    INT          NOT NULL,
    [UserID]                 INT          NOT NULL,
    [ClientID]               INT          NOT NULL,
    [AvailabilityStatus]     VARCHAR (20) NOT NULL,
    [AvailabilityStatusCode] INT          NOT NULL,
    [Active]                 BIT          CONSTRAINT [DF_TBL_USER_CLIENT_ASSIGN_AVAILABILITY_Active] DEFAULT ((1)) NOT NULL,
    [AddedOn]                DATETIME     CONSTRAINT [DF_TBL_USER_CLIENT_ASSIGN_AVAILABILITY_AddedOn] DEFAULT (getdate()) NOT NULL,
    [AddedBy]                INT          NULL,
    [UpdatedOn]              DATETIME     NULL,
    [UpdatedBy]              INT          NULL,
    CONSTRAINT [PK_TBL_USER_CLIENT_ASSIGN_AVAILABILITY] PRIMARY KEY CLUSTERED ([AvailabilityID] ASC),
    CONSTRAINT [CK_UserClientAvailability_Status] CHECK ([AvailabilityStatus]='Permanent' AND [AvailabilityStatusCode]=(1) OR [AvailabilityStatus]='Temporary' AND [AvailabilityStatusCode]=(2))
);


GO
CREATE UNIQUE NONCLUSTERED INDEX [UX_UserClientAvailability_CID_ClientID]
    ON [Conn].[TBL_USER_CLIENT_ASSIGN_AVAILABILITY]([CID] ASC, [ClientID] ASC);


GO
CREATE NONCLUSTERED INDEX [IX_UserClientAvailability_CID]
    ON [Conn].[TBL_USER_CLIENT_ASSIGN_AVAILABILITY]([CID] ASC);

