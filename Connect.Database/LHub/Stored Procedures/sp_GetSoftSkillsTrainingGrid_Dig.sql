/*
    Created By    : Vasudevan M
    Created Date  : 2026-12-15
    Procedure     : LHub.sp_GetSoftSkillsTrainingGrid_Dig

    Description   :
        Returns Process, Module, or Subprocess data
        for the CONNECT LearnHub Global Table.

    Result Sets   :
        1. Paginated records
        2. Total record count
        3. Grid columns
        4. Grid actions
        5. Grid filters

    @GridType     : PROCESS / MODULE / SUBPROCESS
    @Active       : 1 = Active, 0 = Inactive, NULL = All

    Notes:
        - Legacy Path is not used for classification.
        - Module detection supports VFlag NULL or 0.
        - Subprocess detection uses hierarchy columns.
        - Sorting uses a validated whitelist.

    EXEC LHub.sp_GetSoftSkillsTrainingGrid_Dig
        @GridType = 'PROCESS',
        @Page = 1,
        @PageSize = 10;

    EXEC LHub.sp_GetSoftSkillsTrainingGrid_Dig
        @GridType = 'MODULE',
        @Page = 1,
        @PageSize = 10;

    EXEC LHub.sp_GetSoftSkillsTrainingGrid_Dig
        @GridType = 'SUBPROCESS',
        @Page = 1,
        @PageSize = 10;

    Modified By    : Sathish Kumar
    Modified Date  : 2026-12-17
    Modification    : Modified page validation logic to ensure @Page is at least 1 and @PageSize is between 1 and 200.
*/

CREATE OR ALTER PROCEDURE LHub.sp_GetSoftSkillsTrainingGrid_Dig
(
    @GridType NVARCHAR(20),
    @Page INT = 1,
    @PageSize INT = 10,
    @Search NVARCHAR(200) = NULL,
    @SortBy NVARCHAR(50) = N'Training',
    @SortDirection NVARCHAR(4) = N'DESC',
    @Active BIT = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    -- STEP 1: Normalize parameters
    SET @GridType = UPPER(LTRIM(RTRIM(@GridType)));
    SET @Page = CASE WHEN ISNULL(@Page, 0) < 1 THEN 1 ELSE @Page END;

    SET @PageSize = CASE
        WHEN ISNULL(@PageSize, 0) < 1 THEN 10
        WHEN @PageSize > 200 THEN 200
        ELSE @PageSize
    END;

    SET @Search = NULLIF(LTRIM(RTRIM(@Search)), N'');

    SET @SortDirection = CASE
        WHEN UPPER(@SortDirection) = N'DESC' THEN N'DESC'
        ELSE N'ASC'
    END;

    IF @SortBy IS NULL OR @SortBy NOT IN
    (
        N'VId', N'Training', N'ProcessName',
        N'ModuleName', N'IsVideo', N'OrderId', N'Active'
    )
        SET @SortBy = N'VId';

    -- STEP 2: Build hierarchy-aware grid records
    SELECT
        T.VId,
        T.Training,
        T.ProcessTraining,
        T.ParentId,
        P.Training AS ProcessName,
        M.Training AS ModuleName,
        T.VideoId,
        T.VFlag,
        T.OrderId,
        CAST(
            CASE WHEN T.VFlag = 1 THEN 1 ELSE 0 END
            AS BIT
        ) AS IsVideo,
        T.Active
    INTO #GridRows
    FROM LHub.TBL_TDS_MenuLists_Master T
    LEFT JOIN LHub.TBL_TDS_MenuLists_Master P
        ON P.VId = T.ProcessTraining
       AND P.ProcessTraining IS NULL
       AND P.ParentId IS NULL
    LEFT JOIN LHub.TBL_TDS_MenuLists_Master M
        ON M.VId = T.ParentId
       AND M.ProcessTraining = T.ProcessTraining
       AND M.ParentId = M.ProcessTraining
    WHERE
        (
            @GridType = N'PROCESS'
            AND T.ProcessTraining IS NULL
            AND T.ParentId IS NULL
        )
        OR
        (
            @GridType = N'MODULE'
            AND T.ProcessTraining IS NOT NULL
            AND T.ParentId = T.ProcessTraining
            AND (T.VFlag IS NULL OR T.VFlag = 0)
        )
        OR
        (
            @GridType = N'SUBPROCESS'
            AND T.ProcessTraining IS NOT NULL
            AND T.ParentId IS NOT NULL
            AND T.ParentId <> T.ProcessTraining
        );

    -- STEP 3: Apply active status and search
    SELECT *
    INTO #FilteredRows
    FROM #GridRows
    WHERE (@Active IS NULL OR Active = @Active)
      AND
      (
          @Search IS NULL
          OR Training LIKE N'%' + @Search + N'%'
          OR ProcessName LIKE N'%' + @Search + N'%'
          OR ModuleName LIKE N'%' + @Search + N'%'
          OR CONVERT(NVARCHAR(20), VId) LIKE N'%' + @Search + N'%'
          OR VideoId LIKE N'%' + @Search + N'%'
      );

    -- STEP 4: Result 1 - Paginated records
    DECLARE @OrderBy NVARCHAR(200) =
        QUOTENAME(@SortBy) + N' ' + @SortDirection
        + CASE WHEN @SortBy = N'VId'
               THEN N''
               ELSE N', VId DESC'
          END;

    DECLARE @SQL NVARCHAR(MAX) = N'
        SELECT
            VId,
            Training,
            ProcessTraining,
            ParentId,
            ProcessName,
            ModuleName,
            VideoId,
            VFlag,
            OrderId,
            IsVideo,
            Active
        FROM #FilteredRows
        ORDER BY ' + @OrderBy + N'
        OFFSET (@Page - 1) * @PageSize ROWS
        FETCH NEXT @PageSize ROWS ONLY;';

    EXEC sys.sp_executesql
        @SQL,
        N'@Page INT, @PageSize INT',
        @Page = @Page,
        @PageSize = @PageSize;

    -- STEP 5: Result 2 - Total count
    SELECT COUNT(1) AS TotalCount
    FROM #FilteredRows;

    -- STEP 6: Result 3 - Grid columns
    IF @GridType = N'PROCESS'
    BEGIN
        SELECT Field, Header, Type, Sortable, SortKey
        FROM (VALUES
            ('vId', 'ID', 'number', 1, 'VId'),
            ('training', 'Process Name', 'text', 1, 'Training'),
            ('active', 'Active', 'number', 1, 'Active')
        ) C(Field, Header, Type, Sortable, SortKey);
    END
    ELSE IF @GridType = N'MODULE'
    BEGIN
        SELECT Field, Header, Type, Sortable, SortKey
        FROM (VALUES
            ('vId', 'ID', 'number', 1, 'VId'),
            ('processName', 'Process', 'text', 1, 'ProcessName'),
            ('training', 'Module Name', 'text', 1, 'Training'),
            ('active', 'Active', 'number', 1, 'Active')
        ) C(Field, Header, Type, Sortable, SortKey);
    END
    ELSE
    BEGIN
        SELECT Field, Header, Type, Sortable, SortKey
        FROM (VALUES
            ('vId', 'ID', 'number', 1, 'VId'),
            ('processName', 'Process', 'text', 1, 'ProcessName'),
            ('training', 'SubProcess Name', 'text', 1, 'Training'),
            ('moduleName', 'Module', 'text', 1, 'ModuleName'),
            ('active', 'Active', 'number', 1, 'Active')
        ) C(Field, Header, Type, Sortable, SortKey);
    END;

    -- STEP 7: Result 4 - Grid actions
    SELECT *
    FROM (VALUES
        (
            'actions', 'Actions', 'button', 'editRecord',
            CAST(NULL AS NVARCHAR(30)),
            CAST(NULL AS NVARCHAR(50)),
            CAST(NULL AS NVARCHAR(50)),
            'pi pi-pencil',
            CAST(NULL AS NVARCHAR(100)),
            CAST(NULL AS NVARCHAR(20)),
            CAST(NULL AS NVARCHAR(30))
        ),
        (
            'actions', 'Delete', 'button', 'deleteRecord',
            'danger', NULL, NULL, 'pi pi-trash',
            NULL, NULL, NULL
        ),
        (
            'active', 'Style', 'badge', 'active',
            NULL, NULL, NULL, NULL,
            'value == 1 ? "background-color:#dcfce7;color:#166534;padding:4px 8px;border-radius:6px;" : "background-color:#fee2e2;color:#991b1b;padding:4px 8px;border-radius:6px;"',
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

    -- STEP 8: Result 5 - Grid filters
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
            'active',
            'Active Only',
            'checkbox',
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
END;
