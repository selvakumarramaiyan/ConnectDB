CREATE   PROCEDURE [Conn].[SP_User_Client_Update]
(
    @UserID INT = NULL,
    @ClientID NVARCHAR(700) = NULL,
    @UpdatedBy INT = NULL,
    @ClientAvailability dbo.UserClientAvailabilityType READONLY
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @CID INT;

        SELECT TOP 1
            @CID = CID
        FROM [Conn].TBL_USER_CLIENT_ASSIGN
        WHERE UserID = @UserID
          AND Active = 1
        ORDER BY CID DESC;

        IF @CID IS NULL
        BEGIN
            THROW 50001, 'Active client assignment record was not found for this user.', 1;
        END;

        UPDATE [Conn].TBL_USER_CLIENT_ASSIGN
        SET ClientID = @ClientID
        WHERE CID = @CID;

        /*
            Mark unchecked or removed clients as inactive.
        */
        UPDATE A
        SET
            A.Active = 0,
            A.UpdatedOn = GETDATE(),
            A.UpdatedBy = @UpdatedBy
        FROM [Conn].TBL_USER_CLIENT_ASSIGN_AVAILABILITY A
        WHERE A.CID = @CID
          AND A.Active = 1
          AND NOT EXISTS
          (
              SELECT 1
              FROM @ClientAvailability CA
              WHERE CA.ClientID = A.ClientID
          );

        /*
            Update clients that already exist.
        */
        UPDATE A
        SET
            A.UserID = @UserID,
            A.AvailabilityStatus = CA.AvailabilityStatus,
            A.AvailabilityStatusCode = CA.AvailabilityStatusCode,
            A.Active = 1,
            A.UpdatedOn = GETDATE(),
            A.UpdatedBy = @UpdatedBy
        FROM [Conn].TBL_USER_CLIENT_ASSIGN_AVAILABILITY A
        INNER JOIN @ClientAvailability CA
            ON CA.ClientID = A.ClientID
        WHERE A.CID = @CID;

        /*
            Insert newly selected clients.
        */
        INSERT INTO dbo.TBL_USER_CLIENT_ASSIGN_AVAILABILITY
        (
            CID,
            UserID,
            ClientID,
            AvailabilityStatus,
            AvailabilityStatusCode,
            Active,
            AddedOn,
            AddedBy
        )
        SELECT
            @CID,
            @UserID,
            CA.ClientID,
            CA.AvailabilityStatus,
            CA.AvailabilityStatusCode,
            1,
            GETDATE(),
            @UpdatedBy
        FROM @ClientAvailability CA
        WHERE NOT EXISTS
        (
            SELECT 1
            FROM [Conn].TBL_USER_CLIENT_ASSIGN_AVAILABILITY A
            WHERE A.CID = @CID
              AND A.ClientID = CA.ClientID
        );

        COMMIT TRANSACTION;

        SELECT @CID AS CID;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
        BEGIN
            ROLLBACK TRANSACTION;
        END;

        THROW;
    END CATCH;
END;