
CREATE PROCEDURE dbo.sp_Save_TDS_Module_Dig
(
    @VId INT,
    @ProcessId INT,
    @Training NVARCHAR(200),
    @ResultVId INT OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SET @ResultVId = 0;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS
        (
            SELECT 1
            FROM dbo.TBL_TDS_MenuLists_Master
            WHERE VId = @ProcessId
              AND ProcessTraining IS NULL
              AND ParentId IS NULL
              AND OrderId = 0
              AND Active <> 0
        )
        BEGIN
            COMMIT TRANSACTION;
            RETURN;
        END;

        IF @VId = 0
        BEGIN
            INSERT INTO dbo.TBL_TDS_MenuLists_Master
            (
                Training,
                ProcessTraining,
                Path,
                VideoId,
                VFlag,
                OrderId,
                ParentId,
                Active
            )
            VALUES
            (
                @Training,
                @ProcessId,
                NULL,
                NULL,
                NULL,
                0,
                @ProcessId,
                1
            );

            SET @ResultVId = CONVERT(INT, SCOPE_IDENTITY());

            INSERT INTO dbo.TBL_TDS_MenuLists_Users
            (
                VId,
                UserId,
                Training,
                ProcessTraining,
                Path,
                VideoId,
                VFlag,
                OrderId,
                ParentId,
                Active
            )
            SELECT DISTINCT
                @ResultVId,
                U.UserId,
                @Training,
                @ProcessId,
                NULL,
                NULL,
                NULL,
                0,
                @ProcessId,
                1
            FROM dbo.TBL_TDS_MenuLists_Users U
            WHERE U.VId = @ProcessId;
        END
        ELSE
        BEGIN
            UPDATE dbo.TBL_TDS_MenuLists_Master
            SET Training = @Training
            WHERE VId = @VId
              AND ProcessTraining = @ProcessId
              AND ParentId = @ProcessId
              AND Path IS NULL
              AND VideoId IS NULL;

            IF @@ROWCOUNT > 0
            BEGIN
                SET @ResultVId = @VId;

                UPDATE dbo.TBL_TDS_MenuLists_Users
                SET Training = @Training
                WHERE VId = @VId;
            END;
        END;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
