
/*
    Created By    : Vasudevan M
    Created Date  : 2026-12-09
    Procedure     : LHub.sp_Get_TDS_DashboardVideoGrid_Dig

    Description:
        Retrieves employee Soft Skills video completion records
        for the CONNECT GlobalTable component.

    Features:
        1. Server-side pagination
        2. Search by video title or video ID
        3. Dynamic sorting
        4. Completion Status filtering
        5. Dynamic grid columns and actions
        6. GlobalTable filter metadata

    Result Sets:
        1. Paginated video records
        2. Total filtered record count
        3. Grid columns
        4. Grid actions
        5. Grid filters

    Completion Status:
        NULL = All
        1    = Completed
        0    = Incompleted

    Modified Date : 2026-12-10
    Modification  :
        Updated input validation, completion-status filtering,
        pagination, and GlobalTable metadata.

    Test Execution:

    -- All videos
    EXEC [LHub].[sp_Get_TDS_DashboardVideoGrid_Dig]
        @UserId = 1001,
        @TrackedProcessId = 19,
        @IsCompleted = NULL;

    -- Completed videos
    EXEC [LHub].[sp_Get_TDS_DashboardVideoGrid_Dig]
        @UserId = 1001,
        @TrackedProcessId = 19,
        @IsCompleted = 1;

    -- Incompleted videos
    EXEC [LHub].[sp_Get_TDS_DashboardVideoGrid_Dig]
        @UserId = 1001,
        @TrackedProcessId = 19,
        @IsCompleted = 0;
*/

CREATE PROCEDURE [LHub].[sp_Get_TDS_DashboardVideoGrid_Dig]
(
    @UserId INT,
    @TrackedProcessId INT,
    @Page INT = 1,
    @PageSize INT = 10,
    @Search NVARCHAR(200) = NULL,
    @SortBy NVARCHAR(50) = 'OrderId',
    @SortDirection NVARCHAR(4) = 'ASC',
    @IsCompleted BIT = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    -- STEP 1: Validate parameters.
    IF @UserId IS NULL OR @UserId <= 0
        THROW 50001, 'Valid UserId is required.', 1;

    IF @TrackedProcessId IS NULL OR @TrackedProcessId <= 0
        THROW 50002, 'Valid TrackedProcessId is required.', 1;

    SET @Page = CASE
        WHEN ISNULL(@Page, 0) < 1 THEN 1
        ELSE @Page
    END;

    SET @PageSize = CASE
        WHEN ISNULL(@PageSize, 0) < 1 THEN 10
        WHEN @PageSize > 100 THEN 100
        ELSE @PageSize
    END;

    SET @Search = NULLIF(LTRIM(RTRIM(@Search)), N'');

    SET @SortDirection = CASE
        WHEN UPPER(LTRIM(RTRIM(ISNULL(@SortDirection, '')))) = 'DESC'
            THEN 'DESC'
        ELSE 'ASC'
    END;

    SET @SortBy = CASE LOWER(LTRIM(RTRIM(ISNULL(@SortBy, ''))))
        WHEN 'vid' THEN 'VId'
        WHEN 'videotitle' THEN 'VideoTitle'
        WHEN 'orderid' THEN 'OrderId'
        WHEN 'iscompleted' THEN 'IsCompleted'
        WHEN 'completedon' THEN 'CompletedOn'
        ELSE 'OrderId'
    END;

    -- STEP 2: Retrieve required training videos.
    ;WITH RequiredVideos AS
    (
        SELECT
            M.VId,
            ISNULL(M.Training, N'') AS VideoTitle,
            ISNULL(M.OrderId, 0) AS OrderId
        FROM [LHub].[TBL_TDS_MenuLists_Master] M
        WHERE M.ProcessTraining = @TrackedProcessId
          AND M.VFlag = 1
          AND M.Active = 1
          AND NULLIF(LTRIM(RTRIM(M.VideoId)), N'') IS NOT NULL
    ),
    CompletedVideos AS
    (
        SELECT
            C.VId,
            MAX(C.CompletedOn) AS CompletedOn
        FROM [LHub].[TBL_TDS_Video_Completion] C
        WHERE C.UserId = @UserId
          AND C.Active = 1
        GROUP BY C.VId
    ),
    VideoDetails AS
    (
        SELECT
            R.VId,
            R.VideoTitle,
            R.OrderId,
            CAST(
                CASE
                    WHEN C.VId IS NOT NULL THEN 1
                    ELSE 0
                END AS BIT
            ) AS IsCompleted,
            C.CompletedOn
        FROM RequiredVideos R
        LEFT JOIN CompletedVideos C
            ON C.VId = R.VId
    )
    SELECT
        VId,
        VideoTitle,
        OrderId,
        IsCompleted,
        CompletedOn
    INTO #VideoDetails
    FROM VideoDetails
    WHERE
        (
            @IsCompleted IS NULL
            OR IsCompleted = @IsCompleted
        )
        AND
        (
            @Search IS NULL
            OR VideoTitle LIKE N'%' + @Search + N'%'
            OR CONVERT(NVARCHAR(20), VId)
                LIKE N'%' + @Search + N'%'
        );

    -- STEP 3: Calculate pagination offset.
    DECLARE @Offset BIGINT =
        (CAST(@Page AS BIGINT) - 1) * @PageSize;

    -- STEP 4: Apply allowlisted sorting.
    DECLARE @OrderBy NVARCHAR(200) =
        QUOTENAME(@SortBy) + N' ' + @SortDirection
        + CASE
            WHEN @SortBy = 'VId' THEN N''
            ELSE N', [VId] ASC'
        END;

    DECLARE @SQL NVARCHAR(MAX) = N'
        SELECT
            VId,
            VideoTitle,
            OrderId,
            IsCompleted,
            CompletedOn
        FROM #VideoDetails
        ORDER BY ' + @OrderBy + N'
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;';

    -- RESULT SET 1: Paginated video records.
    EXEC sys.sp_executesql
        @SQL,
        N'@Offset BIGINT, @PageSize INT',
        @Offset = @Offset,
        @PageSize = @PageSize;

    -- RESULT SET 2: Total filtered record count.
    SELECT
        COUNT(1) AS TotalCount
    FROM #VideoDetails;

    -- RESULT SET 3: GlobalTable columns.
    SELECT
        Field,
        Header,
        Type,
        Sortable,
        SortKey
    FROM (VALUES
        ('vId', 'Video ID', 'number', 1, 'VId'),
        ('videoTitle', 'Video Title', 'text', 1, 'VideoTitle'),
        ('orderId', 'Order', 'number', 1, 'OrderId'),
        ('isCompleted', 'Completed', 'boolean', 1, 'IsCompleted'),
        ('completedOn', 'Completed On', 'date', 1, 'CompletedOn')
    ) C(
        Field,
        Header,
        Type,
        Sortable,
        SortKey
    );

    -- RESULT SET 4: GlobalTable actions.
    SELECT
        Label,
        Type,
        Method,
        Variant,
        HideWhenField,
        HideWhenEquals,
        Icon
    FROM (VALUES
        (
            'View',
            'link',
            'viewTrainingVideo',
            CAST(NULL AS NVARCHAR(30)),
            CAST(NULL AS NVARCHAR(50)),
            CAST(NULL AS BIT),
            'pi pi-eye'
        )
    ) A(
        Label,
        Type,
        Method,
        Variant,
        HideWhenField,
        HideWhenEquals,
        Icon
    );

    -- RESULT SET 5: GlobalTable filters.
    SELECT
        Field,
        Label,
        InputType,
        Format,
        DropdownFunction,
        IsRequired,
        DefaultValue
    FROM (VALUES
        (
            'isCompleted',
            'Completion Status',
            'dropdown',
            CAST(NULL AS NVARCHAR(20)),
            CAST('getVideoCompletionStatus' AS NVARCHAR(100)),
            CAST(0 AS BIT),
            CAST(NULL AS NVARCHAR(50))
        )
    ) F(
        Field,
        Label,
        InputType,
        Format,
        DropdownFunction,
        IsRequired,
        DefaultValue
    );

    DROP TABLE #VideoDetails;
END;
GO
