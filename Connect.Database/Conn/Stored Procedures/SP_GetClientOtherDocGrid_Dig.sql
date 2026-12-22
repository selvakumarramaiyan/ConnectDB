/*
===============================================================================
Procedure Name : [Conn].[SP_GetClientOtherDocGrid_Dig]

Description    : Retrieves Other Documents records for a specific client
                 in the Client Other Documents Global Grid.

                 Supports pagination, searching, dynamic sorting, and
                 inclusion of inactive document records.

                 Returns the following result sets:
                 1. Paginated Other Documents records.
                 2. Total count of filtered records.
                 3. Grid column metadata.
                 4. Grid action configuration (View, Delete).
                 5. Grid filter configuration (currently no additional filters).

Table Used     :
                 - [Conn].[TBL_Connect_OtherDocs]

Parameters     :
                 @ClientId        - Client ID used to retrieve documents.
                 @Page            - Current page number (default: 1).
                 @PageSize        - Records per page (default: 10, max: 200).
                 @Search          - Search keyword across Client, Other Docs,
                                    Created By, and Created Date.
                 @SortBy          - Column used for sorting (default: CreatedDate).
                 @SortDirection   - Sort direction (ASC/DESC, default: DESC).
                 @IncludeInactive - Includes inactive records when set to 1
                                    (default: 0).

Validations    :
                 - Validates Client ID.
                 - Ensures Page is at least 1.
                 - Restricts PageSize between 1 and 200.
                 - Validates sorting columns and direction.
                 - Handles NULL and empty search values.

Grid Actions   :
                 - View Other Document.
                 - Delete Other Document (Admin role: 500 only).

Sample
Execution      :
                 EXEC [Conn].[SP_GetClientOtherDocGrid_Dig]
                     @ClientId = 1,
                     @Page = 1,
                     @PageSize = 10,
                     @Search = NULL,
                     @SortBy = 'CreatedDate',
                     @SortDirection = 'DESC',
                     @IncludeInactive = 0;

Modified By    : Sathish Kumar
Modified Date  : 2026-12-16

Modification   : Modified page validation logic to ensure @Page is at
                 least 1 and @PageSize is between 1 and 200.

===============================================================================
*/
CREATE   PROCEDURE [Conn].[SP_GetClientOtherDocGrid_Dig]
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
        'OdsId',
        'ClientId',
        'ClientName',
        'OtherDocsName',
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
            WHEN @SortBy = 'OdsId' THEN N''
            ELSE N', OdsId DESC'
          END;

    DECLARE @SQL NVARCHAR(MAX);

    SET @SQL = N'

    -- Filter Other Documents
    SELECT
        D.ODSID AS OdsId,
        D.CID AS ClientId,
        D.Client AS ClientName,
        D.OtherDocs AS OtherDocsName,
        D.CreatedByID AS CreatedById,
        D.CreatedByName AS CreatedByName,
        D.CreatedDate AS CreatedDate,
        D.Active AS Active

    INTO #FilteredOtherDocs

    FROM [Conn].[TBL_Connect_OtherDocs] D

    WHERE D.CID = @ClientId

    AND
    (
        @IncludeInactive = 1
        OR D.Active = 1
    )

    AND
    (
        @Search IS NULL
        OR D.Client LIKE ''%'' + @Search + ''%''
        OR D.OtherDocs LIKE ''%'' + @Search + ''%''
        OR D.CreatedByName LIKE ''%'' + @Search + ''%''
        OR CONVERT(NVARCHAR(19), D.CreatedDate, 120)
            LIKE ''%'' + @Search + ''%''
        OR CONVERT(NVARCHAR(10), D.CreatedDate, 110)
            LIKE ''%'' + @Search + ''%''
    );

    -- Result 1: Grid records
    SELECT *
    FROM #FilteredOtherDocs

    ORDER BY ' + @OrderBy + N'

    OFFSET
        (CAST(@Page AS BIGINT) - 1) * @PageSize ROWS

    FETCH NEXT @PageSize ROWS ONLY;

    -- Result 2: Total count
    SELECT COUNT(1) AS TotalCount
    FROM #FilteredOtherDocs;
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
        ('clientName', 'Client', 'text', 1, 'ClientName'),
        ('otherDocsName', 'Other Docs', 'text', 1, 'OtherDocsName'),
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
            'viewOtherDocument',
            Null,
            Null,
            Null,
            'pi pi-eye',
            'text-center',
            '120px',
            CAST(NULL AS NVARCHAR(50))
        ),
        (
            'actions',
            'Delete',
            'button',
            'deleteOtherDocument',
            'danger',
            'AllowedRole', '500',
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