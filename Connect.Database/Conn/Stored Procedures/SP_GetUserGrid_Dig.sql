
CREATE   PROCEDURE [Conn].[SP_GetUserGrid_Dig]
(
    @Page INT = 1,
    @PageSize INT = 10,
    @Search NVARCHAR(200) = NULL,
    @SortBy NVARCHAR(50) = 'Username',
    @SortDirection NVARCHAR(4) = 'ASC'
)
AS
BEGIN
    SET NOCOUNT ON;

    -- Pagination validation
    SET @Page = CASE WHEN @Page < 1 THEN 1 ELSE @Page END;

    SET @PageSize = CASE
                        WHEN @PageSize < 1 THEN 10
                        WHEN @PageSize > 100 THEN 100
                        ELSE @PageSize
                    END;

    SET @Search = NULLIF(LTRIM(RTRIM(@Search)), '');

    SET @SortDirection =
        CASE WHEN UPPER(@SortDirection) = 'DESC'
             THEN 'DESC' ELSE 'ASC' END;

    -- Allowed sorting columns
    IF @SortBy NOT IN
    (
        'User_ID',
        'Username',
        'First_Name',
        'Last_Name',
        'Title',
        'Email',
        'Phone',
        'Reporting_manager',
        'Is_Manager',
        'Role_Id',
        'Active',
        'Createddate',
        'Updateddate',
        'Login_Status',
        'Location',
        'DOJ',
        'ShiftType',
        'IsMIS',
        'Entity',
        'IsSPLI',
        'RoleName'
    )
        SET @SortBy = 'Username';

    DECLARE @SQL NVARCHAR(MAX);

    SET @SQL = N'
    ;WITH FilteredUsers AS
    (
        SELECT
            User_ID,
            Username,
            First_Name,
            Last_Name,
            Title,
            Email,
            Phone,
            Reporting_manager,
            Is_Manager,
            Role_Id,
            Active,
            Createdby,
            Createddate,
            UpdatedBy,
            Updateddate,
            Login_Status,
            Location,
            DOJ,
            ShiftType,
            IsMIS,
            Entity,
            IsSPLI,
            RoleName
        FROM [Conn].[TBL_USERS_MASTERS]
        WHERE
            @Search IS NULL
            OR Username LIKE ''%'' + @Search + ''%''
            OR First_Name LIKE ''%'' + @Search + ''%''
            OR Last_Name LIKE ''%'' + @Search + ''%''
            OR (First_Name + '' '' + Last_Name)
                    LIKE ''%'' + @Search + ''%''
            OR Email LIKE ''%'' + @Search + ''%''
            OR Phone LIKE ''%'' + @Search + ''%''
            OR Title LIKE ''%'' + @Search + ''%''
            OR RoleName LIKE ''%'' + @Search + ''%''
            OR Location LIKE ''%'' + @Search + ''%''
            OR Entity LIKE ''%'' + @Search + ''%''
            OR ShiftType LIKE ''%'' + @Search + ''%''
            OR Login_Status LIKE ''%'' + @Search + ''%''
            OR CONVERT(NVARCHAR(200), User_ID)
                    LIKE ''%'' + @Search + ''%''
            OR CONVERT(NVARCHAR(200), Role_Id)
                    LIKE ''%'' + @Search + ''%''
            OR CONVERT(NVARCHAR(200), Reporting_manager)
                    LIKE ''%'' + @Search + ''%''
    )

    -- User Grid Data
    SELECT
        User_ID,
        Username,
        First_Name,
        Last_Name,
        Title,
        Email,
        Phone,
        Reporting_manager,
        Is_Manager,
        Role_Id,
        Active,
        Createdby,
        Createddate,
        UpdatedBy,
        Updateddate,
        Login_Status,
        Location,
        DOJ,
        ShiftType,
        IsMIS,
        Entity,
        IsSPLI,
        RoleName
    FROM FilteredUsers
    ORDER BY ' + QUOTENAME(@SortBy) + N' ' + @SortDirection + N',
             User_ID ASC
    OFFSET (@Page - 1) * @PageSize ROWS
    FETCH NEXT @PageSize ROWS ONLY;

    -- Total Count
    SELECT COUNT(1) AS TotalCount
    FROM [Conn].[TBL_USERS_MASTERS]
    WHERE
        @Search IS NULL
        OR Username LIKE ''%'' + @Search + ''%''
        OR First_Name LIKE ''%'' + @Search + ''%''
        OR Last_Name LIKE ''%'' + @Search + ''%''
        OR (First_Name + '' '' + Last_Name)
                LIKE ''%'' + @Search + ''%''
        OR Email LIKE ''%'' + @Search + ''%''
        OR Phone LIKE ''%'' + @Search + ''%''
        OR Title LIKE ''%'' + @Search + ''%''
        OR RoleName LIKE ''%'' + @Search + ''%''
        OR Location LIKE ''%'' + @Search + ''%''
        OR Entity LIKE ''%'' + @Search + ''%''
        OR ShiftType LIKE ''%'' + @Search + ''%''
        OR Login_Status LIKE ''%'' + @Search + ''%''
        OR CONVERT(NVARCHAR(200), User_ID)
                LIKE ''%'' + @Search + ''%''
        OR CONVERT(NVARCHAR(200), Role_Id)
                LIKE ''%'' + @Search + ''%''
        OR CONVERT(NVARCHAR(200), Reporting_manager)
                LIKE ''%'' + @Search + ''%'';
    ';

    EXEC sp_executesql
        @SQL,
        N'@Search NVARCHAR(200), @Page INT, @PageSize INT',
        @Search = @Search,
        @Page = @Page,
        @PageSize = @PageSize;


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
        ('reportingManager', 'Reporting Manager', 'text', 1, 'Reporting_manager'),
        ('isManager', 'Manager', 'boolean', 1, 'Is_Manager'),
        ('location', 'Location', 'text', 1, 'Location'),
        ('entity', 'Entity', 'text', 1, 'Entity'),
        ('loginStatus', 'Login Status', 'text', 1, 'Login_Status'),
        ('doj', 'Date of Joining', 'date', 1, 'DOJ'),
        ('shiftType', 'Shift Type', 'text', 1, 'ShiftType'),
        ('active', 'Active', 'boolean', 1, 'Active'),
        ('createddate', 'Created Date', 'date', 1, 'Createddate'),
        ('updateddate', 'Updated Date', 'date', 1, 'Updateddate')
    ) C(Field, Header, Type, Sortable, SortKey);


    -- Grid Actions
    SELECT *
    FROM (VALUES
        ('View', 'link', 'viewUser', NULL, NULL, NULL),
        ('Edit', 'button', 'editUser', NULL, NULL, NULL),
        ('Deactivate', 'button', 'deactivateUser',
            'danger', 'active', CAST(0 AS BIT))
    ) A(Label, Type, Method, Variant, HideWhenField, HideWhenEquals);

END;