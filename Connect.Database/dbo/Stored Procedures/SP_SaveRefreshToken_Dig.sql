CREATE   PROCEDURE [dbo].[SP_SaveRefreshToken_Dig]
    @UserId INT,
    @TokenHash CHAR(64),
    @ExpiresAt DATETIME
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @UserId <= 0
        THROW 50001, 'Valid UserId is required.', 1;

    IF NULLIF(LTRIM(RTRIM(@TokenHash)), '') IS NULL
        THROW 50002, 'TokenHash is required.', 1;

    IF @ExpiresAt <= GETDATE()
        THROW 50003, 'Refresh token expiry must be in the future.', 1;

    INSERT INTO [dbo].[TBL_RefreshToken]
    (
        UserId,
        TokenHash,
        ExpiresAt
    )
    VALUES
    (
        @UserId,
        @TokenHash,
        @ExpiresAt
    );
END;