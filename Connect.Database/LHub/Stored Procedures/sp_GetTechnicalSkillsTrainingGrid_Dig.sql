/*
  Created by  :  Sathish Kumar
  Created on  :  2026-12-22


  Purpose: Return Technical Skills Process or Module settings for the Connect global grid.
  Source: dbo.TBL_LMS_MenuLists_Master. No changes to training data.
  @Active: NULL = all known states, 1 = nonzero, 0 = inactive.
  @ProcessId: optional parent filter for MODULE. @GridType comes from the API route.
  Sample: EXEC [LHub].[sp_GetTechnicalSkillsTrainingGrid_Dig] @GridType='PROCESS', @Active=1;
  Sample: EXEC [LHub].[sp_GetTechnicalSkillsTrainingGrid_Dig] @GridType='MODULE', @PageSize=50;
  Returns: items, total count, columns, candidate actions, filters. Service applies role rules.
*/
CREATE PROCEDURE [LHub].[sp_GetTechnicalSkillsTrainingGrid_Dig]
    @GridType varchar(20),
    @Page int = 1,
    @PageSize int = 50,
    @Search nvarchar(200) = NULL,
    @SortBy varchar(40) = 'Training',
    @SortDirection varchar(8) = 'ASC',
    @Active bit = NULL,
    @ProcessId int = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET @GridType = UPPER(TRIM(@GridType));
    SET @SortBy = UPPER(TRIM(@SortBy));
    SET @SortDirection = UPPER(TRIM(@SortDirection));
    IF @GridType IS NULL OR @GridType NOT IN ('PROCESS','MODULE')
        THROW 51001, 'Invalid grid type.', 1;
    IF ISNULL(@Page,0) < 1 OR ISNULL(@PageSize,0) NOT BETWEEN 1 AND 200
        THROW 51002, 'Invalid page or page size.', 1;
    IF @ProcessId IS NOT NULL AND (@ProcessId < 1 OR @GridType <> 'MODULE')
        THROW 51003, 'ProcessId must be positive and applies only to MODULE.', 1;
    IF @SortBy IS NULL OR (@SortBy NOT IN ('VID','TRAINING','ACTIVE')
        AND NOT (@GridType='MODULE' AND @SortBy='PROCESSNAME'))
        THROW 51004, 'Invalid sort column.', 1;
    IF @SortDirection IS NULL OR @SortDirection NOT IN ('ASC','DESC')
        THROW 51005, 'Invalid sort direction.', 1;

    DECLARE @Offset bigint = (CONVERT(bigint,@Page)-1)*@PageSize;
    DECLARE @Pattern nvarchar(402) = NULLIF(TRIM(@Search),N'');
    SET @Pattern = N'%' + REPLACE(REPLACE(REPLACE(REPLACE(@Pattern,N'~',N'~~'),N'%',N'~%'),N'_',N'~_'),N'[',N'~[') + N'%';

    -- Use the same hierarchy predicates as the two EF Core list methods.
    SELECT m.VId, ISNULL(m.Training,N'') AS Training, m.ProcessTraining,
           ISNULL(p.Training,N'') AS ProcessName, m.Active
    INTO #Filtered
    FROM dbo.TBL_LMS_MenuLists_Master AS m
    LEFT JOIN dbo.TBL_LMS_MenuLists_Master AS p
        ON p.VId=m.ProcessTraining AND p.ProcessTraining IS NULL AND p.Path IS NULL AND p.ParentId IS NULL
    WHERE m.Active IS NOT NULL
      AND (@Active IS NULL OR (@Active=1 AND m.Active<>0) OR (@Active=0 AND m.Active=0))
      AND ((@GridType='PROCESS' AND m.ProcessTraining IS NULL AND m.Path IS NULL AND m.ParentId IS NULL)
        OR (@GridType='MODULE' AND m.ProcessTraining IS NOT NULL AND m.ModuleId=0
          AND (m.VFlag=0 OR m.VFlag IS NULL) AND (m.Path IS NULL OR m.Path<>N'')
          AND (@ProcessId IS NULL OR m.ProcessTraining=@ProcessId)))
      AND (@Pattern IS NULL OR m.Training LIKE @Pattern ESCAPE N'~'
           OR p.Training LIKE @Pattern ESCAPE N'~' OR CONVERT(nvarchar(12),m.VId) LIKE @Pattern ESCAPE N'~');

    -- 1. Dapper maps only the properties on the requested row DTO.
    -- Present nonzero as 1 only for this settings grid. No changes to stored statuses.
    SELECT VId, Training, ProcessTraining, ProcessName, CASE WHEN Active=0 THEN 0 ELSE 1 END AS Active
    FROM #Filtered
    ORDER BY
        CASE WHEN @SortBy='VID' AND @SortDirection='ASC' THEN VId END ASC,
        CASE WHEN @SortBy='VID' AND @SortDirection='DESC' THEN VId END DESC,
        CASE WHEN @SortBy='TRAINING' AND @SortDirection='ASC' THEN Training END ASC,
        CASE WHEN @SortBy='TRAINING' AND @SortDirection='DESC' THEN Training END DESC,
        CASE WHEN @SortBy='PROCESSNAME' AND @SortDirection='ASC' THEN ProcessName END ASC,
        CASE WHEN @SortBy='PROCESSNAME' AND @SortDirection='DESC' THEN ProcessName END DESC,
        CASE WHEN @SortBy='ACTIVE' AND @SortDirection='ASC' THEN CASE WHEN Active=0 THEN 0 ELSE 1 END END ASC,
        CASE WHEN @SortBy='ACTIVE' AND @SortDirection='DESC' THEN CASE WHEN Active=0 THEN 0 ELSE 1 END END DESC,
        VId ASC
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;

    -- 2. Count before paging, even if the requested page is empty.
    SELECT COUNT(*) AS TotalCount FROM #Filtered;

    -- 3. Grid column field names match the serialized row properties.
    SELECT Field, Header, [Type], CAST(1 AS bit) AS Sortable, SortKey
    FROM (VALUES
        (1,'vId','ID','number','VId'),
        (2,'processName','Process','text','ProcessName'),
        (3,'training',CASE WHEN @GridType='PROCESS' THEN 'Process Name' ELSE 'Module Name' END,'text','Training'),
        (4,'active','Active','number','Active')
    ) AS c(Seq,Field,Header,[Type],SortKey)
    WHERE Seq<>2 OR @GridType='MODULE'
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
