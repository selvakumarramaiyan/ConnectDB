/*
===============================================================================
Created By    : Vasudevan M
Created Date  : 2026-12-15
Procedure     : LHub.sp_GetSoftSkillsArchivesGrid_Dig

Description   :
    Retrieves Soft Skills Archives from
    LHub.Tbl_SoftSkills_Download_Info for the CONNECT LearnHub GlobalTable.

Features:
    1. Server-side pagination.
    2. Global search.
    3. Dynamic sorting with allowed columns.
    4. Active/inactive filtering.
    5. Recently added records first (DownId DESC).
    6. Dynamic grid column configuration.
    7. View PDF, Edit and Delete actions.
    8. GlobalTable filter configuration.
    9. Active status badge configuration.

Table Used:
    LHub.Tbl_SoftSkills_Download_Info

Result Sets:
    1. Paginated archive records.
    2. Total filtered record count.
    3. Grid columns.
    4. Grid actions.
    5. Grid filters.

Parameters:
    @Page          - Current page number.
    @PageSize      - Records per page (1 to 200).
    @Search        - Global search text.
    @SortBy        - Column to sort.
    @SortDirection - ASC or DESC.
    @Active        - 1 = Active, 0 = Inactive, NULL = All.

Sample Executions:

-- Active records only
EXEC [LHub].[sp_GetSoftSkillsArchivesGrid_Dig]
    @Page = 1,
    @PageSize = 50,
    @Active = 1;

-- Active and inactive records
EXEC [LHub].[sp_GetSoftSkillsArchivesGrid_Dig]
    @Page = 1,
    @PageSize = 50,
    @Active = NULL;

Modified By   : Sathish Kumar
Modified Date : 2026-12-17
Modification  : View to Actions

Modified Date : 2026-12-24
Modification  : Added Active column and status badge configuration.
===============================================================================
*/

CREATE PROCEDURE [LHub].[sp_GetSoftSkillsArchivesGrid_Dig]
(
    @Page INT = 1,
    @PageSize INT = 10,
    @Search NVARCHAR(200) = NULL,
    @SortBy NVARCHAR(50) = N'DownId',
    @SortDirection NVARCHAR(4) = N'DESC',
    @Active BIT = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    -- STEP 1: Normalize pagination
    SET @Page = CASE
        WHEN ISNULL(@Page, 0) < 1 THEN 1
        ELSE @Page
    END;

    SET @PageSize = CASE
        WHEN ISNULL(@PageSize, 0) < 1 THEN 10
        WHEN @PageSize > 200 THEN 200
        ELSE @PageSize
    END;

    -- STEP 2: Normalize search and sorting
    SET @Search = NULLIF(LTRIM(RTRIM(@Search)), N'');

    SET @SortDirection = CASE
        WHEN UPPER(LTRIM(RTRIM(ISNULL(@SortDirection, N'')))) = N'DESC'
            THEN N'DESC'
        ELSE N'ASC'
    END;

    SET @SortBy = CASE LOWER(LTRIM(RTRIM(ISNULL(@SortBy, N''))))
        WHEN N'downid' THEN N'DownId'
        WHEN N'meetingname' THEN N'MeetingName'
        WHEN N'subjectname' THEN N'SubjectName'
        WHEN N'filename' THEN N'FileName'
        WHEN N'orderno' THEN N'OrderNo'
        WHEN N'createddate' THEN N'CreatedDate'
        WHEN N'createdby' THEN N'CreatedBy'
        WHEN N'hasfile' THEN N'HasFile'
        WHEN N'active' THEN N'Active'
        ELSE N'DownId'
    END;

    -- STEP 3: Retrieve and filter archive records
    SELECT
        A.DownID AS DownId,
        ISNULL(A.MeetingName, N'') AS MeetingName,
        ISNULL(A.SubjectName, N'') AS SubjectName,
        ISNULL(A.Filename, N'') AS FileName,
        A.OrderNo,
        A.CreatedDate,
        ISNULL(A.CreatedBy, N'') AS CreatedBy,
        A.Notes,
        ISNULL(A.Active, 0) AS Active,
        CAST(
            CASE
                WHEN NULLIF(LTRIM(RTRIM(A.FilePath)), N'') IS NOT NULL
                    THEN 1
                ELSE 0
            END AS BIT
        ) AS HasFile
    INTO #ArchiveDetails
    FROM [LHub].[Tbl_SoftSkills_Download_Info] A
    WHERE (@Active IS NULL OR A.Active = @Active)
      AND
      (
          @Search IS NULL
          OR A.MeetingName LIKE N'%' + @Search + N'%'
          OR A.SubjectName LIKE N'%' + @Search + N'%'
          OR A.Filename LIKE N'%' + @Search + N'%'
          OR A.CreatedBy LIKE N'%' + @Search + N'%'
          OR A.Notes LIKE N'%' + @Search + N'%'
          OR CONVERT(NVARCHAR(20), A.DownID)
             LIKE N'%' + @Search + N'%'
      );

    -- STEP 4: Calculate pagination offset
    DECLARE @Offset BIGINT =
        (CAST(@Page AS BIGINT) - 1) * @PageSize;

    -- STEP 5: Build dynamic sorting
    DECLARE @OrderBy NVARCHAR(200) =
        QUOTENAME(@SortBy) + N' ' + @SortDirection
        + CASE
            WHEN @SortBy = N'DownId' THEN N''
            ELSE N', [DownId] DESC'
          END;

    DECLARE @SQL NVARCHAR(MAX) = N'
        SELECT
            DownId,
            MeetingName,
            SubjectName,
            FileName,
            OrderNo,
            CreatedDate,
            CreatedBy,
            Notes,
            Active,
            HasFile
        FROM #ArchiveDetails
        ORDER BY ' + @OrderBy + N'
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY;';

    -- RESULT SET 1: Paginated archive records
    EXEC sys.sp_executesql
        @SQL,
        N'@Offset BIGINT, @PageSize INT',
        @Offset = @Offset,
        @PageSize = @PageSize;

    -- RESULT SET 2: Total filtered record count
    SELECT COUNT(1) AS TotalCount
    FROM #ArchiveDetails;

    -- RESULT SET 3: GlobalTable columns
    SELECT
        Field,
        Header,
        Type,
        Sortable,
        SortKey
    FROM (VALUES
        (N'downId', N'Archive ID', N'number', 1, N'DownId'),
        (N'meetingName', N'Training Name', N'text', 1, N'MeetingName'),
        (N'subjectName', N'Subject Name', N'text', 1, N'SubjectName'),
        (N'fileName', N'File Name', N'text', 1, N'FileName'),
        (N'orderNo', N'Order', N'number', 1, N'OrderNo'),
        (N'createdDate', N'Created Date', N'date', 1, N'CreatedDate'),
        (N'createdBy', N'Created By', N'text', 1, N'CreatedBy'),
        (N'hasFile', N'File Available', N'boolean', 1, N'HasFile'),
        (N'active', N'Active', N'number', 1, N'Active')
    ) C
    (
        Field,
        Header,
        Type,
        Sortable,
        SortKey
    );

   -- RESULT SET 4: GlobalTable actions
    SELECT
        FieldName,
        Label,
        Type,
        Method,
        Variant,
        HideWhenField,
        HideWhenEquals,
        Icon,
        CssClass,
        Width,
        DateFormat
    FROM (VALUES
        (
            N'actions', N'Actions', N'link', N'viewArchiveFile',
            CAST(NULL AS NVARCHAR(30)),
            CAST(N'hasFile' AS NVARCHAR(50)),
            CAST(N'false' AS NVARCHAR(50)),
            CAST(N'pi pi-eye' AS NVARCHAR(100)),
            CAST(NULL AS NVARCHAR(300)),
            CAST(NULL AS NVARCHAR(20)),
            CAST(NULL AS NVARCHAR(30))
        ),
        (
            N'actions', N'Delete', N'button', N'deleteArchive',
            N'danger', N'active', N'0', N'pi pi-trash',
            NULL, NULL, NULL
        ),
        (
            N'active', N'Style', N'badge', N'active',
            NULL, NULL, NULL, NULL,
            N'value == 1 ? "background-color:#dcfce7;color:#166534;padding:4px 8px;border-radius:6px;" : "background-color:#fee2e2;color:#991b1b;padding:4px 8px;border-radius:6px;"',
            NULL, NULL
        )
    ) A
    (
        FieldName,
        Label,
        Type,
        Method,
        Variant,
        HideWhenField,
        HideWhenEquals,
        Icon,
        CssClass,
        Width,
        DateFormat
    );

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
            N'active',
            N'Active Only',
            N'checkbox',
            CAST(NULL AS NVARCHAR(20)),
            CAST(NULL AS NVARCHAR(100)),
            0,
            1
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

    DROP TABLE #ArchiveDetails;
END;
GO