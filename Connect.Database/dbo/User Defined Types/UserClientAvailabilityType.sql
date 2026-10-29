CREATE TYPE [dbo].[UserClientAvailabilityType] AS TABLE (
    [ClientID]               INT          NOT NULL,
    [AvailabilityStatus]     VARCHAR (20) NOT NULL,
    [AvailabilityStatusCode] INT          NOT NULL);

