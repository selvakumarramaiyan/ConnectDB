/*
    Created By    : Sathish Kumar
    Created Date  : 2026-12-30
    Procedure     : LHub.sp_GetTechnicalSkillsQA_Dig

    Description   :
        Returns active questions, answer options and the correct answer
        for a selected Technical Skills course in the CONNECT LearnHub
        View and Update Q&A screen.

    Result Sets   :
        1. Course-specific questions and answer options

    @CourseVId    : Selected course VId, mandatory positive integer

    Notes:
        - CourseVId corresponds to SubProcessID in TBL_Question_Ans_Master.
        - Returns only active questions associated with the selected course.
        - Includes first and subsequent active video courses.
        - Excludes inactive and non-video courses.
        - Excludes courses associated with inactive parent records.
        - CorrectOption returns the selected option number from 1 to 4.
        - Missing or multiple correct answers return NULL for admin review.
        - Returns an empty result set when no matching questions exist.
        - Questions are ordered by QuestionId in ascending order.

    EXEC LHub.sp_GetTechnicalSkillsQA_Dig
        @CourseVId = 7;

    EXEC LHub.sp_GetTechnicalSkillsQA_Dig
        @CourseVId = 8;

    Modified By    :
    Modified Date  :
    Modification   :
*/
CREATE PROCEDURE [LHub].[sp_GetTechnicalSkillsQA_Dig]
    @CourseVId int
AS
BEGIN
    SET NOCOUNT ON;

    -- 1. Validate course ID
    IF ISNULL(@CourseVId,0)<1
        THROW 51001, 'Course ID must be a positive integer.', 1;

    -- 2. Retrieve course-specific questions and answer options
    SELECT q.Aid AS QuestionId, q.SubProcessID AS CourseVId,
           q.[Description] AS Question, q.TypeId,
           q.Option1, q.Option2, q.Option3, q.Option4,
           CASE
               WHEN a.SelectedCount=1 AND a.SelectedFlag=1
               THEN a.OptionNumber
               ELSE NULL
           END AS CorrectOption
    FROM dbo.TBL_Question_Ans_Master AS q
    INNER JOIN dbo.TBL_LMS_MenuLists_Master AS c
        ON c.VId=q.SubProcessID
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

    -- 3. Identify the correct answer without selecting ambiguous answers
    CROSS APPLY
    (
        SELECT COUNT(*) AS SelectedCount,
               MAX(v.OptionNumber) AS OptionNumber,
               MAX(v.AnswerFlag) AS SelectedFlag
        FROM (VALUES
            (1,q.Ans1),
            (2,q.Ans2),
            (3,q.Ans3),
            (4,q.Ans4)
        ) AS v(OptionNumber,AnswerFlag)
        WHERE v.AnswerFlag<>0
    ) AS a
    WHERE q.SubProcessID=@CourseVId AND q.Active=1
      AND c.[Path] IS NOT NULL AND c.VFlag=1 AND c.OrderId<>0
      AND c.Active<>0
      AND (s.VId IS NULL OR s.Active<>0)
      AND (h.ModuleVId IS NULL OR m.Active<>0)
    ORDER BY q.Aid;
END;