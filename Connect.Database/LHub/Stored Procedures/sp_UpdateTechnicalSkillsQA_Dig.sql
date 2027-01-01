/*
    Created By    : Sathish Kumar
    Created Date  : 2026-12-30
    Procedure     : LHub.sp_UpdateTechnicalSkillsQA_Dig

    Description   :
        Updates an individual question, answer options and correct answer
        for a selected Technical Skills course in the CONNECT LearnHub
        View and Update Q&A screen.

    Result Sets   :
        1. Update result containing success or validation code

    @CourseVId    : Selected course VId
    @QuestionId   : Selected question Aid
    @Question     : Question description
    @TypeId       : Question type
    @Option1      : First answer option
    @Option2      : Second answer option
    @Option3      : Third answer option, optional
    @Option4      : Fourth answer option, optional
    @Ans1         : First answer selection indicator
    @Ans2         : Second answer selection indicator
    @Ans3         : Third answer selection indicator
    @Ans4         : Fourth answer selection indicator

    Result Codes:
         1 = Question updated successfully
         0 = Active course or question not found
        -2 = Invalid question data
        -3 = No option chosen
        -4 = Multiple correct answers selected
        -5 = Invalid question type
        -6 = Selected answer option is empty
        -7 = Invalid answer indicator
        -8 = Invalid two-option question

    Notes:
        - CourseVId corresponds to SubProcessID in TBL_Question_Ans_Master.
        - QuestionId corresponds to Aid in TBL_Question_Ans_Master.
        - Only active questions under active video courses can be updated.
        - TypeId 1 supports Yes/No and True/False questions.
        - TypeId 2 and 3 support option-based questions.
        - Exactly one correct answer is mandatory.
        - All answer indicators are updated together.
        - Questions associated with other courses remain unchanged.
        - Existing employee assessment records are not modified.
        - Database modifications are performed within a transaction.

    EXEC LHub.sp_UpdateTechnicalSkillsQA_Dig
        @CourseVId = 7,
        @QuestionId = 101,
        @Question = N'A week contains seven days.',
        @TypeId = 1,
        @Option1 = N'True',
        @Option2 = N'False',
        @Option3 = NULL,
        @Option4 = NULL,
        @Ans1 = 1,
        @Ans2 = 0,
        @Ans3 = 0,
        @Ans4 = 0;

    Modified By    :
    Modified Date  :
    Modification   :
*/
CREATE PROCEDURE [LHub].[sp_UpdateTechnicalSkillsQA_Dig]
    @CourseVId int,
    @QuestionId int,
    @Question nvarchar(max),
    @TypeId int,
    @Option1 nvarchar(max),
    @Option2 nvarchar(max),
    @Option3 nvarchar(max) = NULL,
    @Option4 nvarchar(max) = NULL,
    @Ans1 int = 0,
    @Ans2 int = 0,
    @Ans3 int = 0,
    @Ans4 int = 0
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @UpdatedCount int;

    -- 1. Validate course and question IDs
    IF ISNULL(@CourseVId,0)<1
        THROW 51001, 'Course ID must be a positive integer.', 1;

    IF ISNULL(@QuestionId,0)<1
        THROW 51002, 'Question ID must be a positive integer.', 1;

    -- 2. Normalize question and answer options
    SET @Question=NULLIF(TRIM(@Question),N'');
    SET @Option1=NULLIF(TRIM(@Option1),N'');
    SET @Option2=NULLIF(TRIM(@Option2),N'');
    SET @Option3=NULLIF(TRIM(@Option3),N'');
    SET @Option4=NULLIF(TRIM(@Option4),N'');

    SET @Ans1=ISNULL(@Ans1,0);
    SET @Ans2=ISNULL(@Ans2,0);
    SET @Ans3=ISNULL(@Ans3,0);
    SET @Ans4=ISNULL(@Ans4,0);

    -- 3. Validate question and option lengths
    IF @Question IS NULL
       OR DATALENGTH(@Option1)>1000
       OR DATALENGTH(@Option2)>1000
       OR DATALENGTH(@Option3)>1000
       OR DATALENGTH(@Option4)>1000
    BEGIN
        SELECT -2 AS Result;
        RETURN;
    END;

    -- 4. Validate supported question types
    IF @TypeId IS NULL OR @TypeId NOT IN (1,2,3)
    BEGIN
        SELECT -5 AS Result;
        RETURN;
    END;

    -- 5. Validate answer indicators
    IF @Ans1 NOT IN (0,1) OR @Ans2 NOT IN (0,1)
       OR @Ans3 NOT IN (0,1) OR @Ans4 NOT IN (0,1)
    BEGIN
        SELECT -7 AS Result;
        RETURN;
    END;

    -- 6. Reject questions without a selected answer
    IF @Ans1+@Ans2+@Ans3+@Ans4=0
    BEGIN
        SELECT -3 AS Result;
        RETURN;
    END;

    -- 7. Reject multiple correct answers
    IF @Ans1+@Ans2+@Ans3+@Ans4>1
    BEGIN
        SELECT -4 AS Result;
        RETURN;
    END;

    -- 8. Ensure the selected answer contains an option value
    IF (@Ans1=1 AND @Option1 IS NULL)
       OR (@Ans2=1 AND @Option2 IS NULL)
       OR (@Ans3=1 AND @Option3 IS NULL)
       OR (@Ans4=1 AND @Option4 IS NULL)
    BEGIN
        SELECT -6 AS Result;
        RETURN;
    END;

    -- 9. Validate minimum answer options
    IF @Option1 IS NULL OR @Option2 IS NULL
    BEGIN
        SELECT -2 AS Result;
        RETURN;
    END;

    -- 10. Validate Yes/No and True/False questions
    IF @TypeId=1
       AND
       (
           @Option3 IS NOT NULL OR @Option4 IS NOT NULL
           OR @Ans3=1 OR @Ans4=1
           OR NOT
           (
               (UPPER(@Option1)=N'TRUE' AND UPPER(@Option2)=N'FALSE')
               OR (UPPER(@Option1)=N'YES' AND UPPER(@Option2)=N'NO')
               OR (@Option1=N'1' AND @Option2=N'0')
           )
       )
    BEGIN
        SELECT -8 AS Result;
        RETURN;
    END;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- 11. Update the selected question under an eligible course
        UPDATE q
        SET q.[Description]=@Question,
            q.TypeId=@TypeId,
            q.Option1=@Option1,
            q.Option2=@Option2,
            q.Option3=@Option3,
            q.Option4=@Option4,
            q.Ans1=@Ans1,
            q.Ans2=@Ans2,
            q.Ans3=@Ans3,
            q.Ans4=@Ans4
        FROM dbo.TBL_Question_Ans_Master AS q
        INNER JOIN dbo.TBL_LMS_MenuLists_Master AS c WITH (UPDLOCK,HOLDLOCK)
            ON c.VId=q.SubProcessID
        INNER JOIN dbo.TBL_LMS_MenuLists_Master AS p WITH (HOLDLOCK)
            ON p.VId=c.ProcessTraining AND p.Active<>0
        LEFT JOIN dbo.TBL_LMS_MenuLists_Master AS s WITH (HOLDLOCK)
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
        LEFT JOIN dbo.TBL_LMS_MenuLists_Master AS m WITH (HOLDLOCK)
            ON m.VId=h.ModuleVId
        WHERE q.Aid=@QuestionId
          AND q.SubProcessID=@CourseVId
          AND q.Active=1
          AND c.VFlag=1 AND c.[Path] IS NOT NULL
          AND c.OrderId<>0 AND c.Active<>0
          AND (s.VId IS NULL OR s.Active<>0)
          AND (h.ModuleVId IS NULL OR m.Active<>0);

        SET @UpdatedCount=@@ROWCOUNT;

        -- 12. Return failure when no eligible question exists
        IF @UpdatedCount=0
        BEGIN
            ROLLBACK TRANSACTION;
            SELECT 0 AS Result;
            RETURN;
        END;

        COMMIT TRANSACTION;

        -- 13. Return successful update result
        SELECT 1 AS Result;
    END TRY
    BEGIN CATCH
        IF XACT_STATE()<>0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;