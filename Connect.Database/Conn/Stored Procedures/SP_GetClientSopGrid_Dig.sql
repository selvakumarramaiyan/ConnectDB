CREATE PROCEDURE [Conn].[SP_GetClientSopGrid_Dig]
(
    @ClientId INT,
    @Page INT = 1,
    @PageSize INT = 10,
    @Search NVARCHAR(200) = NULL,
    @SortBy NVARCHAR(50) = 'CreatedDate',
    @SortDirection NVARCHAR(4) = 'DESC',
    @IncludeInactive BIT = 0
)
AS
BEGIN
    SET NOCOUNT ON;

    -- Input validation
    IF @ClientId IS NULL OR @ClientId <= 0
        THROW 50001, 'Invalid Client ID.', 1;

    SET @Page =
        CASE
            WHEN @Page IS NULL OR @Page < 1 THEN 1
            ELSE @Page
        END;

    SET @PageSize =
        CASE
            WHEN @PageSize IS NULL OR @PageSize < 1 THEN 10
            WHEN @PageSize > 200 THEN 200
            ELSE @PageSize
        END;

    SET @Search = NULLIF(LTRIM(RTRIM(@Search)), '');

    SET @SortDirection =
        CASE
            WHEN UPPER(@SortDirection) = 'ASC' THEN 'ASC'
            ELSE 'DESC'
        END;

    -- Allowed sorting columns
    IF @SortBy IS NULL OR @SortBy NOT IN
    (
        'SopId',
        'ClientId',
        'ClientName',
        'ProcessId',
        'ProcessName',
        'SubProcessId',
        'SubProcessName',
        'ActivityId',
        'ActivityName',
        'SopName',
        'Description',
        'CreatedByName',
        'CreatedDate'
    )
    BEGIN
        SET @SortBy = 'CreatedDate';
    END;

    DECLARE @OrderBy NVARCHAR(300);

    SET @OrderBy =
        QUOTENAME(@SortBy)
        + N' ' + @SortDirection
        + CASE
            WHEN @SortBy = 'SopId' THEN N''
            ELSE N', SopId DESC'
          END;

    DECLARE @SQL NVARCHAR(MAX);

    SET @SQL = N'

    -- Filter SOP documents
    SELECT
        S.SOPID AS SopId,
        S.CID AS ClientId,
        S.Client AS ClientName,
        S.PSID AS ProcessId,
        S.Process AS ProcessName,
        S.SPID AS SubProcessId,
        S.SubProcess AS SubProcessName,
        S.ActivityId AS ActivityId,
        S.ActivityName AS ActivityName,
        S.SOPName AS SopName,
        S.Description AS Description,
        S.CreatedByID AS CreatedById,
        S.CreatedByName AS CreatedByName,
        S.CreatedDate AS CreatedDate,
        ISNULL(S.Active, 0) AS Active

    INTO #FilteredSops

    FROM [Conn].[TBL_SOP] S

    WHERE S.CID = @ClientId

    AND
    (
        @IncludeInactive = 1
        OR S.Active = 1
    )

    AND
    (
        @Search IS NULL
        OR S.Client LIKE ''%'' + @Search + ''%''
        OR S.Process LIKE ''%'' + @Search + ''%''
        OR S.SubProcess LIKE ''%'' + @Search + ''%''
        OR S.ActivityName LIKE ''%'' + @Search + ''%''
        OR S.SOPName LIKE ''%'' + @Search + ''%''
        OR S.Description LIKE ''%'' + @Search + ''%''
        OR S.CreatedByName LIKE ''%'' + @Search + ''%''
        OR CONVERT(NVARCHAR(19), S.CreatedDate, 120)
            LIKE ''%'' + @Search + ''%''
        OR CONVERT(NVARCHAR(10), S.CreatedDate, 110)
            LIKE ''%'' + @Search + ''%''
    );

    -- Result 1: Grid records
    SELECT *
    FROM #FilteredSops

    ORDER BY ' + @OrderBy + N'

    OFFSET
        (CAST(@Page AS BIGINT) - 1) * @PageSize ROWS

    FETCH NEXT @PageSize ROWS ONLY;

    -- Result 2: Total count
    SELECT COUNT(1) AS TotalCount
    FROM #FilteredSops;
    ';

    EXEC sys.sp_executesql
        @SQL,
        N'@ClientId INT,
          @Page INT,
          @PageSize INT,
          @Search NVARCHAR(200),
          @IncludeInactive BIT',
        @ClientId = @ClientId,
        @Page = @Page,
        @PageSize = @PageSize,
        @Search = @Search,
        @IncludeInactive = @IncludeInactive;

    -- Result 3: Grid columns
    SELECT
        Field,
        Header,
        Type,
        Sortable,
        SortKey
    FROM
    (
        VALUES
        ('clientName',      'Client',        'text', 1, 'ClientName'),
        ('processName',     'Process',       'text', 1, 'ProcessName'),
        ('subProcessName',  'Subprocess',    'text', 1, 'SubProcessName'),
        ('activityName',    'Activity',      'text', 1, 'ActivityName'),
        ('sopName',         'SOP Name',      'text', 1, 'SopName'),
        ('description',     'Description',   'text', 1, 'Description'),
        ('createdByName',   'Uploaded By',   'text', 1, 'CreatedByName'),
        ('createdDate',     'Uploaded Date', 'date', 1, 'CreatedDate')
    )
    C(Field, Header, Type, Sortable, SortKey);

    -- Result 4: Grid actions
    SELECT *
    FROM
    (
        VALUES
        (
            'actions',
            'View',
            'button',
            'viewSOP',
            'default',
            CAST(NULL AS NVARCHAR(50)),
            CAST(NULL AS BIT),
            'pi pi-eye',
            'text-center',
            '120px',
            CAST(NULL AS NVARCHAR(50))
        ),
        (
            'actions',
            'Delete',
            'button',
            'deleteSOP',
            'danger',
            NULL,
            NULL,
            'pi pi-trash',
            'text-center',
            '120px',
            CAST(NULL AS NVARCHAR(50))
        )
    )
    A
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

    -- Result 5: Grid filters
    SELECT
        CAST(NULL AS NVARCHAR(50)) AS Field,
        CAST(NULL AS NVARCHAR(100)) AS Label,
        CAST(NULL AS NVARCHAR(50)) AS InputType,
        CAST(NULL AS NVARCHAR(50)) AS Format,
        CAST(NULL AS NVARCHAR(100)) AS DropdownFunction,
        CAST(NULL AS BIT) AS IsRequired,
        CAST(NULL AS NVARCHAR(100)) AS DefaultValue
    WHERE 1 = 0;

END;