/*
===============================================================================
Procedure Name : [Conn].[sp_GetClientActivityGrid_Dig]

Description    : Retrieves Client Activity records for the Global Grid.
                 Supports Process, Sub Process, Active filters,
                 pagination, searching, and dynamic sorting.

Table Used     : [Conn].[TBL_Activity_Master]
                 [Conn].[TBL_CLIENT_COMPILED]
                 [Conn].[TBL_CLIENT_DETAILS_LIST]
                 [Conn].[TBL_Client_Contact]

Actual Columns :
                 Aid, ClientId, ClientName, ProcessId, ProcessName,
                 SubProcessId, SubProcessName, ActivityId, ActivityName,
                 Active, Frequency, Description, EffDate, SlaTat,
                 SlaAccuracy, IsStdTime, StdTime, Fte, BulkTime,
                 AuditBilling, ClientSpocOne, ClientSpocTwo,
                 ClientSpocThree, ClientSpoc, ClientSpocName,
                 TermDate, AddedById, AddedDate, UpdatedById, UpdatedDate

Result Sets    :
                 1. Paginated Activity records.
                 2. Total record count.
                 3. Grid column configuration.
                 4. Grid action configuration.
                 5. Grid filter configuration.

-- Test execution
EXEC [Conn].[sp_GetClientActivityGrid_Dig]
    @ClientId = 75,
    @Page = 1,
    @PageSize = 10;

EXEC [Conn].[sp_GetClientActivityGrid_Dig]
    @ClientId = 75,
    @ProcessId = 12,
    @Active = 1;

EXEC [Conn].[sp_GetClientActivityGrid_Dig]
    @ClientId = 75,
    @SortBy = 'ClientSpocName',
    @SortDirection = 'ASC';

Created By     : Karthikeyan
Created Date   : 2026-12-14

Modified By    : Sathish Kumar
Modified Date  : 2026-12-17
Modification   : View to Actions on grid

Modified By    : Vasudevan M
Modified Date  : 2026-12-30
Modification   : Added Client SPOC ID and contact name.
                 Displays only contact name in the Global Grid.
                 Supports searching and sorting by contact name.
===============================================================================
*/

CREATE PROCEDURE [Conn].[sp_GetClientActivityGrid_Dig]
(
    @ClientId INT,
    @ProcessId INT = NULL,
    @SubProcessId INT = NULL,
    @Page INT = 1,
    @PageSize INT = 10,
    @Search NVARCHAR(200) = NULL,
    @SortBy NVARCHAR(50) = 'ActivityName',
    @SortDirection NVARCHAR(4) = 'ASC',
    @Active INT = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    -- 1. Pagination
    SET @Page = CASE WHEN ISNULL(@Page, 0) < 1 THEN 1 ELSE @Page END;
    SET @PageSize = CASE WHEN ISNULL(@PageSize, 0) < 1 THEN 10
                         WHEN @PageSize > 200 THEN 200
                         ELSE @PageSize END;

    -- 2. Normalize parameters
    SET @Search = NULLIF(LTRIM(RTRIM(@Search)), '');
    SET @SortDirection = CASE WHEN UPPER(@SortDirection) = 'DESC'
                              THEN 'DESC' ELSE 'ASC' END;

    -- 3. Validate sorting columns
    IF @SortBy IS NULL OR @SortBy NOT IN
    (
        'Aid', 'ClientName', 'ProcessName', 'SubProcessName',
        'ActivityId', 'ActivityName', 'Active', 'Frequency',
        'EffDate', 'SlaTat', 'SlaAccuracy', 'TermDate',
        'ClientSpocName'
    )
        SET @SortBy = 'ActivityName';

    DECLARE @OrderBy NVARCHAR(200) = QUOTENAME(@SortBy) + ' ' + @SortDirection
        + CASE WHEN @SortBy = 'Aid' THEN '' ELSE ', [Aid] ASC' END;

    DECLARE @SQL NVARCHAR(MAX) = N'
        SELECT
            a.AId                 AS Aid,
            a.CID                 AS ClientId,
            cl.ClientName         AS ClientName,
            a.PID                 AS ProcessId,
            p.Process             AS ProcessName,
            a.SPID                AS SubProcessId,
            sp.Sub_Process        AS SubProcessName,
            a.ActivityId          AS ActivityId,
            a.ActivityName        AS ActivityName,
            a.Active              AS Active,
            a.Frequency           AS Frequency,
            a.Description         AS Description,
            a.Eff_Date            AS EffDate,
            a.SLA_TAT             AS SlaTat,
            a.SLA_Accuracy        AS SlaAccuracy,
            a.IsStdTime           AS IsStdTime,
            a.Std_Time            AS StdTime,
            a.FTE                 AS Fte,
            a.BulkTime            AS BulkTime,
            a.Audit_Billing       AS AuditBilling,
            a.ClientSPOC_One      AS ClientSpocOne,
            a.ClientSPOC_Two      AS ClientSpocTwo,
            a.ClientSPOC_Three    AS ClientSpocThree,
            a.ClientSPOC          AS ClientSpoc,
            cc.ContactName        AS ClientSpocName,
            a.TermDate            AS TermDate,
            a.AddedById           AS AddedById,
            a.AddedDate           AS AddedDate,
            a.UpdatedById         AS UpdatedById,
            a.UpdatedDate         AS UpdatedDate
        INTO #Filtered
        FROM [Conn].[TBL_Activity_Master] a
        LEFT JOIN [Conn].[TBL_CLIENT_DETAILS_LIST] cl
               ON cl.ClientId = a.CID
        LEFT JOIN [Conn].[TBL_CLIENT_COMPILED] p
               ON p.CompiledID = a.PID
        LEFT JOIN [Conn].[TBL_CLIENT_COMPILED] sp
               ON sp.CompiledID = a.SPID
        LEFT JOIN [Conn].[TBL_Client_Contact] cc
               ON cc.CCID = a.ClientSPOC
              AND cc.ClientID = a.CID
        WHERE a.CID = @ClientId
          AND (@ProcessId IS NULL OR a.PID = @ProcessId)
          AND (@SubProcessId IS NULL OR a.SPID = @SubProcessId)
          AND (@Active IS NULL OR a.Active = @Active)
          AND (
                @Search IS NULL
                OR a.ActivityName LIKE ''%'' + @Search + ''%''
                OR a.Description  LIKE ''%'' + @Search + ''%''
                OR a.Frequency    LIKE ''%'' + @Search + ''%''
                OR p.Process      LIKE ''%'' + @Search + ''%''
                OR sp.Sub_Process LIKE ''%'' + @Search + ''%''
                OR cc.ContactName LIKE ''%'' + @Search + ''%''
              );

        -- Result 1: Activity records
        SELECT * FROM #Filtered
        ORDER BY ' + @OrderBy + N'
        OFFSET (@Page - 1) * @PageSize ROWS
        FETCH NEXT @PageSize ROWS ONLY;

        -- Result 2: Total count
        SELECT COUNT(1) AS TotalCount FROM #Filtered;
    ';

    EXEC sp_executesql @SQL,
        N'@ClientId INT, @ProcessId INT, @SubProcessId INT, @Search NVARCHAR(200),
          @Page INT, @PageSize INT, @Active INT',
        @ClientId = @ClientId,
        @ProcessId = @ProcessId,
        @SubProcessId = @SubProcessId,
        @Search = @Search,
        @Page = @Page,
        @PageSize = @PageSize,
        @Active = @Active;

    -- 4. Result 3: Grid columns
    SELECT Field, Header, Type, Sortable, SortKey
    FROM (VALUES
        ('processName',    'Process',      'text',   1, 'ProcessName'),
        ('subProcessName', 'Sub Process',  'text',   1, 'SubProcessName'),
        ('activityName',   'Activity',     'text',   1, 'ActivityName'),
        ('effDate',        'Eff. Date',    'date',   1, 'EffDate'),
        ('frequency',      'Frequency',    'text',   1, 'Frequency'),
        ('slaTat',         'SLA TAT',      'text',   1, 'SlaTat'),
        ('slaAccuracy',    'SLA Accuracy', 'number', 1, 'SlaAccuracy'),
        ('clientSpocName', 'Client SPOC',  'text',   1, 'ClientSpocName'),
        ('termDate',       'Term Date',    'date',   1, 'TermDate'),
        ('active',         'Active',       'number', 1, 'Active')
    ) C(Field, Header, Type, Sortable, SortKey);

    -- 5. Result 4: Grid actions
    SELECT *
    FROM (VALUES
        ('actions', 'Actions', 'button', 'viewActivity', NULL, NULL, NULL, 'pi pi-eye', NULL, NULL, NULL),
        ('actions', 'Edit', 'button', 'editActivity', NULL, 'AllowedRole', '500', 'pi pi-pencil', NULL, NULL, NULL),
        ('actions', 'Delete', 'button', 'deleteActivity', 'danger', 'AllowedRole', '500', 'pi pi-trash', NULL, NULL, NULL),
        ('actions', 'Delete', 'button', 'deleteActivity', 'danger', 'active', CAST(0 AS INT), 'pi pi-trash', NULL, NULL, NULL),
        ('active', 'Style', 'badge', 'active', NULL, NULL, NULL, NULL, 'value == 1 ? "background-color:#dcfce7;color:#166534;padding:4px 8px;border-radius:6px;" : "background-color:#fee2e2;color:#991b1b;padding:4px 8px;border-radius:6px;"', NULL, NULL)
    ) A(FieldName, Label, Type, Method, Variant, HideWhenField, HideWhenEquals, Icon, CssClass, Width, DateFormat);

    -- 6. Result 5: Grid filters
    SELECT Field, Label, InputType, Format, DropdownFunction, IsRequired, DefaultValue
    FROM (VALUES
        ('active', 'Active Only', 'checkbox',
            CAST(NULL AS NVARCHAR(20)), CAST(NULL AS NVARCHAR(100)), 0, 1)
    ) F(Field, Label, InputType, Format, DropdownFunction, IsRequired, DefaultValue);
END;