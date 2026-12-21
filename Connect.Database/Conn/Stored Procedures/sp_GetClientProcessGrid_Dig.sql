
/*
===============================================================================
Procedure Name : [Conn].[sp_GetClientProcessGrid_Dig]

Description    : Retrieves Client Process records (top-level processes,
                 ParentID IS NULL) for the Global Grid.
                 Supports pagination, searching, and dynamic sorting.

Table Used     : [Conn].[TBL_CLIENT_COMPILED]
                 [Conn].[TBL_CLIENT_DETAILS_LIST]

Actual Columns :
                 CompiledId, ClientId, ClientName, Psid, Process, Active,
                 EffDate, Fte, ProcessCreatedBy, ProcessCreatedDate,
                 ProcessUpdatedBy, ProcessUpdatedDate

Result Sets    :
                 1. Paginated Process records.
                 2. Total record count.
                 3. Grid column configuration.
                 4. Grid action configuration.
                 5. Grid filter configuration.

-- Test execution
EXEC [Conn].[sp_GetClientProcessGrid_Dig]
    @ClientId = 75,
    @Page = 1,
    @PageSize = 10;

EXEC [Conn].[sp_GetClientProcessGrid_Dig]
    @ClientId = 75,
    @Active = 1;

Created By     : Karthikeyan
Created Date   : 2026-12-14

Modified BY    : Sathish Kumar
Modified Date  : 2026-12-17
Modified Reason: Edited Created by which was showing UserId to User Name
===============================================================================
*/

CREATE   PROCEDURE [Conn].[sp_GetClientProcessGrid_Dig]
(
    @ClientId INT,
    @Page INT = 1,
    @PageSize INT = 10,
    @Search NVARCHAR(200) = NULL,
    @SortBy NVARCHAR(50) = 'Process',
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
    IF @SortBy NOT IN ('CompiledId','ClientName','Psid','Process','Active','EffDate','Fte')
        SET @SortBy = 'Process';

    DECLARE @OrderBy NVARCHAR(200) = QUOTENAME(@SortBy) + ' ' + @SortDirection
        + CASE WHEN @SortBy = 'CompiledId' THEN '' ELSE ', [CompiledId] ASC' END;

    DECLARE @SQL NVARCHAR(MAX) = N'
        SELECT
            c.CompiledID             AS CompiledId,
            c.ClientID               AS ClientId,
            cl.ClientName            AS ClientName,
            c.PSID                   AS Psid,
            c.Process                AS Process,
            c.Active                 AS Active,
            c.Eff_Date               AS EffDate,
            c.FTE                    AS Fte,
            c.Process_Createdby      AS ProcessCreatedBy,
            COALESCE(
                NULLIF(LTRIM(RTRIM(CONCAT(
                LTRIM(RTRIM(u.First_Name)),
                '' '',
                LTRIM(RTRIM(u.Last_Name))
                ))), ''''),
                CONVERT(NVARCHAR(20), c.Process_Createdby)
                ) AS ProcessCreatedByName,
            c.Process_Createddate    AS ProcessCreatedDate,
            c.Process_Updatedby      AS ProcessUpdatedBy,
            c.Process_updateddate    AS ProcessUpdatedDate
        INTO #Filtered
        FROM [Conn].[TBL_CLIENT_COMPILED] c
        LEFT JOIN [Conn].[TBL_CLIENT_DETAILS_LIST] cl
               ON cl.ClientId = c.ClientID
        LEFT JOIN [Conn].[TBL_USERS_MASTERS] u
               ON u.User_ID = c.Process_Createdby
        WHERE c.ClientID = @ClientId
          AND c.ParentID IS NULL
          AND (@Active IS NULL OR c.Active = @Active)
          AND (@Search IS NULL OR c.Process LIKE ''%'' + @Search + ''%'');

        -- Result 1: Process records
        SELECT * FROM #Filtered
        ORDER BY ' + @OrderBy + N'
        OFFSET (@Page - 1) * @PageSize ROWS
        FETCH NEXT @PageSize ROWS ONLY;

        -- Result 2: Total count
        SELECT COUNT(1) AS TotalCount FROM #Filtered;
    ';

    EXEC sp_executesql @SQL,
        N'@ClientId INT, @Search NVARCHAR(200), @Page INT, @PageSize INT, @Active INT',
        @ClientId = @ClientId, @Search = @Search, @Page = @Page,
        @PageSize = @PageSize, @Active = @Active;

    -- 4. Result 3: Grid columns
    SELECT Field, Header, Type, Sortable, SortKey
    FROM (VALUES
       -- ('compiledId', 'ID',        'text', 1, 'CompiledId'),
       
        ('clientName', 'Client',    'text',   1, 'ClientName'),
         ('process',    'Process',   'text',   1, 'Process'),
       -- ('psid',       'PSID',      'text', 1, 'Psid'),
        ('fte',        'FTE',       'number', 1, 'Fte'),
        ('effDate',    'Eff. Date', 'date',   1, 'EffDate'),
        ('processCreatedByName', 'Created By', 'text', 0, 'ProcessCreatedByName'),          
        ('ProcessCreatedDate',    'Created Date', 'date',   1, 'ProcessCreatedDate'),
        ('active',     'Active',    'number', 1, 'Active')
    ) C(Field, Header, Type, Sortable, SortKey);

    -- 5. Result 4: Grid actions
    SELECT *
    FROM (VALUES       
         ('actions', 'Actions','button', 'viewProcess',      NULL, Null ,Null , 'pi pi-eye',  NULL, '140px', NULL),
        ('actions', 'Edit','button', 'editProcess',      NULL,     'AllowedRole', '500', 'pi pi-pencil',  NULL, '140px', NULL),
        ('actions', 'Delete','button', 'deleteProcess',    'danger', 'AllowedRole', '500', 'pi pi-trash',   NULL, '140px', NULL),
         ('actions', 'Delete','button', 'deleteProcess',    'danger', 'Active', CAST(0 AS int), 'pi pi-trash',   NULL, '140px', NULL),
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