CREATE   PROCEDURE [Conn].[SP_GetRefreshTokenByHash_Dig]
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
    FROM Conn.TBL_RefreshToken_Dig
    WHERE TokenHash = @TokenHash;
END;