
/*
===============================================================================
Procedure Name : [Conn].[sp_GetClientProcessManagerGrid_Dig]

Description    : Retrieves Client Process Manager mappings for the Global Grid.
                 Can be filtered by Process, Manager and User.
                 Supports pagination, searching, and dynamic sorting.

Table Used     : [Conn].[tbl_ClientProcessManager_Dig]
                 [Conn].[TBL_CLIENT_DETAILS_LIST]
                 [Conn].[TBL_CLIENT_COMPILED]
                 [Conn].[TBL_USERS_MASTERS]

Actual Columns :
                 Id, ClientId, ClientName, ProcessId, ProcessName,
                 ManagerUserId, ManagerName, UserId, UserName,
                 Active, CreatedOn, ModifiedOn

Result Sets    :
                 1. Paginated Process Manager records.
                 2. Total record count.
                 3. Grid column configuration.
                 4. Grid action configuration.
                 5. Grid filter configuration.

-- Test execution
EXEC [Conn].[sp_GetClientProcessManagerGrid_Dig]
    @ClientId = 75,
    @Page = 1,
    @PageSize = 10;

EXEC [Conn].[sp_GetClientProcessManagerGrid_Dig]
    @ClientId = 75,
    @ManagerUserId = 101,
    @Active = 1;

Created By     : Karthikeyan
Created Date   : 2026-12-14
===============================================================================
*/

CREATE   PROCEDURE [Conn].[sp_GetClientProcessManagerGrid_Dig]
(
    @ClientId INT = NULL,
    @ProcessId INT = NULL,
    @ManagerUserId INT = NULL,
    @UserId INT = NULL,
    @Page INT = 1,
    @PageSize INT = 10,
    @Search NVARCHAR(200) = NULL,
    @SortBy NVARCHAR(50) = 'Id',
    @SortDirection NVARCHAR(4) = 'DESC',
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
    SET @SortDirection = CASE WHEN UPPER(@SortDirection) = 'ASC' THEN 'ASC' ELSE 'DESC' END;

    -- 3. Validate sorting columns (aliases used in the temp table)
    IF @SortBy NOT IN
    (
        'Id','ClientName','ProcessName','ManagerName','UserName',
        'Active','CreatedOn','ModifiedOn'
    )
        SET @SortBy = 'Id';

    DECLARE @OrderBy NVARCHAR(200) = QUOTENAME(@SortBy) + ' ' + @SortDirection
        + CASE WHEN @SortBy = 'Id' THEN '' ELSE ', [Id] DESC' END;

    DECLARE @SQL NVARCHAR(MAX) = N'
        SELECT
            m.Id                AS Id,
            m.ClientId          AS ClientId,
            cl.ClientName       AS ClientName,
            m.ProcessId         AS ProcessId,
            p.Process           AS ProcessName,
            m.ManagerUserId     AS ManagerUserId,
            LTRIM(RTRIM(CONCAT(mgr.First_Name, '' '', mgr.Last_Name)))  AS ManagerName,
            m.UserId            AS UserId,
            LTRIM(RTRIM(CONCAT(usr.First_Name, '' '', usr.Last_Name)))  AS UserName,
            m.Active            AS Active,
            m.CreatedOn         AS CreatedOn,
            m.ModifiedOn        AS ModifiedOn
        INTO #Filtered
        FROM [Conn].[tbl_ClientProcessManager_Dig] m
        LEFT JOIN [Conn].[TBL_CLIENT_DETAILS_LIST] cl
               ON cl.ClientId = m.ClientId
        LEFT JOIN [Conn].[TBL_CLIENT_COMPILED] p
               ON p.CompiledID = m.ProcessId
        LEFT JOIN [Conn].[TBL_USERS_MASTERS] mgr
               ON mgr.User_ID = m.ManagerUserId
        LEFT JOIN [Conn].[TBL_USERS_MASTERS] usr
               ON usr.User_ID = m.UserId
        WHERE (@ClientId IS NULL OR m.ClientId = @ClientId)
          AND (@ProcessId IS NULL OR m.ProcessId = @ProcessId)
          AND (@ManagerUserId IS NULL OR m.ManagerUserId = @ManagerUserId)
          AND (@UserId IS NULL OR m.UserId = @UserId)
          AND (@Active IS NULL OR m.Active = @Active)
          AND (
                @Search IS NULL
                OR cl.ClientName  LIKE ''%'' + @Search + ''%''
                OR p.Process      LIKE ''%'' + @Search + ''%''
                OR mgr.First_Name LIKE ''%'' + @Search + ''%''
                OR mgr.Last_Name  LIKE ''%'' + @Search + ''%''
                OR usr.First_Name LIKE ''%'' + @Search + ''%''
                OR usr.Last_Name  LIKE ''%'' + @Search + ''%''
              );

        -- Result 1: Process Manager records
        SELECT * FROM #Filtered
        ORDER BY ' + @OrderBy + N'
        OFFSET (@Page - 1) * @PageSize ROWS
        FETCH NEXT @PageSize ROWS ONLY;

        -- Result 2: Total count
        SELECT COUNT(1) AS TotalCount FROM #Filtered;
    ';

    EXEC sp_executesql @SQL,
        N'@ClientId INT, @ProcessId INT, @ManagerUserId INT, @UserId INT,
          @Search NVARCHAR(200), @Page INT, @PageSize INT, @Active INT',
        @ClientId = @ClientId, @ProcessId = @ProcessId,
        @ManagerUserId = @ManagerUserId, @UserId = @UserId,
        @Search = @Search, @Page = @Page, @PageSize = @PageSize, @Active = @Active;

    -- 4. Result 3: Grid columns
    SELECT Field, Header, Type, Sortable, SortKey
    FROM (VALUES
       -- ('id',          'ID',         'number',  1, 'Id'),
        ('clientName',  'Client',     'text',    1, 'ClientName'),
        ('processName', 'Process',    'text',    1, 'ProcessName'),
        ('managerName', 'Manager',    'text',    1, 'ManagerName'),
        ('userName',    'User',       'text',    1, 'UserName'),
        ('active',      'Active',     'boolean', 1, 'Active'),
        ('createdOn',   'Created On', 'date',    1, 'CreatedOn'),
        ('modifiedOn',  'Modified On','date',    1, 'ModifiedOn')
    ) C(Field, Header, Type, Sortable, SortKey);

    -- 5. Result 4: Grid actions
    SELECT *
    FROM (VALUES
        ('actions', 'Actions',   'button', 'editProcessManager',   NULL,     'AllowedRole', '500', 'pi pi-pencil', NULL, NULL, NULL),
        ('actions', 'Delete', 'button', 'deleteProcessManager', 'danger', 'AllowedRole', '500', 'pi pi-trash',  NULL, NULL, NULL),
        ('active', 'Style', 'badge', 'active', NULL, 'active', 'false', NULL, 'background-color:#dcfce7;color:#166534;padding:4px 8px;border-radius:6px;', NULL, NULL),
        ('active', 'Style', 'badge', 'active', NULL, 'active', 'true', NULL, 'background-color:#fee2e2;color:#991b1b;padding:4px 8px;border-radius:6px;', NULL, NULL)
    ) A (FieldName, Label, Type, Method, Variant, HideWhenField, HideWhenEquals, Icon, CssClass, Width, DateFormat);

    -- 6. Result 5: Grid filters
    SELECT Field, Label, InputType, Format, DropdownFunction, IsRequired, DefaultValue
    FROM (VALUES
        ('active', 'Active Only', 'checkbox',
            CAST(NULL AS NVARCHAR(20)), CAST(NULL AS NVARCHAR(100)), 0,
           1)
    ) F(Field, Label, InputType, Format, DropdownFunction, IsRequired, DefaultValue);
END;