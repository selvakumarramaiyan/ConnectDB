
/*
    Created By    : Vasudevan M
    Created Date  : 2026-12-09
    Procedure     : LHub.sp_Get_TDS_DashboardVideoGrid_Dig

    Description   :
        Retrieves employee Soft Skills video completion
        records for the CONNECT GlobalTable component.

    Features:
        1. Server-side pagination.
        2. Search by video title or video ID.
        3. Dynamic sorting with allowed columns.
        4. Completion-status filtering.
        5. Dynamic grid column configuration.
        6. No dashboard action buttons.
        7. GlobalTable filter configuration.
        8. Maintains five result sets.

    Result Sets:
        1. Paginated video records.
        2. Total filtered record count.
        3. Grid columns.
        4. Empty grid actions.
        5. Grid filters.

    Completion Status:
        NULL = All
        1    = Completed
        0    = Incomplete

    Modified Date : 2026-12-15
    Modification  :
        Removed dashboard View action.
        Preserved empty action result set for Dapper.
        Standardized grid metadata.
        Retained OrderId ascending as default sorting.
*/

CREATE PROCEDURE [LHub].[sp_Get_TDS_DashboardVideoGrid_Dig]
(
    @UserId INT,
    @TrackedProcessId INT,
    @Page INT = 1,
    @PageSize INT = 10,
    @Search NVARCHAR(200) = NULL,
    @SortBy NVARCHAR(50) = N'OrderId',
    @SortDirection NVARCHAR(4) = N'ASC',
    @IsCompleted BIT = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    -- STEP 1: Validate input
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
        WHEN UPPER(LTRIM(RTRIM(ISNULL(@SortDirection, N'')))) = N'DESC'
            THEN N'DESC'
        ELSE N'ASC'
    END;

    SET @SortBy = CASE
        LOWER(LTRIM(RTRIM(ISNULL(@SortBy, N''))))
        WHEN N'vid' THEN N'VId'
        WHEN N'videotitle' THEN N'VideoTitle'
        WHEN N'orderid' THEN N'OrderId'
        WHEN N'iscompleted' THEN N'IsCompleted'
        WHEN N'completedon' THEN N'CompletedOn'
        ELSE N'OrderId'
    END;

    -- STEP 2: Retrieve tracked videos and completion status
    ;WITH RequiredVideos AS
    (
        SELECT
            M.VId,
            ISNULL(M.Training, N'') AS VideoTitle,
            ISNULL(M.OrderId, 0) AS OrderId
        FROM [LHub].[TBL_TDS_MenuLists_Master] M
        WHERE M.ProcessTraining = @TrackedProcessId
          AND M.ParentId IS NOT NULL
          AND M.ParentId <> M.ProcessTraining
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

    -- STEP 3: Calculate pagination offset
    DECLARE @Offset BIGINT =
        (CAST(@Page AS BIGINT) - 1) * @PageSize;

    -- STEP 4: Dynamic sorting
    DECLARE @OrderBy NVARCHAR(200) =
        QUOTENAME(@SortBy) + N' ' + @SortDirection
        + CASE
            WHEN @SortBy = N'VId' THEN N''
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

    -- RESULT SET 1: Paginated video records
    EXEC sys.sp_executesql
        @SQL,
        N'@Offset BIGINT, @PageSize INT',
        @Offset = @Offset,
        @PageSize = @PageSize;

    -- RESULT SET 2: Total filtered record count
    SELECT COUNT(1) AS TotalCount
    FROM #VideoDetails;

    -- RESULT SET 3: GlobalTable columns
    SELECT
        Field,
        Header,
        Type,
        Sortable,
        SortKey
    FROM (VALUES
        (N'vId', N'Video ID', N'number', 1, N'VId'),
        (N'videoTitle', N'Video Title', N'text', 1, N'VideoTitle'),
        (N'orderId', N'Order', N'number', 1, N'OrderId'),
        (N'isCompleted', N'Completed', N'boolean', 1, N'IsCompleted'),
        (N'completedOn', N'Completed On', N'date', 1, N'CompletedOn')
    ) C
    (
        Field,
        Header,
        Type,
        Sortable,
        SortKey
    );

    -- RESULT SET 4: Empty actions (dashboard is read-only)
    SELECT
        CAST(NULL AS NVARCHAR(50)) AS FieldName,
        CAST(NULL AS NVARCHAR(100)) AS Label,
        CAST(NULL AS NVARCHAR(30)) AS Type,
        CAST(NULL AS NVARCHAR(100)) AS Method,
        CAST(NULL AS NVARCHAR(30)) AS Variant,
        CAST(NULL AS NVARCHAR(50)) AS HideWhenField,
        CAST(NULL AS NVARCHAR(50)) AS HideWhenEquals,
        CAST(NULL AS NVARCHAR(100)) AS Icon,
        CAST(NULL AS NVARCHAR(100)) AS CssClass,
        CAST(NULL AS NVARCHAR(20)) AS Width,
        CAST(NULL AS NVARCHAR(30)) AS DateFormat
    WHERE 1 = 0;

    -- RESULT SET 5: GlobalTable filters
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
            N'isCompleted',
            N'Completion Status',
            N'dropdown',
            CAST(NULL AS NVARCHAR(20)),
            CAST(N'getVideoCompletionStatus' AS NVARCHAR(100)),
            CAST(0 AS BIT),
            CAST(NULL AS NVARCHAR(50))
        )
    ) F
    (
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
