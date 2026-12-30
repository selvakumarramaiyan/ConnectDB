/*
    Created By    : Sathish Kumar
    Created Date  : 2026-12-22
    Procedure     : LHub.sp_CreateTechnicalSkillsCourse_Dig

    Description   :
        Creates a Technical Skills video course under an active process,
        module or submodule and returns its generated VId.

    Result Sets   :
        None. Read @ResultVId OUTPUT after execution.

    @LoggedInUserId : Authenticated Connect user ID
    @RoleId         : Authenticated administrator or LMS administrator role
    @Training       : Course title, up to 100 NVARCHAR units
    @ProcessId      : Process VId
    @ModuleVId      : Optional module VId
    @SubmoduleVId   : Optional submodule VId under the selected module
    @VideoId        : Video identifier, up to 100 NVARCHAR units
    @Description    : Required for submodule videos
    @IsFirstVideo   : Legacy first-video selection
    @ResultVId      : New course VId

    Notes:
        - OrderId is global. Range locks protect allocation within this transaction.
        - Legacy direct Home children (ParentId 1) and first videos use status 1.
        - Other videos use status 2. The master IsCompleted flag follows legacy defaults.
        - The legacy path is generated from the identity. Only submodule videos inherit users.
        - Each active account with an active (1) submodule assignment receives one row.
        - Existing progress and assignments remain unchanged. No mail is sent here.

    DECLARE @Actor INT, @Role INT, @Id INT;
    -- Supply the authenticated development account and role before testing.
    EXEC LHub.sp_CreateTechnicalSkillsCourse_Dig
        @LoggedInUserId=@Actor, @RoleId=@Role, @Training=N'Sample course',
        @ProcessId=2, @ModuleVId=5, @SubmoduleVId=6,
        @VideoId=N'SampleVideo', @Description=N'Sample description',
        @IsFirstVideo=1, @ResultVId=@Id OUTPUT;

    Modified By    : Sathish Kumar
    Modified Date  : 2026-12-23
    Modification   : Assign new courses to eligible submodule users in the creation transaction.
*/
CREATE PROCEDURE [LHub].[sp_CreateTechnicalSkillsCourse_Dig]
    @LoggedInUserId INT,
    @RoleId INT,
    @Training NVARCHAR(4000),
    @ProcessId INT,
    @VideoId NVARCHAR(4000) = NULL,
    @ResultVId INT OUTPUT,
    @ModuleVId INT = NULL,
    @SubmoduleVId INT = NULL,
    @Description NVARCHAR(MAX) = NULL,
    @IsFirstVideo BIT = 0,
    @IsVideo BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @ResultVId = NULL;
    SET @Training = NULLIF(TRIM(@Training),N'');
    SET @VideoId = NULLIF(TRIM(@VideoId),N'');
    SET @Description = NULLIF(TRIM(@Description),N'');

    -- Clear video-related fields for non-video entries.
    IF @IsVideo = 0
    BEGIN
        SET @VideoId = NULL;
        SET @Description = NULL;
        SET @IsFirstVideo = 0;
    END;

    IF NOT EXISTS (SELECT 1 FROM [Conn].[TBL_USERS_MASTERS]
        WHERE User_ID=@LoggedInUserId AND Active=1 AND Role_Id=@RoleId AND Role_Id IN (500,507))
        THROW 51300, 'Course management access required.', 1;
    IF @Training IS NULL OR DATALENGTH(@Training) > 200 OR @IsVideo IS NULL OR (@IsVideo = 1 AND (@VideoId IS NULL OR DATALENGTH(@VideoId) > 200))
        THROW 51301, 'Course title and video ID are required and limited to 100 characters each.', 1;
    IF ISNULL(@ProcessId,0)<1 OR @ModuleVId<1 OR @SubmoduleVId<1
       OR (@SubmoduleVId IS NOT NULL AND @ModuleVId IS NULL) OR @IsFirstVideo IS NULL
        THROW 51302, 'Invalid course hierarchy or first-video selection.', 1;
    IF @IsVideo = 1 AND @Description IS NULL
        THROW 51303, 'A description is required for a submodule video.', 1;

    DECLARE @OwnTransaction BIT = CASE WHEN @@TRANCOUNT=0 THEN 1 ELSE 0 END;
    DECLARE @ParentId INT = COALESCE(@SubmoduleVId,@ModuleVId,@ProcessId);
    DECLARE @LegacyHomeVId INT = 1;
    DECLARE @Status INT = CASE WHEN @ParentId=@LegacyHomeVId OR @IsFirstVideo=1 THEN 1 ELSE 2 END;
    DECLARE @NextOrder BIGINT;
    DECLARE @VideoPath NVARCHAR(500) = N'~/Main/Video.aspx?SubId=';

    BEGIN TRY
        IF @OwnTransaction=1
            BEGIN TRANSACTION;
        ELSE
            SAVE TRANSACTION CreateTechnicalCourse;

        IF NOT EXISTS (SELECT 1 FROM dbo.TBL_LMS_MenuLists_Master WITH (HOLDLOCK)
            WHERE VId=@ProcessId AND ProcessTraining IS NULL AND ParentId IS NULL
              AND [Path] IS NULL AND Active<>0)
            THROW 51304, 'Active process not found.', 1;

        IF @ModuleVId IS NOT NULL AND NOT EXISTS
            (SELECT 1 FROM dbo.TBL_LMS_MenuLists_Master WITH (HOLDLOCK)
             WHERE VId=@ModuleVId AND ProcessTraining=@ProcessId AND ModuleId=0
               AND (VFlag=0 OR VFlag IS NULL) AND ([Path] IS NULL OR [Path]<>N'') AND Active<>0)
            THROW 51305, 'Active module not found under this process.', 1;

        IF @SubmoduleVId IS NOT NULL AND NOT EXISTS
            (SELECT 1 FROM dbo.TBL_LMS_MenuLists_Master WITH (HOLDLOCK)
             WHERE VId=@SubmoduleVId AND ProcessTraining=@ProcessId AND ParentId=@ModuleVId
               AND [Path] IS NULL AND OrderId=0 AND ModuleId<>0 AND Active<>0)
            THROW 51306, 'Active submodule not found under the selected parents.', 1;

        SELECT @NextOrder=ISNULL(CONVERT(BIGINT,MAX(OrderId)),0)+1
        FROM dbo.TBL_LMS_MenuLists_Master WITH (UPDLOCK,HOLDLOCK)
        WHERE OrderId>0;
        IF @NextOrder>2147483647
            THROW 51307, 'Course order range exhausted.', 1;

        -- Prevent multiple first videos under the same submodule.
        IF @IsVideo = 1
        AND @IsFirstVideo = 1
        AND @SubmoduleVId IS NOT NULL
        AND EXISTS
        (
            SELECT 1
            FROM dbo.TBL_LMS_MenuLists_Master
                    WITH (UPDLOCK, HOLDLOCK)
            WHERE ParentId = @SubmoduleVId
                AND ProcessTraining = @ProcessId
                AND VFlag = 1
                AND OrderId <> 0
                AND [Path] IS NOT NULL
                AND Active = 1
        )
        BEGIN
            SET @ResultVId = -1;

            IF @OwnTransaction = 1
                ROLLBACK TRANSACTION;
            ELSE
                ROLLBACK TRANSACTION CreateTechnicalCourse;

            RETURN;
        END;

        INSERT INTO dbo.TBL_LMS_MenuLists_Master
            (Training,ProcessTraining,[Path],VideoId,VFlag,OrderId,ModuleId,ParentId,
             GrandParentId,[Description],IsMail,Active,IsCompleted)
        VALUES
        (
            @Training,
            @ProcessId,
            CASE WHEN @IsVideo = 1 THEN @VideoPath ELSE NULL END,
            @VideoId,
            @IsVideo,
            CASE WHEN @IsVideo = 1 THEN CONVERT(INT,@NextOrder) ELSE 0 END,
            CASE WHEN @IsVideo = 1 THEN 0 ELSE NULL END,
            @ParentId,
            ISNULL(@ModuleVId,0),
            @Description,
            0,
            @Status,
            1
        );

        SET @ResultVId=CONVERT(INT,SCOPE_IDENTITY());

        IF @IsVideo = 1
        BEGIN
        UPDATE dbo.TBL_LMS_MenuLists_Master
        SET [Path]=CONCAT(@VideoPath,@ResultVId)
        WHERE VId=@ResultVId;
        IF @@ROWCOUNT<>1 THROW 51308, 'Course path was not saved.', 1;
        END;

        IF @IsVideo = 1 AND @SubmoduleVId IS NOT NULL
        BEGIN
            DECLARE @AssignedAt DATETIME2(7) = SYSDATETIME();

            INSERT INTO dbo.TBL_LMS_MenuLists_Users
                (VId, UserId, Training, ProcessTraining, [Path], VideoId, VFlag, OrderId,
                 ModuleId, ParentId, GrandParentId, [Description], Active,
                 AssignDate, AssignTime, IsMail, IsCompleted)
            SELECT c.VId, u.User_ID, c.Training, c.ProcessTraining, c.[Path], c.VideoId,
                   c.VFlag, c.OrderId, c.ModuleId, c.ParentId, c.GrandParentId,
                   c.[Description], c.Active, CONVERT(DATE,@AssignedAt),
                   CONVERT(TIME(7),@AssignedAt), c.IsMail, c.IsCompleted
            FROM dbo.TBL_LMS_MenuLists_Master AS c
            CROSS JOIN Conn.TBL_USERS_MASTERS AS u
            WHERE c.VId = @ResultVId AND u.Active = 1
              AND EXISTS
                  (SELECT 1 FROM dbo.TBL_LMS_MenuLists_Users AS a
                   WHERE a.VId = @SubmoduleVId AND a.UserId = u.User_ID AND a.Active = 1)
              AND NOT EXISTS
                  (SELECT 1 FROM dbo.TBL_LMS_MenuLists_Users AS existing WITH (UPDLOCK,HOLDLOCK)
                   WHERE existing.VId = @ResultVId AND existing.UserId = u.User_ID);
        END;

        IF @OwnTransaction=1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @OwnTransaction=1 AND XACT_STATE()<>0 ROLLBACK TRANSACTION;
        ELSE IF @OwnTransaction=0 AND XACT_STATE()=1 ROLLBACK TRANSACTION CreateTechnicalCourse;
        SET @ResultVId=NULL;
        THROW;
    END CATCH;
END;
