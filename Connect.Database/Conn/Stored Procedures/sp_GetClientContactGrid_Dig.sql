/*
===============================================================================
Procedure Name : [Conn].[sp_GetClientContactGrid_Dig]

Description    : Retrieves Client Contact records for the Global Grid.
                 Supports pagination, searching, and dynamic sorting.

Table Used     : [Conn].[TBL_Client_Contact]

Actual Columns :
                 CCID, ClientID, ContactName, Designation,
                 ContactNumber, EmailID, Description,
                 CreatedDate, CreatedByID, CreatedByName,
                 UpdatedDate, UpdatedByID, UpdatedByName,
                 Active, Code, Extension

Result Sets    :
                 1. Paginated Contact records.
                 2. Total record count.
                 3. Grid column configuration.
                 4. Grid action configuration.
                 5. Grid filter configuration.

Test Execution :

EXEC [Conn].[sp_GetClientContactGrid_Dig]
    @ClientId = 75,
    @Page = 1,
    @PageSize = 10;

EXEC [Conn].[sp_GetClientContactGrid_Dig]
    @ClientId = 75,
    @Active = 1;

Created By     : Karthikeyan
Created Date   : 2026-12-14

Modified By    : Vasudevan M
Modified Date  : 2026-12-18
Modification   : Added Description field to contact records,
                 searching, sorting and grid column configuration.

Modified By    : Vasudevan M
Modified Date  : 2026-12-31
Modification   : Improved sorting validation, pagination and
                 grid metadata datatype consistency.
                 Retained BIT datatype for Active parameter.
===============================================================================
*/

CREATE PROCEDURE [Conn].[sp_GetClientContactGrid_Dig]
(
    @ClientId INT,
    @Page INT = 1,
    @PageSize INT = 10,
    @Search NVARCHAR(200) = NULL,
    @SortBy NVARCHAR(50) = 'ContactName',
    @SortDirection NVARCHAR(4) = 'ASC',
    @Active BIT = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    -- 1. Pagination
    SET @Page = CASE
                    WHEN @Page IS NULL OR @Page < 1 THEN 1
                    ELSE @Page
                END;

    SET @PageSize = CASE
                        WHEN @PageSize IS NULL OR @PageSize < 1 THEN 10
                        WHEN @PageSize > 200 THEN 200
                        ELSE @PageSize
                    END;

    -- 2. Normalize parameters
    SET @Search = NULLIF(LTRIM(RTRIM(@Search)), '');
    SET @SortBy = NULLIF(LTRIM(RTRIM(@SortBy)), '');

    SET @SortDirection =
        CASE
            WHEN UPPER(LTRIM(RTRIM(@SortDirection))) = 'DESC' THEN 'DESC'
            ELSE 'ASC'
        END;

    -- 3. Validate sorting columns (whitelist)
    IF @SortBy IS NULL OR @SortBy NOT IN
    (
        'CCID',
        'ContactName',
        'Designation',
        'ContactNumber',
        'EmailID',
        'Description',
        'CreatedDate',
        'CreatedByName',
        'UpdatedDate'
    )
        SET @SortBy = 'ContactName';

    DECLARE @OrderBy NVARCHAR(200) =
        QUOTENAME(@SortBy) + ' ' + @SortDirection
        + CASE
            WHEN @SortBy = 'CCID' THEN ''
            ELSE ', CCID ASC'
          END;

    DECLARE @SQL NVARCHAR(MAX);

    -- 4. Result 1 and Result 2: Contact records + total count
    SET @SQL = N'
        -- Result 1: Contact records
        SELECT
            CCID,
            ClientID AS ClientId,
            ContactName,
            Designation,
            ContactNumber,
            EmailID,
            Description,
            CreatedDate,
            CreatedByID,
            CreatedByName,
            UpdatedDate,
            UpdatedByID,
            UpdatedByName,
            Active,
            Code,
            Extension
        FROM [Conn].[TBL_Client_Contact]
        WHERE ClientID = @ClientId
          AND (@Active IS NULL OR Active = @Active)
          AND (
                @Search IS NULL
                OR ContactName   LIKE ''%'' + @Search + ''%''
                OR Designation   LIKE ''%'' + @Search + ''%''
                OR ContactNumber LIKE ''%'' + @Search + ''%''
                OR EmailID       LIKE ''%'' + @Search + ''%''
                OR Description   LIKE ''%'' + @Search + ''%''
              )
        ORDER BY ' + @OrderBy + N'
        OFFSET (CAST(@Page AS BIGINT) - 1) * @PageSize ROWS
        FETCH NEXT @PageSize ROWS ONLY;

        -- Result 2: Total count
        SELECT COUNT(1) AS TotalCount
        FROM [Conn].[TBL_Client_Contact]
        WHERE ClientID = @ClientId
          AND (@Active IS NULL OR Active = @Active)
          AND (
                @Search IS NULL
                OR ContactName   LIKE ''%'' + @Search + ''%''
                OR Designation   LIKE ''%'' + @Search + ''%''
                OR ContactNumber LIKE ''%'' + @Search + ''%''
                OR EmailID       LIKE ''%'' + @Search + ''%''
                OR Description   LIKE ''%'' + @Search + ''%''
              );
    ';

    EXEC sp_executesql
        @SQL,
        N'@ClientId INT,
          @Search NVARCHAR(200),
          @Page INT,
          @PageSize INT,
          @Active BIT',
        @ClientId = @ClientId,
        @Search = @Search,
        @Page = @Page,
        @PageSize = @PageSize,
        @Active = @Active;

    -- 5. Result 3: Grid columns
    SELECT Field, Header, Type, Sortable, SortKey
    FROM (VALUES
        ('contactName',   'Contact Name', 'text', 1, 'ContactName'),
        ('designation',   'Designation',  'text', 1, 'Designation'),
        ('contactNumber', 'Phone',        'text', 1, 'ContactNumber'),
        ('emailID',       'Email',        'text', 1, 'EmailID'),
        ('description',   'Description',  'text', 1, 'Description'),
        ('createdDate',   'Created Date', 'date', 1, 'CreatedDate'),
        ('createdByName', 'Created By',   'text', 1, 'CreatedByName')
    ) C(Field, Header, Type, Sortable, SortKey);

    -- 6. Result 4: Grid actions
    SELECT *
    FROM (VALUES

        -- View: All roles
        ('actions', 'Actions', 'button', 'viewContact',
            NULL, NULL, NULL, 'pi pi-eye', NULL, NULL, NULL),

        -- Edit: Admin only
        ('actions', 'Edit', 'button', 'editContact',
            NULL, 'AllowedRole', '500', 'pi pi-pencil', NULL, NULL, NULL),

        -- Delete: Admin only
        ('actions', 'Delete', 'button', 'deleteContact',
            'danger', 'AllowedRole', '500', 'pi pi-trash', NULL, NULL, NULL),

        -- Deactivate: Based on Active status
        ('actions', 'Delete', 'button', 'deleteContact',
            'danger', 'active', '0', 'pi pi-trash', NULL, NULL, NULL)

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

    -- 7. Result 5: Grid filters
    SELECT Field, Label, InputType, Format,
           DropdownFunction, IsRequired, DefaultValue
    FROM (VALUES
        ('active', 'Active Only', 'checkbox',
            CAST(NULL AS NVARCHAR(20)),
            CAST(NULL AS NVARCHAR(100)),
            0,
            1)
    ) F(Field, Label, InputType, Format,
        DropdownFunction, IsRequired, DefaultValue);

END;