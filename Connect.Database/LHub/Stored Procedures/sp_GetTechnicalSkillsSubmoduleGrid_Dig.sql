/*
    Created By    : Sathish Kumar
    Created Date  : 2026-12-22
    Procedure     : LHub.sp_GetTechnicalSkillsSubmoduleGrid_Dig

    Description   :
        Returns Technical Skills submodules and their parent process
        and module names for the CONNECT LearnHub Global Table.

    Result Sets   :
        1. Paginated records
        2. Total record count
        3. Grid columns
        4. Grid actions
        5. Grid filters

    @Page          : Page number, minimum 1, default 1
    @PageSize      : Records per page, 1 to 200, default 50
    @Search        : Optional search by ID, process, module or submodule name
    @SortBy        : VId (default), ProcessName, ModuleName, SubmoduleName or Active
    @SortDirection : ASC (default) or DESC
    @Active        : 1 = Active, 0 = Inactive, NULL = All known states
    @ProcessId     : Optional process VId matched against ProcessTraining
    @ModuleVId     : Optional parent module VId matched against ParentId

    Notes:
        - Submodules have Path IS NULL, OrderId = 0 and ModuleId <> 0.
        - ModuleId is the legacy submodule number.
        - Rows with NULL Active are excluded. Nonzero values display as 1.
        - Sorting uses a validated whitelist and VId as a tie-breaker.
        - The API service filters grid actions by role.

    EXEC LHub.sp_GetTechnicalSkillsSubmoduleGrid_Dig
        @Active = 1,
        @Page = 1,
        @PageSize = 50;

    EXEC LHub.sp_GetTechnicalSkillsSubmoduleGrid_Dig
        @ProcessId = 2,
        @ModuleVId = 5,
        @Active = 1;

    EXEC LHub.sp_GetTechnicalSkillsSubmoduleGrid_Dig
        @Search = N'Basics',
        @SortBy = 'SubmoduleName',
        @SortDirection = 'ASC';

    Modified By    :
    Modified Date  :
    Modification   :
*/
CREATE PROCEDURE [LHub].[sp_GetTechnicalSkillsSubmoduleGrid_Dig]
    @Page int = 1,
    @PageSize int = 50,
    @Search nvarchar(200) = NULL,
    @SortBy varchar(40) = 'VId',
    @SortDirection varchar(8) = 'ASC',
    @Active bit = NULL,
    @ProcessId int = NULL,
    @ModuleVId int = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET @SortBy = UPPER(TRIM(@SortBy));
    SET @SortDirection = UPPER(TRIM(@SortDirection));
    IF ISNULL(@Page,0)<1 OR ISNULL(@PageSize,0) NOT BETWEEN 1 AND 200
        THROW 51002, 'Invalid page or page size.', 1;
    IF @ProcessId < 1 OR @ModuleVId < 1
        THROW 51003, 'Parent IDs must be positive.', 1;
    IF @SortBy IS NULL OR @SortBy NOT IN ('VID','PROCESSNAME','MODULENAME','SUBMODULENAME','ACTIVE')
        THROW 51004, 'Invalid sort column.', 1;
    IF @SortDirection IS NULL OR @SortDirection NOT IN ('ASC','DESC')
        THROW 51005, 'Invalid sort direction.', 1;

    DECLARE @Offset bigint = (CONVERT(bigint,@Page)-1)*@PageSize;
    DECLARE @Pattern nvarchar(402) = NULLIF(TRIM(@Search),N'');
    SET @Pattern = N'%' + REPLACE(REPLACE(REPLACE(REPLACE(@Pattern,N'~',N'~~'),N'%',N'~%'),N'_',N'~_'),N'[',N'~[') + N'%';

    SELECT s.VId, ISNULL(s.Training,N'') AS SubmoduleName,
           s.ProcessTraining AS ProcessId, ISNULL(p.Training,N'') AS ProcessName,
           s.ParentId AS ModuleVId, ISNULL(m.Training,N'') AS ModuleName,
           s.ModuleId, CASE WHEN s.Active=0 THEN 0 ELSE 1 END AS Active
    INTO #Filtered
    FROM dbo.TBL_LMS_MenuLists_Master AS s
    LEFT JOIN dbo.TBL_LMS_MenuLists_Master AS p ON p.VId=s.ProcessTraining
    LEFT JOIN dbo.TBL_LMS_MenuLists_Master AS m ON m.VId=s.ParentId
    WHERE s.Path IS NULL AND s.OrderId=0 AND s.ModuleId<>0
      AND s.Active IS NOT NULL
      AND (@Active IS NULL OR (@Active=1 AND s.Active<>0) OR (@Active=0 AND s.Active=0))
      AND (@ProcessId IS NULL OR s.ProcessTraining=@ProcessId)
      AND (@ModuleVId IS NULL OR s.ParentId=@ModuleVId)
      AND (@Pattern IS NULL OR s.Training LIKE @Pattern ESCAPE N'~'
        OR p.Training LIKE @Pattern ESCAPE N'~' OR m.Training LIKE @Pattern ESCAPE N'~'
        OR CONVERT(nvarchar(12),s.VId) LIKE @Pattern ESCAPE N'~');

    -- 1. Current page
    SELECT VId, SubmoduleName, ProcessId, ProcessName, ModuleVId, ModuleName, ModuleId, Active
    FROM #Filtered
    ORDER BY
        CASE WHEN @SortBy='VID' AND @SortDirection='ASC' THEN VId END ASC,
        CASE WHEN @SortBy='VID' AND @SortDirection='DESC' THEN VId END DESC,
        CASE WHEN @SortBy='PROCESSNAME' AND @SortDirection='ASC' THEN ProcessName END ASC,
        CASE WHEN @SortBy='PROCESSNAME' AND @SortDirection='DESC' THEN ProcessName END DESC,
        CASE WHEN @SortBy='MODULENAME' AND @SortDirection='ASC' THEN ModuleName END ASC,
        CASE WHEN @SortBy='MODULENAME' AND @SortDirection='DESC' THEN ModuleName END DESC,
        CASE WHEN @SortBy='SUBMODULENAME' AND @SortDirection='ASC' THEN SubmoduleName END ASC,
        CASE WHEN @SortBy='SUBMODULENAME' AND @SortDirection='DESC' THEN SubmoduleName END DESC,
        CASE WHEN @SortBy='ACTIVE' AND @SortDirection='ASC' THEN Active END ASC,
        CASE WHEN @SortBy='ACTIVE' AND @SortDirection='DESC' THEN Active END DESC,
        VId ASC
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;

    -- 2. Total before paging
    SELECT COUNT(*) AS TotalCount FROM #Filtered;

    -- 3. Grid columns
    SELECT Field, Header, [Type], CAST(1 AS bit) AS Sortable, SortKey
    FROM (VALUES
        (1,'vId','ID','number','VId'),
        (2,'processName','Process','text','ProcessName'),
        (3,'moduleName','Module','text','ModuleName'),
        (4,'submoduleName','Submodule','text','SubmoduleName'),
        (5,'active','Active','number','Active')
    ) AS c(Seq,Field,Header,[Type],SortKey)
    ORDER BY Seq;

    -- 4. These are candidate actions only. Non-admin responses are limited to View by the service.
    SELECT 'actions' AS FieldName, Label, 'button' AS [Type], Method, Variant, Icon,
           CASE WHEN Seq>1 THEN 'active' END AS HideWhenField,
           CASE WHEN Seq>1 THEN 0 END AS HideWhenEquals
    FROM (VALUES
        (1,'View','viewRecord','default','pi pi-eye'),
        (2,'Edit','editRecord','default','pi pi-pencil'),
        (3,'Delete','deleteRecord','danger','pi pi-trash')
    ) AS a(Seq,Label,Method,Variant,Icon)
    ORDER BY Seq;

    -- 5. Unchecked omits active. An explicit false is useful in Scalar.
    SELECT 'active' AS Field, 'Active Only' AS Label, 'checkbox' AS InputType,
           CAST(0 AS bit) AS IsRequired, '1' AS DefaultValue;
END;
