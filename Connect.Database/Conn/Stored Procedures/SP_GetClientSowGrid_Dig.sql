
CREATE PROCEDURE [Conn].[SP_GetClientSowGrid_Dig]
(
    @ClientId INT,
    @Page INT = 1,
    @PageSize INT = 10,
    @Search NVARCHAR(200) = NULL,
    @SortBy NVARCHAR(50) = 'CreatedDate',
    @SortDirection NVARCHAR(4) = 'DESC',
    @IncludeInactive BIT = 0,
    @ProcessId INT = NULL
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
            WHEN @PageSize > 100 THEN 100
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
        'SowId',
        'ClientId',
        'ClientName',
        'ProcessId',
        'ProcessName',
        'Fte',
        'Hrly',
        'FlatFee',
        'SowName',
        'CreatedByName',
        'CreatedDate'
    )
    BEGIN
        SET @SortBy = 'CreatedDate';
    END;

    DECLARE @OrderBy NVARCHAR(300);

    SET @OrderBy =
        CASE
            WHEN @SortBy IN ('Fte', 'Hrly', 'FlatFee')
            THEN N'TRY_CONVERT(DECIMAL(18,4), '
                 + QUOTENAME(@SortBy) + N')'
            ELSE QUOTENAME(@SortBy)
        END
        + N' ' + @SortDirection
        + CASE
            WHEN @SortBy = 'SowId' THEN N''
            ELSE N', SowId DESC'
          END;

    DECLARE @SQL NVARCHAR(MAX);

    SET @SQL = N'

    -- Filter SOW documents
    SELECT
        S.SOWID AS SowId,
        S.CID AS ClientId,
        S.Client AS ClientName,
        S.PID AS ProcessId,
        S.Process AS ProcessName,
        S.FTE AS Fte,
        S.HRLY AS Hrly,
        S.FlatFee AS FlatFee,
        S.SOW AS SowName,
        S.CreatedByID AS CreatedById,
        S.CreatedByName AS CreatedByName,
        S.CreatedDate AS CreatedDate,
        S.Active AS Active

    INTO #FilteredSows

    FROM [Conn].[TBL_SOW] S

    WHERE S.CID = @ClientId

    AND
    (
        @IncludeInactive = 1
        OR S.Active = 1
    )

    AND
    (
        @ProcessId IS NULL
        OR S.PID = @ProcessId
    )

    AND
    (
        @Search IS NULL
        OR S.Client LIKE ''%'' + @Search + ''%''
        OR S.Process LIKE ''%'' + @Search + ''%''
        OR S.FTE LIKE ''%'' + @Search + ''%''
        OR S.HRLY LIKE ''%'' + @Search + ''%''
        OR S.FlatFee LIKE ''%'' + @Search + ''%''
        OR S.SOW LIKE ''%'' + @Search + ''%''
        OR S.CreatedByName LIKE ''%'' + @Search + ''%''
        OR CONVERT(NVARCHAR(19), S.CreatedDate, 120)
            LIKE ''%'' + @Search + ''%''
        OR CONVERT(NVARCHAR(10), S.CreatedDate, 110)
            LIKE ''%'' + @Search + ''%''
    );

    -- Result 1: Grid records
    SELECT *
    FROM #FilteredSows

    ORDER BY ' + @OrderBy + N'

    OFFSET
        (CAST(@Page AS BIGINT) - 1) * @PageSize ROWS

    FETCH NEXT @PageSize ROWS ONLY;

    -- Result 2: Total count
    SELECT COUNT(1) AS TotalCount
    FROM #FilteredSows;

    ';

    EXEC sys.sp_executesql
        @SQL,
        N'@ClientId INT,
          @Page INT,
          @PageSize INT,
          @Search NVARCHAR(200),
          @IncludeInactive BIT,
          @ProcessId INT',
        @ClientId = @ClientId,
        @Page = @Page,
        @PageSize = @PageSize,
        @Search = @Search,
        @IncludeInactive = @IncludeInactive,
        @ProcessId = @ProcessId;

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
        ('clientName', 'Client', 'text', 1, 'ClientName'),
        ('processName', 'Process', 'text', 1, 'ProcessName'),
        ('fte', 'FTE', 'text', 1, 'Fte'),
        ('hrly', 'Hourly Rate', 'text', 1, 'Hrly'),
        ('flatFee', 'Flat Fee', 'text', 1, 'FlatFee'),
        ('sowName', 'SOW', 'text', 1, 'SowName'),
        ('createdByName', 'Created By', 'text', 1, 'CreatedByName'),
        ('createdDate', 'Created Date', 'date', 1, 'CreatedDate')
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
            'viewSOW',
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
            'deleteSOW',
            'danger',
            'active',
            CAST(0 AS BIT),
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