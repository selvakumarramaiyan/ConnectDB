
/*
    ===============================================================================
    Procedure Name : [Conn].[sp_Get_RoleTypes_Grid_Dig]

    Description    : Gets role types for the Role Types grid.
                     Supports search, sorting, pagination, and active status filtering.
                     Returns role records, total count, grid columns, actions,
                     and filter settings.

    Table Used     : [Conn].[TBL_ROLETYPES]
    
    Sample 
    Execution      : EXEC [Conn].[sp_Get_RoleTypes_Grid_Dig];

    Created By     : Jabeena J
    Created Date   : 2026-12-03

    Modified By    : Sathish Kumar
    Modified Date  : 2026-12-17
    Changes Made   : View to Actions on grid
    ===============================================================================
*/

CREATE OR ALTER PROCEDURE [Conn].[sp_Get_RoleTypes_Grid_Dig]
(
    @Page INT = 1,
    @PageSize INT = 10,
    @Search NVARCHAR(200) = NULL,
    @SortBy NVARCHAR(50) = 'RoleName',
    @SortDirection NVARCHAR(4) = 'ASC',
    @Active BIT = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    ------------------------------------------------------------
    -- 1. Pagination Validation
    ------------------------------------------------------------
    SET @Page = CASE
                    WHEN @Page < 1 THEN 1
                    ELSE @Page
                END;

    SET @PageSize = CASE
                        WHEN @PageSize < 1 THEN 10
                        WHEN @PageSize > 200 THEN 200
                        ELSE @PageSize
                    END;

    ------------------------------------------------------------
    -- 2. Search Validation
    ------------------------------------------------------------
    SET @Search = NULLIF(LTRIM(RTRIM(@Search)), '');

    ------------------------------------------------------------
    -- 3. Sort Direction Validation
    ------------------------------------------------------------
    SET @SortDirection =
        CASE
            WHEN UPPER(@SortDirection) = 'DESC' THEN 'DESC'
            ELSE 'ASC'
        END;

    ------------------------------------------------------------
    -- 4. Allowed Sort Columns
    ------------------------------------------------------------
    IF @SortBy NOT IN
    (
        'RoleID',
        'RoleName',
        'Active'
    )
    BEGIN
        SET @SortBy = 'RoleName';
    END;

    ------------------------------------------------------------
    -- 5. Build Safe ORDER BY
    ------------------------------------------------------------
    DECLARE @OrderBy NVARCHAR(200);

    SET @OrderBy =
        QUOTENAME(@SortBy) + N' ' + @SortDirection
        + CASE
              WHEN @SortBy = 'RoleID'
                  THEN N''
              ELSE N', RoleID ASC'
          END;

    ------------------------------------------------------------
    -- 6. Grid Query
    ------------------------------------------------------------
    DECLARE @SQL NVARCHAR(MAX);

    SET @SQL = N'
        SELECT
            R.RoleID,
            R.RoleName,
            R.Active
        INTO #FilteredRoles
        FROM [Conn].[TBL_ROLETYPES] R
        WHERE
            (@Active IS NULL OR R.Active = @Active)
            AND
            (
                @Search IS NULL
                OR R.RoleName LIKE ''%'' + @Search + ''%''
                OR CONVERT(NVARCHAR(20), R.RoleID)
                    LIKE ''%'' + @Search + ''%''
            );

        --------------------------------------------------------
        -- Result Set 1 : Grid Data
        --------------------------------------------------------
        SELECT
            RoleID,
            RoleName,
            Active
        FROM #FilteredRoles
        ORDER BY ' + @OrderBy + N'
        OFFSET (@Page - 1) * @PageSize ROWS
        FETCH NEXT @PageSize ROWS ONLY;

        --------------------------------------------------------
        -- Result Set 2 : Total Count
        --------------------------------------------------------
        SELECT COUNT(1) AS TotalCount
        FROM #FilteredRoles;
    ';

    EXEC sp_executesql
        @SQL,
        N'
            @Search NVARCHAR(200),
            @Page INT,
            @PageSize INT,
            @Active BIT
        ',
        @Search = @Search,
        @Page = @Page,
        @PageSize = @PageSize,
        @Active = @Active;

    ------------------------------------------------------------
    -- Result Set 3 : Grid Columns
    ------------------------------------------------------------
    SELECT
        Field,
        Header,
        Type,
        Sortable,
        SortKey
    FROM
    (
        VALUES
            ('roleId',   'Role ID',   'number',  1, 'RoleID'),
            ('roleName', 'Role Name', 'text',    1, 'RoleName'),
            ('active',   'Active',    'boolean', 1, 'Active')
    ) C(Field, Header, Type, Sortable, SortKey);

    ------------------------------------------------------------
    -- Result Set 4 : Grid Actions
    ------------------------------------------------------------
    SELECT
        FieldName,
        Label,
        Type,
        Method,
        Variant,
        HideWhenField,
        HideWhenEquals,
        Icon,
        CssClass
    FROM
    (
        VALUES
            ('actions', 'Actions', 'link', 'viewRole', NULL, NULL, NULL, 'pi pi-eye', NULL),
            ('actions', 'Edit', 'button', 'editRole', NULL, NULL, NULL, 'pi pi-pencil', NULL),
            ('actions', 'Deactivate', 'button', 'deactivateRole', 'danger', 'active', CAST(0 AS INT), 'pi pi-trash', NULL),
            ('active', 'Style', 'badge', 'active', 'success', 'active', CAST(0 AS BIT), CAST(NULL AS NVARCHAR(100)),
                'background-color: #dcfce7 !important; color: #166534 !important; padding: 4px 8px !important; border-radius: 6px !important;'),
            ('active', 'Style', 'badge', 'active', 'danger', 'active', CAST(1 AS BIT), CAST(NULL AS NVARCHAR(100)),
                'background-color: #fee2e2 !important; color: #991b1b !important; padding: 4px 8px !important; border-radius: 6px !important;')
    ) A(FieldName, Label, Type, Method, Variant, HideWhenField, HideWhenEquals, Icon, CssClass);

    ------------------------------------------------------------
    -- Result Set 5 : Grid Filters
    ------------------------------------------------------------
    SELECT
        Field,
        Label,
        InputType,
        Format,
        DropdownFunction,
        IsRequired,
        DefaultValue
    FROM
    (
        VALUES
            ('active', 'Active Only', 'checkbox', CAST(NULL AS NVARCHAR(20)),
                CAST(NULL AS NVARCHAR(100)), 0, 1)
    ) F(Field, Label, InputType, Format, DropdownFunction, IsRequired, DefaultValue);

END;
GO