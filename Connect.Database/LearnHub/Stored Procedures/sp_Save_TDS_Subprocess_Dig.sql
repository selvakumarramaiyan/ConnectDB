
CREATE PROCEDURE [dbo].[sp_Save_TDS_Subprocess_Dig]
(
    @VId INT,
    @ProcessId INT,
    @ModuleId INT = NULL,
    @Training NVARCHAR(200),
    @IsVideo BIT,
    @VideoId NVARCHAR(200) = NULL,
    @ResultVId INT OUTPUT,
    @ResultCode INT OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SET @ResultVId = 0;
    SET @ResultCode = 0;

    SET @Training = LTRIM(RTRIM(@Training));
    SET @VideoId = NULLIF(LTRIM(RTRIM(@VideoId)), '');

    IF @VId < 0 OR @ProcessId <= 0
       OR @Training IS NULL OR @Training = ''
       OR (@IsVideo = 1 AND @VideoId IS NULL)
    BEGIN
        SET @ResultCode = -3;
        RETURN;
    END;

    IF @ModuleId = 0
        SET @ModuleId = NULL;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Verify selected process.
        IF NOT EXISTS
        (
            SELECT 1
            FROM dbo.TBL_TDS_MenuLists_Master
            WHERE VId = @ProcessId
              AND ProcessTraining IS NULL
              AND ParentId IS NULL
              AND Active = 1
        )
        BEGIN
            SET @ResultCode = -1;
            COMMIT TRANSACTION;
            RETURN;
        END;

        -- Verify module belongs to the selected process.
        IF @ModuleId IS NOT NULL
           AND NOT EXISTS
           (
               SELECT 1
               FROM dbo.TBL_TDS_MenuLists_Master
               WHERE VId = @ModuleId
                 AND ProcessTraining = @ProcessId
                 AND ParentId = @ProcessId
                 AND Path IS NULL
                 AND VideoId IS NULL
                 AND Active = 1
           )
        BEGIN
            SET @ResultCode = -2;
            COMMIT TRANSACTION;
            RETURN;
        END;

        DECLARE @ParentId INT = ISNULL(@ModuleId, @ProcessId);
        DECLARE @Path NVARCHAR(1000);
        DECLARE @StoredVideoId NVARCHAR(200);
        DECLARE @OrderId INT = 0;
        DECLARE @VFlag INT = CASE WHEN @IsVideo = 1 THEN 1 ELSE 0 END;

        -- Legacy path generation.
        IF @IsVideo = 1
        BEGIN
            SET @Path = N'~/TDS/MainTDS/VideoTDS.aspx';
            SET @StoredVideoId = @VideoId;
        END
        ELSE
        BEGIN
            SET @Path = N'~/TDS/MainTDS/';
            SET @StoredVideoId = NULL;

            IF LOWER(@Training) = N'dashboard'
                SET @StoredVideoId = N'~/TDS/MainTDS/HomeTDS.aspx';

            IF LOWER(@Training) = N'predomain questionare'
                SET @StoredVideoId = N'~/TDS/MainTDS/PreDomainTDS.aspx';
        END;

        -- Existing subprocess must belong to this hierarchy.
        IF @VId > 0 AND NOT EXISTS
        (
            SELECT 1
            FROM dbo.TBL_TDS_MenuLists_Master
            WHERE VId = @VId
              AND ProcessTraining IS NOT NULL
              AND Path IS NOT NULL
              AND VFlag IS NOT NULL
        )
        BEGIN
            SET @ResultCode = -4;
            COMMIT TRANSACTION;
            RETURN;
        END;

        -- Preserve an existing video order on update.
        IF @VId > 0 AND @IsVideo = 1
        BEGIN
            SELECT @OrderId = ISNULL(OrderId, 0)
            FROM dbo.TBL_TDS_MenuLists_Master
            WHERE VId = @VId
              AND VFlag = 1;
        END;

        IF @IsVideo = 1 AND @OrderId = 0
        BEGIN
            -- Serialized allocation avoids simultaneous duplicate order IDs.
            SELECT @OrderId = ISNULL(MAX(OrderId), 0) + 1
            FROM dbo.TBL_TDS_MenuLists_Master WITH (TABLOCKX, HOLDLOCK);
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
                @Path,
                @StoredVideoId,
                @VFlag,
                @OrderId,
                @ParentId,
                1
            );

            SET @ResultVId = CONVERT(INT, SCOPE_IDENTITY());
        END
        ELSE
        BEGIN
            UPDATE dbo.TBL_TDS_MenuLists_Master
            SET Training = @Training,
                ProcessTraining = @ProcessId,
                VideoId = @StoredVideoId,
                VFlag = @VFlag,
                OrderId = @OrderId,
                ParentId = @ParentId
            WHERE VId = @VId;

            SET @ResultVId = @VId;
        END;

        -- Final path requires the generated VId.
        IF @IsVideo = 1
            SET @Path = N'~/TDS/MainTDS/VideoTDS.aspx?SubId='
                        + CONVERT(NVARCHAR(20), @ResultVId);
        ELSE IF LOWER(@Training) = N'dashboard'
            SET @Path = N'~/TDS/MainTDS/HomeTDS.aspx?SubId='
                        + CONVERT(NVARCHAR(20), @ResultVId);
        ELSE IF LOWER(@Training) = N'predomain questionare'
            SET @Path = N'~/TDS/MainTDS/PreDomainTDS.aspx?SubId='
                        + CONVERT(NVARCHAR(20), @ResultVId);
        ELSE
            SET @Path = N'~/TDS/MainTDS/'
                        + REPLACE(@Training, N' ', N'')
                        + N'.aspx?SubId='
                        + CONVERT(NVARCHAR(20), @ResultVId);

        UPDATE dbo.TBL_TDS_MenuLists_Master
        SET Path = @Path
        WHERE VId = @ResultVId;

        SET @ResultCode = 1;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
