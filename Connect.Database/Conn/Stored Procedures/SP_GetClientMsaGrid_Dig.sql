/*
===============================================================================
Procedure Name : [Conn].[SP_GetClientMsaGrid_Dig]

Description    : Retrieves MSA (Master Service Agreement) records for a
                 specific client in the Client MSA Global Grid.

                 Supports pagination, searching, dynamic sorting, and
                 inclusion of inactive MSA records.

                 Returns the following result sets:
                 1. Paginated MSA records.
                 2. Total count of filtered MSA records.
                 3. Grid column metadata.
                 4. Grid action configuration (View, Delete).
                 5. Grid filter configuration (currently no additional filters).

Table Used     :
                 - [Conn].[TBL_MSA]

Parameters     :
                 @ClientId        - Client ID used to retrieve MSA records.
                 @Page            - Current page number (default: 1).
                 @PageSize        - Records per page (default: 10, max: 200).
                 @Search          - Search keyword for Client, MSA,
                                    Created By, and Created Date.
                 @SortBy          - Column used for sorting (default: CreatedDate).
                 @SortDirection   - Sort direction (ASC/DESC, default: DESC).
                 @IncludeInactive - Includes inactive records when set to 1
                                    (default: 0).

Validations    :
                 - Validates Client ID.
                 - Normalizes pagination parameters.
                 - Validates sorting columns and direction.
                 - Handles NULL and empty search values.

Grid Actions   :
                 - View MSA document.
                 - Delete MSA document (Admin role: 500 only).

Sample
Execution      :
                 EXEC [Conn].[SP_GetClientMsaGrid_Dig]
                     @ClientId = 1,
                     @Page = 1,
                     @PageSize = 10,
                     @Search = NULL,
                     @SortBy = 'CreatedDate',
                     @SortDirection = 'DESC',
                     @IncludeInactive = 0;

Created By     : Development Team
Created Date   : 22-Dec-2026

===============================================================================
*/
CREATE PROCEDURE [Conn].[SP_GetClientMsaGrid_Dig]
(
    @ClientId INT,
    @Page INT = 1,
    @PageSize INT = 10,
    @Search NVARCHAR(250) = NULL,
    @SortBy NVARCHAR(50) = 'CreatedDate',
    @SortDirection NVARCHAR(4) = 'DESC',
    @IncludeInactive BIT = 0
)
AS
BEGIN
    SET NOCOUNT ON;

    -- Client validation
    IF @ClientId IS NULL OR @ClientId <= 0
    BEGIN
        THROW 50001, 'Invalid Client ID.', 1;
    END;

    -- Pagination validation
    SET @Page = CASE
                    WHEN @Page IS NULL OR @Page < 1 THEN 1
                    ELSE @Page
                END;

    SET @PageSize = CASE
                        WHEN @PageSize IS NULL OR @PageSize < 1 THEN 10
                        WHEN @PageSize > 200 THEN 200
                        ELSE @PageSize
                    END;

    -- Search validation
    SET @Search = NULLIF(LTRIM(RTRIM(@Search)), N'');

    SET @IncludeInactive = ISNULL(@IncludeInactive, 0);

    -- Sorting direction validation
    SET @SortDirection = CASE
                            WHEN UPPER(@SortDirection) = 'ASC'
                                THEN 'ASC'
                            ELSE 'DESC'
                         END;

    -- Validate sorting columns
    IF @SortBy IS NULL OR @SortBy NOT IN
    (
        'MsaId',
        'ClientName',
        'MsaName',
        'CreatedByName',
        'CreatedDate'
    )
    BEGIN
        SET @SortBy = 'CreatedDate';
    END;

    -- Dynamic sorting
    DECLARE @OrderBy NVARCHAR(200) =
        QUOTENAME(@SortBy) + N' ' + @SortDirection
        + CASE
            WHEN @SortBy = 'MsaId' THEN N''
            ELSE N', MsaId DESC'
          END;

    DECLARE @SQL NVARCHAR(MAX);

    SET @SQL = N'

    -- Store filtered records once
    SELECT
        M.MSAID AS MsaId,
        M.CID AS ClientId,
        M.Client AS ClientName,
        M.MSA AS MsaName,
        M.CreatedByID AS CreatedById,
        M.CreatedByName AS CreatedByName,
        M.CreatedDate AS CreatedDate,
        M.Active AS Active

    INTO #FilteredMSA

    FROM [Conn].[TBL_MSA] M

    WHERE M.CID = @ClientId

    AND
    (
        @IncludeInactive = 1
        OR M.Active = 1
    )

    AND
    (
        @Search IS NULL
        OR M.Client LIKE N''%'' + @Search + N''%''
        OR M.MSA LIKE N''%'' + @Search + N''%''
        OR M.CreatedByName LIKE N''%'' + @Search + N''%''
        OR CONVERT(NVARCHAR(10), M.CreatedDate, 110)
            LIKE N''%'' + @Search + N''%''
        OR CONVERT(NVARCHAR(10), M.CreatedDate, 23)
            LIKE N''%'' + @Search + N''%''
    );

    -- Result Set 1: Paginated MSA records
    SELECT
        MsaId,
        ClientId,
        ClientName,
        MsaName,
        CreatedById,
        CreatedByName,
        CreatedDate,
        Active
    FROM #FilteredMSA

    ORDER BY ' + @OrderBy + N'

    OFFSET (CONVERT(BIGINT, @Page) - 1) * @PageSize ROWS
    FETCH NEXT @PageSize ROWS ONLY;

    -- Result Set 2: Total matching records
    SELECT COUNT(1) AS TotalCount
    FROM #FilteredMSA;
    ';

    -- Execute parameterized dynamic SQL
    EXEC sys.sp_executesql
        @SQL,
        N'@ClientId INT,
          @Page INT,
          @PageSize INT,
          @Search NVARCHAR(250),
          @IncludeInactive BIT',

        @ClientId = @ClientId,
        @Page = @Page,
        @PageSize = @PageSize,
        @Search = @Search,
        @IncludeInactive = @IncludeInactive;

    -- Result Set 3: Grid columns
    SELECT
        Field,
        Header,
        Type,
        Sortable,
        SortKey
    FROM
    (
        VALUES
        (1, 'clientName', 'Client', 'text', 1, 'ClientName'),
        (2, 'msaName', 'MSA', 'text', 1, 'MsaName'),
        (3, 'createdByName', 'Created By', 'text', 1, 'CreatedByName'),
        (4, 'createdDate', 'Created Date', 'date', 1, 'CreatedDate')
    ) C
    (
        DisplayOrder,
        Field,
        Header,
        Type,
        Sortable,
        SortKey
    )
    ORDER BY DisplayOrder;

      -- Grid Actions and Formatting
    SELECT *
    FROM (VALUES

        -- View MSA document
        ('actions', 'Actions', 'button', 'viewMSA',
         NULL, NULL, NULL, 'pi pi-eye',
         'text-center', '120px', NULL),

        -- Delete MSA document (Admin only)
        ('actions', 'Delete', 'button', 'deleteMSA',
         'danger', 'AllowedRole', '500', 'pi pi-trash',
         'text-center', '120px', NULL)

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

    -- Result Set 5: Grid filters
    -- Existing MSA screen has no additional filter controls.
    SELECT
        CAST(NULL AS NVARCHAR(100)) AS Field,
        CAST(NULL AS NVARCHAR(100)) AS Label,
        CAST(NULL AS NVARCHAR(50)) AS InputType,
        CAST(NULL AS NVARCHAR(20)) AS Format,
        CAST(NULL AS NVARCHAR(100)) AS DropdownFunction,
        CAST(NULL AS BIT) AS IsRequired,
        CAST(NULL AS NVARCHAR(50)) AS DefaultValue
    WHERE 1 = 0;

END;