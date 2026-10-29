CREATE   PROCEDURE [dbo].[SP_GetRefreshTokenByHash_Dig]
    @TokenHash CHAR(64)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        RefreshTokenId,
        UserId,
        TokenHash,
        ExpiresAt,
        RevokedAt
    FROM dbo.TBL_RefreshToken
    WHERE TokenHash = @TokenHash;
END;