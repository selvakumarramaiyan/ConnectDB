/*
===============================================================================
Procedure Name : [Conn].[SP_GetClientGrid_Dig]

Description    : Retrieves client records for the Client Global Grid.
                 Supports pagination, searching, dynamic sorting, and
                 active status filtering.

                 Returns the following result sets:
                 1. Client grid data with Created By (FullName).
                 2. Total filtered client count.
                 3. Grid column metadata.
                 4. Grid action configuration (View, Edit, Deactivate).
                 5. Grid filter configuration (Active Only).

Table Used     :
                 - [Conn].[TBL_CLIENT_DETAILS_LIST]
                 - [Conn].[TBL_USERS_MASTERS]

Parameters     :
                 @Page           - Current page number (default: 1).
                 @PageSize       - Records per page (default: 10, max: 100).
                 @Search         - Search keyword across client fields.
                 @SortBy         - Column used for sorting (default: ClientName).
                 @SortDirection  - Sort direction (ASC/DESC).
                 @Active         - Active status filter (default: 1).

Sample
Execution     :
                 EXEC [Conn].[SP_GetClientGrid_Dig]
                     @Page = 1,
                     @PageSize = 10,
                     @Search = NULL,
                     @SortBy = 'ClientName',
                     @SortDirection = 'ASC',
                     @Active = 1;

Created By     :Karthikeyan
Created Date   : 22-Dec-2026

===============================================================================
*/

CREATE PROCEDURE [Conn].[SP_GetClientGrid_Dig]
(
    @Page INT = 1,
    @PageSize INT = 10,
    @Search NVARCHAR(200) = NULL,
    @SortBy NVARCHAR(50) = 'ClientName',
    @SortDirection NVARCHAR(4) = 'ASC',
    @Active BIT = 1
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

    DECLARE @OrderBy NVARCHAR(200) = QUOTENAME(@SortBy) + N' ' + @SortDirection + CASE WHEN @SortBy = 'ClientId'
        THEN N''
        ELSE N', ClientId ASC'
    END;

    DECLARE @SQL NVARCHAR(MAX);

    SET @SQL = N'
    -- Filter clients once
    SELECT C.*, LTRIM(RTRIM(
            ISNULL(U.First_Name, '''') + '' '' + ISNULL(U.Last_Name, '''')
        )) AS FullName
    INTO #FilteredClients
    FROM [Conn].[TBL_CLIENT_DETAILS_LIST] C 
    left Join [Conn].[TBL_USERS_MASTERS] U on C.Createdby=U.User_ID and U.Active=1
    WHERE (@Active IS NULL OR C.Active = @Active)
      AND (@Search IS NULL
       OR C.ClientName LIKE ''%'' + @Search + ''%''
       OR C.Industry LIKE ''%'' + @Search + ''%''
       OR C.Address LIKE ''%'' + @Search + ''%''
       OR C.City LIKE ''%'' + @Search + ''%''
       OR C.State LIKE ''%'' + @Search + ''%''
       OR C.Zip LIKE ''%'' + @Search + ''%''
       OR C.PhoneNo LIKE ''%'' + @Search + ''%''
       OR C.Status LIKE ''%'' + @Search + ''%''
       OR C.Contact_First_Name LIKE ''%'' + @Search + ''%''
       OR C.Contact_Last_Name LIKE ''%'' + @Search + ''%''
       OR C.Contact_Email LIKE ''%'' + @Search + ''%''
       OR C.Contact_Phone LIKE ''%'' + @Search + ''%''
       OR C.TypeOfClient LIKE ''%'' + @Search + ''%'');

    -- Client Grid Data
    SELECT *
    FROM #FilteredClients
    ORDER BY ' + @OrderBy + N'
    OFFSET (@Page - 1) * @PageSize ROWS
    FETCH NEXT @PageSize ROWS ONLY;

    -- Total Count
    SELECT COUNT(1) AS TotalCount
    FROM #FilteredClients;
    ';

    EXEC sp_executesql
        @SQL,
        N'@Search NVARCHAR(200), @Page INT, @PageSize INT, @Active BIT',
        @Search, @Page, @PageSize, @Active;

    -- Grid columns
    SELECT Field, Header, Type, Sortable, SortKey
    FROM (VALUES
        ('clientId', 'Client ID', 'number', 1, 'ClientId'),
        ('clientName', 'Client Name', 'text', 1, 'ClientName'),
        ('typeOfClient', 'Client Type', 'text', 1, 'TypeOfClient'),
        --('industry', 'Industry', 'text', 1, 'Industry'),
        --('address', 'Address', 'text', 0, 'Address'),
        --('city', 'City', 'text', 1, 'City'),
        --('state', 'State', 'text', 1, 'State'),
        --('zip', 'Zip', 'text', 1, 'Zip'),
        --('phoneNo', 'Phone', 'text', 1, 'PhoneNo'),
        --('logos', 'Logo', 'text', 0, 'Logos'),
        --('status', 'Status', 'text', 1, 'Status'),
        ('startDate', 'Effective Date', 'date', 1, 'StartDate'),
        --('endDate', 'End Date', 'date', 1, 'EndDate'),
        --('active', 'Active', 'boolean', 1, 'Active'),
        ('FullName', 'Created By', 'text', 1, 'FullName'),
        ('createddate', 'Created Date', 'date', 1, 'Createddate')
        --('updatedby', 'Updated By', 'text', 1, 'Updatedby'),
        --('updateddate', 'Updated Date', 'date', 1, 'Updateddate'),
        --('contact_First_Name', 'Contact First Name', 'text', 1, 'Contact_First_Name'),
        --('contact_Last_Name', 'Contact Last Name', 'text', 1, 'Contact_Last_Name'),
        --('contact_Email', 'Contact Email', 'text', 1, 'Contact_Email'),
        --('contact_Phone', 'Contact Phone', 'text', 1, 'Contact_Phone'),
       -- ('typeOfClient', 'Client Type', 'text', 1, 'TypeOfClient')
        --,('contact_Updatedby', 'Contact Updated By', 'text', 1, 'Contact_Updatedby'),
        --('contact_Updateddate', 'Contact Updated Date', 'date', 1, 'Contact_Updateddate')
    ) C(Field, Header, Type, Sortable, SortKey);    

 -- Grid Actions
    SELECT *
    FROM (VALUES
        ('actions', 'Actions',       'button',   'viewClient',       NULL,     NULL, NULL, 'pi pi-eye',    NULL, NULL, NULL),
        ('actions',    'Edit',       'button', 'editClient',       NULL,     NULL, NULL, 'pi pi-pencil', NULL, NULL, NULL),
        ('actions',    'Deactivate', 'button', 'deactivateClient', 'danger', 'active', CAST(0 AS BIT), 'pi pi-trash', NULL, NULL, NULL)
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

    -- Grid filters (4th result set)
    SELECT Field, Label, InputType, Format, DropdownFunction, IsRequired, DefaultValue
    FROM (VALUES
        ('active', 'Active Only', 'checkbox', CAST(NULL AS NVARCHAR(20)), CAST(NULL AS NVARCHAR(100)), 0,
            CAST(ISNULL(CAST(@Active AS INT), 0) AS NVARCHAR(50)))
    ) F(Field, Label, InputType, Format, DropdownFunction, IsRequired, DefaultValue);

END;