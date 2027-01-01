/*
    Created By    : Sathish Kumar
    Created Date  : 2026-12-22
    Procedure     : LHub.sp_GetTechnicalSkillsCourseGrid_Dig

    Description   :
        Returns Technical Skills course settings for the CONNECT LearnHub Global Table.

    Result Sets   :
        1. Paginated records
        2. Total record count
        3. Grid columns
        4. Grid actions
        5. Grid filters

    @LoggedInUserId : Authenticated Connect user ID
    @RoleId         : Authenticated role ID
    @Page           : Starts at 1
    @PageSize       : 1 to 200, default 50
    @Search         : Title, hierarchy, video ID or course ID
    @SortBy         : Approved column key, default OrderId
    @SortDirection  : ASC or DESC
    @Active         : 1 = nonzero, 0 = inactive, NULL = all known states
    @CourseStatus   : Optional exact legacy Active code, combined with @Active
    @ProcessId      : Optional process VId
    @ModuleVId      : Optional module VId
    @SubmoduleVId   : Optional submodule VId

    Notes:
        - Management grid for active Connect administrators and LMS administrators.
        - Use authenticated claims for identity and role. Never bind them from query input.
        - Preserve original integer status. This grid does not grant playback access.
        - Direct process and module children can have no submodule.
        - Sort keys are allowlisted. VId breaks ties.

    DECLARE @Actor INT, @Role INT;
    -- Set both variables to your own development account values before running.
    EXEC LHub.sp_GetTechnicalSkillsCourseGrid_Dig
        @LoggedInUserId=@Actor, @RoleId=@Role, @Active=1, @PageSize=50;

    EXEC LHub.sp_GetTechnicalSkillsCourseGrid_Dig
        @LoggedInUserId=@Actor, @RoleId=@Role, @ProcessId=2,
        @ModuleVId=5, @SubmoduleVId=6, @Active=1;

    Modified By    :
    Modified Date  :
    Modification   :
*/
CREATE PROCEDURE [LHub].[sp_GetTechnicalSkillsCourseGrid_Dig]
    @LoggedInUserId int,
    @RoleId int,
    @Page int = 1,
    @PageSize int = 50,
    @Search nvarchar(200) = NULL,
    @SortBy varchar(40) = 'OrderId',
    @SortDirection varchar(8) = 'ASC',
    @Active bit = NULL,
    @CourseStatus int = NULL,
    @ProcessId int = NULL,
    @ModuleVId int = NULL,
    @SubmoduleVId int = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM [Conn].[TBL_USERS_MASTERS]
        WHERE User_ID=@LoggedInUserId AND Role_Id=@RoleId AND Active=1 AND Role_Id IN (500,507))
        THROW 51200, 'Course management access required.', 1;
    IF ISNULL(@Page,0)<1 OR ISNULL(@PageSize,0) NOT BETWEEN 1 AND 200
        THROW 51201, 'Invalid page or page size.', 1;
    IF @ProcessId<1 OR @ModuleVId<1 OR @SubmoduleVId<1 OR @CourseStatus NOT IN (0,1,2)
        THROW 51202, 'Invalid hierarchy or status filter.', 1;
    SET @SortBy=UPPER(TRIM(@SortBy));
    SET @SortDirection=UPPER(TRIM(@SortDirection));
    IF @SortBy IS NULL OR @SortBy NOT IN ('VID','PROCESSNAME','MODULENAME','SUBMODULENAME','TRAINING','VIDEOID','ORDERID','ACTIVE')
        THROW 51203, 'Invalid sort column.', 1;
    IF @SortDirection IS NULL OR @SortDirection NOT IN ('ASC','DESC')
        THROW 51204, 'Invalid sort direction.', 1;

    DECLARE @Offset bigint = (CONVERT(bigint,@Page)-1)*@PageSize;
    SET @Search = NULLIF(LTRIM(RTRIM(@Search)), N'');

    SELECT c.VId, ISNULL(c.Training,N'') AS Training, c.ProcessTraining AS ProcessId,
           ISNULL(p.Training,N'') AS ProcessName, h.ModuleVId, ISNULL(m.Training,N'') AS ModuleName,
           s.VId AS SubmoduleVId, ISNULL(s.Training,N'') AS SubmoduleName,
           c.VideoId, c.OrderId,

    -- Treat first and subsequent videos as active in the course grid.
    -- Preserve the original database status for first-video validation.
    CASE
    WHEN c.Active = 0 THEN 0
    ELSE 1
    END AS Active

    INTO #Filtered
    FROM dbo.TBL_LMS_MenuLists_Master AS c
    LEFT JOIN dbo.TBL_LMS_MenuLists_Master AS p ON p.VId=c.ProcessTraining
    LEFT JOIN dbo.TBL_LMS_MenuLists_Master AS s ON s.VId=c.ParentId
        AND s.ModuleId<>0 AND s.OrderId=0 AND s.[Path] IS NULL
    CROSS APPLY (VALUES (CASE
        WHEN c.ParentId=c.ProcessTraining THEN NULL
        WHEN s.VId IS NOT NULL THEN COALESCE(NULLIF(s.ParentId,0),NULLIF(c.GrandParentId,0))
        ELSE COALESCE(NULLIF(c.GrandParentId,0),NULLIF(c.ParentId,0))
    END)) AS h(ModuleVId)
    LEFT JOIN dbo.TBL_LMS_MenuLists_Master AS m ON m.VId=h.ModuleVId
    WHERE c.[Path] IS NOT NULL AND c.VFlag=1 AND c.OrderId<>0 AND c.Active IS NOT NULL
      AND (@Active IS NULL OR (@Active=1 AND c.Active<>0) OR (@Active=0 AND c.Active=0))
      AND (@CourseStatus IS NULL OR c.Active=@CourseStatus)
      AND (@ProcessId IS NULL OR c.ProcessTraining=@ProcessId)
      AND (@ModuleVId IS NULL OR h.ModuleVId=@ModuleVId)
      AND (@SubmoduleVId IS NULL OR s.VId=@SubmoduleVId)
      AND (
          @Search IS NULL
          OR c.Training LIKE N'%' + @Search + N'%'
          OR c.VideoId LIKE N'%' + @Search + N'%'
          OR p.Training LIKE N'%' + @Search + N'%'
          OR m.Training LIKE N'%' + @Search + N'%'
          OR s.Training LIKE N'%' + @Search + N'%'
          OR CONVERT(nvarchar(12),c.VId) LIKE N'%' + @Search + N'%'
      );

    -- 1. Page
    SELECT VId, Training, ProcessId, ProcessName, ModuleVId, ModuleName,
           SubmoduleVId, SubmoduleName, VideoId, OrderId, Active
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
        CASE WHEN @SortBy='TRAINING' AND @SortDirection='ASC' THEN Training END ASC,
        CASE WHEN @SortBy='TRAINING' AND @SortDirection='DESC' THEN Training END DESC,
        CASE WHEN @SortBy='VIDEOID' AND @SortDirection='ASC' THEN VideoId END ASC,
        CASE WHEN @SortBy='VIDEOID' AND @SortDirection='DESC' THEN VideoId END DESC,
        CASE WHEN @SortBy='ORDERID' AND @SortDirection='ASC' THEN OrderId END ASC,
        CASE WHEN @SortBy='ORDERID' AND @SortDirection='DESC' THEN OrderId END DESC,
        CASE WHEN @SortBy='ACTIVE' AND @SortDirection='ASC' THEN Active END ASC,
        CASE WHEN @SortBy='ACTIVE' AND @SortDirection='DESC' THEN Active END DESC,
        VId ASC
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;

    -- 2. Count
    SELECT COUNT(*) AS TotalCount FROM #Filtered;

    -- 3. Columns
    SELECT Field, Header, [Type], CAST(1 AS bit) AS Sortable, SortKey
    FROM (VALUES
        (1,'vId','ID','number','VId'),
        (2,'processName','Process','text','ProcessName'),
        (3,'moduleName','Module','text','ModuleName'),
        (4,'submoduleName','Submodule','text','SubmoduleName'),
        (5,'training','Course','text','Training'),
        (6,'videoId','Video ID','text','VideoId'),
        (7,'active','Active','number','Active')
    ) AS c(Seq,Field,Header,[Type],SortKey)
    ORDER BY Seq;

    -- 4. Grid actions and active status badge formatting.
    -- Allow viewing all courses and hide Delete for inactive courses.

    SELECT FieldName, Label, [Type], Method, Variant, Icon, HideWhenField, HideWhenEquals, CssClass
    FROM (VALUES
        (1,'actions','View','button','viewRecord','default','pi pi-eye',NULL,NULL,NULL),
        (2,'actions','Delete','button','deleteRecord','danger','pi pi-trash','active',0,NULL),
        (3,'active','Status','badge',NULL,'default',NULL,NULL,NULL,
            'value == 1 ? "background-color:#dcfce7;color:#15803d;padding:4px 10px;border-radius:12px;font-weight:600;" : "background-color:#fee2e2;color:#b91c1c;padding:4px 10px;border-radius:12px;font-weight:600;"'
        )
    ) AS a (Seq, FieldName, Label, [Type], Method, Variant, Icon, HideWhenField, HideWhenEquals, CssClass)
    ORDER BY Seq;

    -- 5. Unchecked omits active. An explicit false is useful in Scalar.
    SELECT 'active' AS Field, 'Active Only' AS Label, 'checkbox' AS InputType,
           CAST(0 AS bit) AS IsRequired, '1' AS DefaultValue;
END;
