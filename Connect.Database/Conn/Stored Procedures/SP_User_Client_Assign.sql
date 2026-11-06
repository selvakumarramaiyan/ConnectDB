CREATE   PROCEDURE [Conn].[SP_User_Client_Assign]
(
    @UserID INT = NULL,
    @ClientID NVARCHAR(700) = NULL,
    @Active INT = 1,
    @CreatedBy INT = NULL,
    @ClientAvailability dbo.UserClientAvailabilityType READONLY
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @NewCID INT;

        INSERT INTO [Conn].TBL_USER_CLIENT_ASSIGN
        (
            UserID,
            ClientID,
            Active,
            CreatedBy,
            Createddate
        )
        VALUES
        (
            @UserID,
            @ClientID,
            @Active,
            @CreatedBy,
            GETDATE()
        );

        SET @NewCID = CONVERT(INT, SCOPE_IDENTITY());

        INSERT INTO [Conn].TBL_USER_CLIENT_ASSIGN_AVAILABILITY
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
            @NewCID,
            @UserID,
            A.ClientID,
            A.AvailabilityStatus,
            A.AvailabilityStatusCode,
            1,
            GETDATE(),
            @CreatedBy
        FROM @ClientAvailability A;

        COMMIT TRANSACTION;

        SELECT @NewCID AS NewCID;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
        BEGIN
            ROLLBACK TRANSACTION;
        END;

        THROW;
    END CATCH;
END;