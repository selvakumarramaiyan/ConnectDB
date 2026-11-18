CREATE   PROCEDURE [Conn].[SP_GetClientGrid_Dig]
(
    @Page INT = 1,
    @PageSize INT = 10,
    @Search NVARCHAR(200) = NULL,
    @SortBy NVARCHAR(50) = 'ClientName',
    @SortDirection NVARCHAR(4) = 'ASC'
)
AS
BEGIN
    SET NOCOUNT ON;

    SET @Page = CASE WHEN @Page < 1 THEN 1 ELSE @Page END;
    SET @PageSize = CASE WHEN @PageSize < 1 THEN 10
                         WHEN @PageSize > 100 THEN 100
                         ELSE @PageSize END;

    SET @Search = NULLIF(LTRIM(RTRIM(@Search)), '');
    SET @SortDirection = CASE WHEN UPPER(@SortDirection) = 'DESC'
                              THEN 'DESC' ELSE 'ASC' END;

    IF @SortBy NOT IN
    (
        'ClientId', 'ClientName', 'Industry', 'Address', 'City',
        'State', 'Zip', 'PhoneNo', 'Logos', 'Status', 'StartDate',
        'EndDate', 'Active', 'Createdby', 'Createddate',
        'Updatedby', 'Updateddate', 'Contact_First_Name',
        'Contact_Last_Name', 'Contact_Email', 'Contact_Phone',
        'TypeOfClient', 'Contact_Updatedby', 'Contact_Updateddate'
    )
        SET @SortBy = 'ClientName';

    DECLARE @SQL NVARCHAR(MAX);

    SET @SQL = N'
    ;WITH FilteredClients AS
    (
        SELECT *
        FROM [Conn].[TBL_CLIENT_DETAILS_LIST]
        WHERE @Search IS NULL
           OR ClientName LIKE ''%'' + @Search + ''%''
           OR Industry LIKE ''%'' + @Search + ''%''
           OR Address LIKE ''%'' + @Search + ''%''
           OR City LIKE ''%'' + @Search + ''%''
           OR State LIKE ''%'' + @Search + ''%''
           OR Zip LIKE ''%'' + @Search + ''%''
           OR PhoneNo LIKE ''%'' + @Search + ''%''
           OR Status LIKE ''%'' + @Search + ''%''
           OR Contact_First_Name LIKE ''%'' + @Search + ''%''
           OR Contact_Last_Name LIKE ''%'' + @Search + ''%''
           OR Contact_Email LIKE ''%'' + @Search + ''%''
           OR Contact_Phone LIKE ''%'' + @Search + ''%''
           OR TypeOfClient LIKE ''%'' + @Search + ''%''
    )
    SELECT *
    FROM FilteredClients
    ORDER BY ' + QUOTENAME(@SortBy) + N' ' + @SortDirection + N',
             ClientId ASC
    OFFSET (@Page - 1) * @PageSize ROWS
    FETCH NEXT @PageSize ROWS ONLY;

    SELECT COUNT(1) AS TotalCount
    FROM [Conn].[TBL_CLIENT_DETAILS_LIST]
    WHERE @Search IS NULL
       OR ClientName LIKE ''%'' + @Search + ''%''
       OR Industry LIKE ''%'' + @Search + ''%''
       OR Address LIKE ''%'' + @Search + ''%''
       OR City LIKE ''%'' + @Search + ''%''
       OR State LIKE ''%'' + @Search + ''%''
       OR Zip LIKE ''%'' + @Search + ''%''
       OR PhoneNo LIKE ''%'' + @Search + ''%''
       OR Status LIKE ''%'' + @Search + ''%''
       OR Contact_First_Name LIKE ''%'' + @Search + ''%''
       OR Contact_Last_Name LIKE ''%'' + @Search + ''%''
       OR Contact_Email LIKE ''%'' + @Search + ''%''
       OR Contact_Phone LIKE ''%'' + @Search + ''%''
       OR TypeOfClient LIKE ''%'' + @Search + ''%'';
    ';

    EXEC sp_executesql
        @SQL,
        N'@Search NVARCHAR(200), @Page INT, @PageSize INT',
        @Search, @Page, @PageSize;

    -- Grid columns
    SELECT Field, Header, Type, Sortable, SortKey
    FROM (VALUES
        ('clientId', 'Client ID', 'number', 1, 'ClientId'),
        ('clientName', 'Client Name', 'text', 1, 'ClientName'),
        ('industry', 'Industry', 'text', 1, 'Industry'),
        ('address', 'Address', 'text', 0, 'Address'),
        ('city', 'City', 'text', 1, 'City'),
        ('state', 'State', 'text', 1, 'State'),
        ('zip', 'Zip', 'text', 1, 'Zip'),
        ('phoneNo', 'Phone', 'text', 1, 'PhoneNo'),
        ('logos', 'Logo', 'text', 0, 'Logos'),
        ('status', 'Status', 'text', 1, 'Status'),
        ('startDate', 'Start Date', 'date', 1, 'StartDate'),
        ('endDate', 'End Date', 'date', 1, 'EndDate'),
        ('active', 'Active', 'boolean', 1, 'Active'),
        --('createdby', 'Created By', 'text', 1, 'Createdby'),
        --('createddate', 'Created Date', 'date', 1, 'Createddate'),
        --('updatedby', 'Updated By', 'text', 1, 'Updatedby'),
        --('updateddate', 'Updated Date', 'date', 1, 'Updateddate'),
        --('contact_First_Name', 'Contact First Name', 'text', 1, 'Contact_First_Name'),
        --('contact_Last_Name', 'Contact Last Name', 'text', 1, 'Contact_Last_Name'),
        ('contact_Email', 'Contact Email', 'text', 1, 'Contact_Email'),
        ('contact_Phone', 'Contact Phone', 'text', 1, 'Contact_Phone'),
        ('typeOfClient', 'Client Type', 'text', 1, 'TypeOfClient'),
        ('contact_Updatedby', 'Contact Updated By', 'text', 1, 'Contact_Updatedby'),
        ('contact_Updateddate', 'Contact Updated Date', 'date', 1, 'Contact_Updateddate')
    ) C(Field, Header, Type, Sortable, SortKey);

    -- Grid actions
    SELECT *
    FROM (VALUES
        ('View', 'link', 'viewClient', NULL, NULL, NULL),
        ('Edit', 'button', 'editClient', NULL, NULL, NULL),
        ('Deactivate', 'button', 'deactivateClient', 'danger', 'active', CAST(0 AS BIT))
    ) A(Label, Type, Method, Variant, HideWhenField, HideWhenEquals);

END;