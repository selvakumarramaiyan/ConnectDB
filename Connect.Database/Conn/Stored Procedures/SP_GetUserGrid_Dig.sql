/*
===============================================================================
Procedure Name : [Conn].[SP_GetUserGrid_Dig]

Description    : Retrieves User records for the Global Grid.
                 Supports pagination, searching, dynamic sorting,
                 Active status filtering, and manager hierarchy search.

Table Used     : [Conn].[TBL_USERS_MASTERS]

Actual Columns :
                 User_ID, Username, First_Name, Last_Name, Title,
                 Email, Phone, Reporting_manager, Is_Manager, Role_Id,
                 Active, Createdby, Createddate, UpdatedBy, Updateddate,
                 Login_Status, Location, DOJ, ShiftType, IsMIS, Entity,
                 PA, IsMFA, EmailNotify, RoleName

Result Sets    :
                 1. Paginated User records.
                 2. Total record count.
                 3. Grid column configuration.
                 4. Grid action configuration.
                 5. Grid filter configuration.

-- Test execution

-- 1. Default execution (10 records)
EXEC [Conn].[SP_GetUserGrid_Dig]
    @Page = 1,
    @PageSize = 10;

GO

Created By     : Karthikeyan
Created Date   : 2026-12-16
===============================================================================
*/

CREATE PROCEDURE [Conn].[SP_GetUserGrid_Dig]
(
    @Page INT = 1,
    @PageSize INT = 10,
    @Search NVARCHAR(200) = NULL,
    @SortBy NVARCHAR(50) = 'Username',
    @SortDirection NVARCHAR(4) = 'ASC',
    @Active BIT = null
)
AS
BEGIN
    SET NOCOUNT ON;

    -- Pagination validation
    SET @Page = CASE WHEN @Page < 1 THEN 1 ELSE @Page END;

    SET @PageSize = CASE
                        WHEN @PageSize < 1 THEN 10
                        WHEN @PageSize > 200 THEN 200
                        ELSE @PageSize
                    END;

    SET @Search = NULLIF(LTRIM(RTRIM(@Search)), '');

    SET @SortDirection = CASE
                            WHEN UPPER(@SortDirection) = 'DESC' THEN 'DESC'
                            ELSE 'ASC'
                         END;


    -- Allowed sorting columns
    IF @SortBy NOT IN
    (
        'User_ID', 'Username', 'First_Name', 'Last_Name', 'Title',
        'Email', 'Phone', 'Is_Manager', 'Role_Id', 'Active',
        'Createddate', 'Updateddate', 'Login_Status', 'Location',
        'DOJ', 'ShiftType', 'IsMIS', 'Entity', 
        'RoleName', 'ReportingManagerName', 'SuperManagerName'
    )
    BEGIN
        SET @SortBy = 'Username';
    END;
    DECLARE @OrderBy NVARCHAR(200) =
    QUOTENAME(@SortBy) + N' ' + @SortDirection
    + CASE WHEN @SortBy = 'User_ID' THEN N'' ELSE N', User_ID ASC' END;

    DECLARE @SQL NVARCHAR(MAX);

    SET @SQL = N'
    -- Filter users and resolve manager hierarchy
    SELECT
        U.User_ID,
        U.Username,
        U.First_Name,
        U.Last_Name,
        U.Title,
        U.Email,
        U.Phone,

        U.Reporting_manager,

        RM.First_Name AS ReportingManagerFirstName,
        RM.Last_Name AS ReportingManagerLastName,

        CONCAT(RM.First_Name, '' '', RM.Last_Name) AS reportingManagerName,

        RM.Reporting_manager AS SuperManagerId,

        SM.First_Name AS SuperManagerFirstName,
        SM.Last_Name AS SuperManagerLastName,

        CONCAT(SM.First_Name, '' '', SM.Last_Name) AS superManagerName,

        U.Is_Manager,
        U.Role_Id,
        U.Active,
        U.Createdby,
        U.Createddate,
        U.UpdatedBy,
        U.Updateddate,
        U.Login_Status,
        U.Location,
        U.DOJ,
        U.ShiftType,
        U.IsMIS,
        U.Entity,
       
        U.PA,
        U.IsMFA,
        U.EmailNotify,
        U.RoleName

    INTO #FilteredUsers

    FROM [Conn].[TBL_USERS_MASTERS] U

    LEFT JOIN [Conn].[TBL_USERS_MASTERS] RM
        ON U.Reporting_manager = RM.User_ID

    LEFT JOIN [Conn].[TBL_USERS_MASTERS] SM
        ON RM.Reporting_manager = SM.User_ID

    WHERE (@Active IS NULL OR U.Active = @Active)
    AND
    (
        @Search IS NULL

        OR U.Username LIKE ''%'' + @Search + ''%''
        OR U.First_Name LIKE ''%'' + @Search + ''%''
        OR U.Last_Name LIKE ''%'' + @Search + ''%''
        OR CONCAT(U.First_Name, '' '', U.Last_Name) LIKE ''%'' + @Search + ''%''
        OR U.Email LIKE ''%'' + @Search + ''%''
        OR U.Phone LIKE ''%'' + @Search + ''%''
        OR U.Title LIKE ''%'' + @Search + ''%''
        OR U.RoleName LIKE ''%'' + @Search + ''%''
        OR U.Location LIKE ''%'' + @Search + ''%''
        OR U.Entity LIKE ''%'' + @Search + ''%''
        OR U.ShiftType LIKE ''%'' + @Search + ''%''
        OR U.Login_Status LIKE ''%'' + @Search + ''%''
        OR CONVERT(NVARCHAR(200), U.User_ID) LIKE ''%'' + @Search + ''%''
        OR CONVERT(NVARCHAR(200), U.Role_Id) LIKE ''%'' + @Search + ''%''

        -- Reporting Manager Search
        OR RM.First_Name LIKE ''%'' + @Search + ''%''
        OR RM.Last_Name LIKE ''%'' + @Search + ''%''
        OR CONCAT(RM.First_Name, '' '', RM.Last_Name) LIKE ''%'' + @Search + ''%''

        -- Super Manager Search
        OR SM.First_Name LIKE ''%'' + @Search + ''%''
        OR SM.Last_Name LIKE ''%'' + @Search + ''%''
        OR CONCAT(SM.First_Name, '' '', SM.Last_Name) LIKE ''%'' + @Search + ''%''
    );

    -- User Grid Data
    SELECT *
    FROM #FilteredUsers
    ORDER BY ' + @OrderBy + N'
    OFFSET (@Page - 1) * @PageSize ROWS
    FETCH NEXT @PageSize ROWS ONLY;

    -- Total Count
    SELECT COUNT(1) AS TotalCount
    FROM #FilteredUsers;
    ';

    EXEC sp_executesql
        @SQL,
        N'@Search NVARCHAR(200), @Page INT, @PageSize INT, @Active BIT',
        @Search = @Search,
        @Page = @Page,
        @PageSize = @PageSize,
        @Active = @Active;

    -- Grid Columns
    SELECT Field, Header, Type, Sortable, SortKey
    FROM (VALUES
        ('userId', 'User ID', 'number', 1, 'User_ID'),
        ('username', 'Username', 'text', 1, 'Username'),
        ('firstName', 'First Name', 'text', 1, 'First_Name'),
        ('lastName', 'Last Name', 'text', 1, 'Last_Name'),
        ('title', 'Title', 'text', 1, 'Title'),
        ('email', 'Email', 'text', 1, 'Email'),
        ('phone', 'Phone', 'text', 1, 'Phone'),
        ('roleName', 'Role', 'text', 1, 'RoleName'),
        ('reportingManagerName', 'Reporting Manager', 'text', 1, 'ReportingManagerName'),
        --('superManagerName', 'Super Manager', 'text', 1, 'SuperManagerName'),
        ('isManager', 'Manager', 'boolean', 1, 'Is_Manager'),
        ('location', 'Location', 'text', 1, 'Location'),
        --,('entity', 'Entity', 'text', 1, 'Entity'),
       -- ('loginStatus', 'Login Status', 'text', 1, 'Login_Status'),
        --('doj', 'Date of Joining', 'date', 1, 'DOJ'),
        --('shiftType', 'Shift Type', 'text', 1, 'ShiftType'),
         ('active', 'Active', 'boolean', 1, 'Active')
        --('createddate', 'Created Date', 'date', 1, 'Createddate'),
       -- ('updateddate', 'Updated Date', 'date', 1, 'Updateddate')
    ) C(Field, Header, Type, Sortable, SortKey);

 -- Grid Actions
SELECT *
FROM (VALUES
    ('actions', 'Actions',        'link',   'viewUser',       NULL,     NULL, NULL, 'pi pi-eye',    NULL, NULL, NULL),
    ('actions',    'Edit',        'button', 'editUser',       NULL,     NULL, NULL, 'pi pi-pencil', NULL, NULL, NULL),
    ('actions',    'Deactivate',  'button', 'deactivateUser', 'danger', 'active', CAST(0 AS BIT), 'pi pi-trash', NULL, NULL, NULL),
    ('active', 'Style', 'badge', 'active', NULL, 'active', CAST(0 AS BIT), NULL, 'background-color:#dcfce7;color:#166534;padding:4px 8px;border-radius:6px;', NULL, NULL),
    ('active', 'Style', 'badge', 'active', NULL, 'active', CAST(1 AS BIT), NULL, 'background-color:#fee2e2;color:#991b1b;padding:4px 8px;border-radius:6px;', NULL, NULL)       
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

    -- Grid Filters (4th result set)
    SELECT Field, Label, InputType, Format, DropdownFunction, IsRequired, DefaultValue
    FROM (VALUES
        ('active', 'Active Only', 'checkbox', CAST(NULL AS NVARCHAR(20)), CAST(NULL AS NVARCHAR(100)), 0,1)         
    ) F(Field, Label, InputType, Format, DropdownFunction, IsRequired, DefaultValue);

   

END;