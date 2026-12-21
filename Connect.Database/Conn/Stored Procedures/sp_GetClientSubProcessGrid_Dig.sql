
/*
===============================================================================
Procedure Name : [Conn].[sp_GetClientSubProcessGrid_Dig]

Description    : Retrieves Client Sub Process records (ParentID IS NOT NULL)
                 for the Global Grid. Can be filtered to a single parent
                 process using @ParentId.
                 Supports pagination, searching, and dynamic sorting.

Table Used     : [Conn].[TBL_CLIENT_COMPILED]
                 [Conn].[TBL_CLIENT_DETAILS_LIST]

Actual Columns :
                 CompiledId, ClientId, ClientName, ParentId, Process,
                 SubProcess, Active, EffDate, SubprocessCreatedBy,
                 SubprocessCreatedDate, SubprocessUpdatedBy,
                 SubprocessUpdatedDate

Result Sets    :
                 1. Paginated Sub Process records.
                 2. Total record count.
                 3. Grid column configuration.
                 4. Grid action configuration.
                 5. Grid filter configuration.

-- Test execution
EXEC [Conn].[sp_GetClientSubProcessGrid_Dig]
    @ClientId = 75,
    @Page = 1,
    @PageSize = 10;

EXEC [Conn].[sp_GetClientSubProcessGrid_Dig]
    @ClientId = 75,
    @ParentId = 12,
    @Active = 1;

Created By     : Karthikeyan
Created Date   : 2026-12-14

Modified By    : Sathish Kumar
Modified Date  : 2026-12-17
Modification   : View to Actions on grid
===============================================================================
*/

CREATE PROCEDURE [Conn].[sp_GetClientSubProcessGrid_Dig]
(
    @ClientId INT,
    @ParentId INT = NULL,
    @Page INT = 1,
    @PageSize INT = 10,
    @Search NVARCHAR(200) = NULL,
    @SortBy NVARCHAR(50) = 'SubProcess',
    @SortDirection NVARCHAR(4) = 'ASC',
    @Active INT = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    -- 1. Pagination
    SET @Page = CASE WHEN @Page < 1 THEN 1 ELSE @Page END;
    SET @PageSize = CASE WHEN @PageSize < 1 THEN 10
                         WHEN @PageSize > 200 THEN 200
                         ELSE @PageSize END;

    -- 2. Normalize parameters
    SET @Search = NULLIF(LTRIM(RTRIM(@Search)), '');
    SET @SortDirection = CASE WHEN UPPER(@SortDirection) = 'DESC' THEN 'DESC' ELSE 'ASC' END;

    -- 3. Validate sorting columns (aliases used in the temp table)
    IF @SortBy NOT IN ('CompiledId','ClientName','Process','SubProcess','Active','EffDate','SubprocessCreatedByName')
        SET @SortBy = 'SubProcess';

    DECLARE @OrderBy NVARCHAR(200) = QUOTENAME(@SortBy) + ' ' + @SortDirection
        + CASE WHEN @SortBy = 'CompiledId' THEN '' ELSE ', [CompiledId] ASC' END;

    DECLARE @SQL NVARCHAR(MAX) = N'
        SELECT
            s.CompiledID               AS CompiledId,
            s.ClientID                 AS ClientId,
            cl.ClientName              AS ClientName,
            s.ParentID                 AS ParentId,
            p.Process                  AS Process,
            s.Sub_Process              AS SubProcess,
            s.Active                   AS Active,
            s.Eff_Date                 AS EffDate,
            s.Subprocess_Createdby     AS SubprocessCreatedBy,
            COALESCE(
                NULLIF(LTRIM(RTRIM(CONCAT(
                LTRIM(RTRIM(u.First_Name)),
                '' '',
                LTRIM(RTRIM(u.Last_Name))
                ))), ''''),
                CONVERT(NVARCHAR(20), s.Subprocess_Createdby)
                ) AS SubprocessCreatedByName,
            s.Subprocess_Createddate   AS SubprocessCreatedDate,
            s.Subprocess_Updatedby     AS SubprocessUpdatedBy,
            s.Subprocess_Updateddate   AS SubprocessUpdatedDate
        INTO #Filtered
        FROM [Conn].[TBL_CLIENT_COMPILED] s
        LEFT JOIN [Conn].[TBL_CLIENT_DETAILS_LIST] cl
               ON cl.ClientId = s.ClientID
        LEFT JOIN [Conn].[TBL_USERS_MASTERS] u
               ON u.User_ID = s.Subprocess_Createdby
        OUTER APPLY (
            SELECT TOP 1 x.Process
            FROM [Conn].[TBL_CLIENT_COMPILED] x
            WHERE x.PSID = s.ParentID
              AND x.ClientID = s.ClientID
              AND x.ParentID IS NULL
            ORDER BY x.CompiledID
        ) p
        WHERE s.ClientID = @ClientId
          AND s.ParentID IS NOT NULL
          AND (@ParentId IS NULL OR s.ParentID = @ParentId)
          AND (@Active IS NULL OR s.Active = @Active)
          AND (
                @Search IS NULL
                OR s.Sub_Process LIKE ''%'' + @Search + ''%''
                OR p.Process     LIKE ''%'' + @Search + ''%''
              );

        -- Result 1: Sub Process records
        SELECT * FROM #Filtered
        ORDER BY ' + @OrderBy + N'
        OFFSET (@Page - 1) * @PageSize ROWS
        FETCH NEXT @PageSize ROWS ONLY;

        -- Result 2: Total count
        SELECT COUNT(1) AS TotalCount FROM #Filtered;
    ';

    EXEC sp_executesql @SQL,
        N'@ClientId INT, @ParentId INT, @Search NVARCHAR(200), @Page INT, @PageSize INT, @Active INT',
        @ClientId = @ClientId, @ParentId = @ParentId, @Search = @Search,
        @Page = @Page, @PageSize = @PageSize, @Active = @Active;

    -- 4. Result 3: Grid columns
    SELECT Field, Header, Type, Sortable, SortKey
    FROM (VALUES
       -- ('compiledId', 'ID',          'number', 1, 'CompiledId'),
        ('clientName', 'Client',      'text',   1, 'ClientName'),
        ('process',    'Process',     'text',   1, 'Process'),
        ('subProcess', 'Sub Process', 'text',   1, 'SubProcess'),       
        ('effDate',    'Eff. Date',   'date',   1, 'EffDate'),
         ('subprocessCreatedByName', 'Created By', 'text', 1, 'SubprocessCreatedByName'),
         ('SubprocessCreatedDate',    'Created Date',   'date',   1, 'SubprocessCreatedDate'),
        ('active',     'Active',      'number', 1, 'Active')
    ) C(Field, Header, Type, Sortable, SortKey);

    -- 5. Result 4: Grid actions
    SELECT *
    FROM (VALUES
        ('actions', 'Actions','button', 'viewProcess',      NULL, Null ,Null , 'pi pi-eye',  NULL, '140px', NULL),
        ('actions', 'Edit',   'button', 'editSubProcess',   NULL,     'AllowedRole', '500', 'pi pi-pencil', NULL, '140px', NULL),
        ('actions', 'Delete', 'button', 'deleteSubProcess', 'danger', 'AllowedRole', '500', 'pi pi-trash',  NULL, '140px', NULL),           
        ('actions', 'Delete', 'button', 'deleteSubProcess','danger', 'active', CAST(0 AS int), 'pi pi-trash', NULL, NULL, NULL),
        ('active', 'Style', 'badge', 'active', NULL, NULL, NULL, NULL, 'value == 1 ? "background-color:#dcfce7;color:#166534;padding:4px 8px;border-radius:6px;" : "background-color:#fee2e2;color:#991b1b;padding:4px 8px;border-radius:6px;"', NULL, NULL)
    ) A (FieldName, Label, Type, Method, Variant, HideWhenField, HideWhenEquals, Icon, CssClass, Width, DateFormat);

    -- 6. Result 5: Grid filters
    SELECT Field, Label, InputType, Format, DropdownFunction, IsRequired, DefaultValue
    FROM (VALUES
        ('active', 'Active Only', 'checkbox',
            CAST(NULL AS NVARCHAR(20)), CAST(NULL AS NVARCHAR(100)), 0,
            1)
    ) F(Field, Label, InputType, Format, DropdownFunction, IsRequired, DefaultValue);
END;