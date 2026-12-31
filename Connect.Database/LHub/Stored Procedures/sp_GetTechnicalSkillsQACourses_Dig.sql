/*
    Created By    : Sathish Kumar
    Created Date  : 2026-12-30
    Procedure     : LHub.sp_GetTechnicalSkillsQACourses_Dig

    Description   :
        Returns active Technical Skills video courses across all processes
        for the CONNECT LearnHub Add and View Q&A screens.

    Result Sets   :
        1. Course list with associated process, module and submodule details

    Parameters    :
        None

    Notes:
        - Returns courses irrespective of the selected process.
        - Includes first and subsequent active video courses.
        - Excludes inactive and non-video courses.
        - Excludes courses associated with inactive parent records.
        - Includes courses with and without existing questions.
        - CourseVId corresponds to SubProcessID in TBL_Question_Ans_Master.
        - Module and submodule details are nullable for direct courses.
        - Results are sorted by course name, process name and VId.

    EXEC LHub.sp_GetTechnicalSkillsQACourses_Dig;

    Modified By    :
    Modified Date  :
    Modification   :
*/
CREATE PROCEDURE [LHub].[sp_GetTechnicalSkillsQACourses_Dig]
AS
BEGIN
    SET NOCOUNT ON;

    -- 1. Retrieve active video courses with their training hierarchy
    SELECT c.VId AS CourseVId, ISNULL(c.Training,N'') AS CourseName,
           p.VId AS ProcessId, ISNULL(p.Training,N'') AS ProcessName,
           m.VId AS ModuleVId, m.Training AS ModuleName,
           s.VId AS SubmoduleVId, s.Training AS SubmoduleName
    FROM dbo.TBL_LMS_MenuLists_Master AS c
    INNER JOIN dbo.TBL_LMS_MenuLists_Master AS p
        ON p.VId=c.ProcessTraining AND p.Active<>0
    LEFT JOIN dbo.TBL_LMS_MenuLists_Master AS s
        ON s.VId=c.ParentId AND s.ModuleId<>0
        AND s.OrderId=0 AND s.[Path] IS NULL
    CROSS APPLY (VALUES
    (
        CASE
            WHEN c.ParentId=c.ProcessTraining THEN NULL
            WHEN s.VId IS NOT NULL
                THEN COALESCE(NULLIF(s.ParentId,0),NULLIF(c.GrandParentId,0))
            ELSE COALESCE(NULLIF(c.GrandParentId,0),NULLIF(c.ParentId,0))
        END
    )) AS h(ModuleVId)
    LEFT JOIN dbo.TBL_LMS_MenuLists_Master AS m ON m.VId=h.ModuleVId
    WHERE c.[Path] IS NOT NULL AND c.VFlag=1 AND c.OrderId<>0
      AND c.Active<>0
      AND (s.VId IS NULL OR s.Active<>0)
      AND (h.ModuleVId IS NULL OR m.Active<>0)
    ORDER BY c.Training, p.Training, c.VId;
END;