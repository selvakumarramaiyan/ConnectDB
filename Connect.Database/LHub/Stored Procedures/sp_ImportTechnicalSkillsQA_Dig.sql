/*
    Created By    : Sathish Kumar
    Created Date  : 2026-12-30
    Procedure     : LHub.sp_ImportTechnicalSkillsQA_Dig

    Description   :
        Imports multiple questions and answers from a validated Excel
        workbook for a selected Technical Skills course in the CONNECT
        LearnHub Add Q&A screen.

    Result Sets   :
        1. Import result containing inserted question count or validation code

    @CourseVId       : Selected course VId
    @Rows            : JSON array containing Excel question and answer data
    @ReplaceExisting : 0 = Prevent replacement, 1 = Replace existing questions

    Result Codes:
        Positive value = Number of questions inserted
         0 = Active course not found
        -1 = Existing questions found
        -2 = Invalid question data
        -3 = No option chosen
        -4 = Multiple correct answers selected
        -5 = Invalid question type
        -6 = Selected answer option is empty
        -7 = Invalid answer indicator
        -8 = Invalid two-option question

    Notes:
        - Excel workbook validation is handled by the API service.
        - OPENJSON is used for bulk question processing.
        - CourseVId corresponds to SubProcessID in TBL_Question_Ans_Master.
        - Only active video courses are eligible for question uploads.
        - TypeId 1 supports Yes/No and True/False questions.
        - TypeId 2 and 3 support option-based questions.
        - Exactly one correct answer is mandatory.
        - Existing questions are deactivated only after confirmation.
        - Existing employee assessment records are not modified.
        - All database modifications are performed within a transaction.
        - Requires database compatibility level 130 or above.

    EXEC LHub.sp_ImportTechnicalSkillsQA_Dig
        @CourseVId = 7,
        @Rows = N'[
            {
                "Question":"A week contains seven days.",
                "TypeId":1,
                "Option1":"True",
                "Option2":"False",
                "Option3":null,
                "Option4":null,
                "Ans1":1,
                "Ans2":0,
                "Ans3":0,
                "Ans4":0
            }
        ]',
        @ReplaceExisting = 0;

    Modified By    :
    Modified Date  :
    Modification   :
*/
CREATE PROCEDURE [LHub].[sp_ImportTechnicalSkillsQA_Dig]
    @CourseVId int,
    @Rows nvarchar(max),
    @ReplaceExisting bit = 0
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @ProcessId int,
            @ProcessName nvarchar(500),
            @CourseName nvarchar(500),
            @InsertedCount int;

    -- 1. Validate course ID
    IF ISNULL(@CourseVId,0)<1
        THROW 51001, 'Course ID must be a positive integer.', 1;

    -- 2. Validate JSON input
    IF ISNULL(ISJSON(@Rows),0)<>1
       OR LEFT(LTRIM(REPLACE(REPLACE(REPLACE(
           @Rows,NCHAR(9),N' '),NCHAR(10),N' '),NCHAR(13),N' ')),1)<>N'['
    BEGIN
        SELECT -2 AS Result;
        RETURN;
    END;

    IF NOT EXISTS (SELECT 1 FROM OPENJSON(@Rows))
       OR EXISTS (SELECT 1 FROM OPENJSON(@Rows) WHERE [type]<>5)
    BEGIN
        SELECT -2 AS Result;
        RETURN;
    END;

    -- 3. Prepare temporary question data for bulk processing
    CREATE TABLE #Questions
    (
        Question nvarchar(max) NULL,
        TypeId int NULL,
        Option1 nvarchar(max) NULL,
        Option2 nvarchar(max) NULL,
        Option3 nvarchar(max) NULL,
        Option4 nvarchar(max) NULL,
        Ans1 nvarchar(max) NULL,
        Ans2 nvarchar(max) NULL,
        Ans3 nvarchar(max) NULL,
        Ans4 nvarchar(max) NULL
    );

    INSERT INTO #Questions
    (
        Question, TypeId, Option1, Option2, Option3, Option4,
        Ans1, Ans2, Ans3, Ans4
    )
    SELECT NULLIF(TRIM(j.Question),N''),
           TRY_CONVERT(int,NULLIF(TRIM(j.TypeId),N'')),
           NULLIF(TRIM(j.Option1),N''),
           NULLIF(TRIM(j.Option2),N''),
           NULLIF(TRIM(j.Option3),N''),
           NULLIF(TRIM(j.Option4),N''),
           ISNULL(NULLIF(TRIM(j.Ans1),N''),N'0'),
           ISNULL(NULLIF(TRIM(j.Ans2),N''),N'0'),
           ISNULL(NULLIF(TRIM(j.Ans3),N''),N'0'),
           ISNULL(NULLIF(TRIM(j.Ans4),N''),N'0')
    FROM OPENJSON(@Rows)
    WITH
    (
        Question nvarchar(max) '$.Question',
        TypeId nvarchar(max) '$.TypeId',
        Option1 nvarchar(max) '$.Option1',
        Option2 nvarchar(max) '$.Option2',
        Option3 nvarchar(max) '$.Option3',
        Option4 nvarchar(max) '$.Option4',
        Ans1 nvarchar(max) '$.Ans1',
        Ans2 nvarchar(max) '$.Ans2',
        Ans3 nvarchar(max) '$.Ans3',
        Ans4 nvarchar(max) '$.Ans4'
    ) AS j;

    -- 4. Validate question and option lengths
    IF EXISTS
    (
        SELECT 1
        FROM #Questions
        WHERE Question IS NULL
           OR DATALENGTH(Option1)>1000
           OR DATALENGTH(Option2)>1000
           OR DATALENGTH(Option3)>1000
           OR DATALENGTH(Option4)>1000
    )
    BEGIN
        SELECT -2 AS Result;
        RETURN;
    END;

    -- 5. Validate supported question types
    IF EXISTS
    (
        SELECT 1
        FROM #Questions
        WHERE TypeId IS NULL OR TypeId NOT IN (1,2,3)
    )
    BEGIN
        SELECT -5 AS Result;
        RETURN;
    END;

    -- 6. Validate answer indicators
    IF EXISTS
    (
        SELECT 1
        FROM #Questions
        WHERE Ans1 NOT IN (N'0',N'1')
           OR Ans2 NOT IN (N'0',N'1')
           OR Ans3 NOT IN (N'0',N'1')
           OR Ans4 NOT IN (N'0',N'1')
    )
    BEGIN
        SELECT -7 AS Result;
        RETURN;
    END;

    -- 7. Reject questions without a selected answer
    IF EXISTS
    (
        SELECT 1
        FROM #Questions
        WHERE Ans1=N'0' AND Ans2=N'0'
          AND Ans3=N'0' AND Ans4=N'0'
    )
    BEGIN
        SELECT -3 AS Result;
        RETURN;
    END;

    -- 8. Reject questions with multiple correct answers
    IF EXISTS
    (
        SELECT 1
        FROM #Questions
        WHERE CONVERT(int,Ans1)+CONVERT(int,Ans2)
             +CONVERT(int,Ans3)+CONVERT(int,Ans4)>1
    )
    BEGIN
        SELECT -4 AS Result;
        RETURN;
    END;

    -- 9. Ensure the selected answer contains an option value
    IF EXISTS
    (
        SELECT 1
        FROM #Questions
        WHERE (Ans1=N'1' AND Option1 IS NULL)
           OR (Ans2=N'1' AND Option2 IS NULL)
           OR (Ans3=N'1' AND Option3 IS NULL)
           OR (Ans4=N'1' AND Option4 IS NULL)
    )
    BEGIN
        SELECT -6 AS Result;
        RETURN;
    END;

    -- 10. Validate minimum answer options
    IF EXISTS
    (
        SELECT 1
        FROM #Questions
        WHERE Option1 IS NULL OR Option2 IS NULL
    )
    BEGIN
        SELECT -2 AS Result;
        RETURN;
    END;

    -- 11. Validate Yes/No and True/False questions
    IF EXISTS
    (
        SELECT 1
        FROM #Questions
        WHERE TypeId=1
          AND
          (
              Option3 IS NOT NULL OR Option4 IS NOT NULL
              OR Ans3=N'1' OR Ans4=N'1'
              OR NOT
              (
                  (UPPER(Option1)=N'TRUE' AND UPPER(Option2)=N'FALSE')
                  OR (UPPER(Option1)=N'YES' AND UPPER(Option2)=N'NO')
                  OR (Option1=N'1' AND Option2=N'0')
              )
          )
    )
    BEGIN
        SELECT -8 AS Result;
        RETURN;
    END;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- 12. Validate selected course and retrieve hierarchy details
        SELECT @ProcessId=p.VId,
               @ProcessName=p.Training,
               @CourseName=c.Training
        FROM dbo.TBL_LMS_MenuLists_Master AS c WITH (UPDLOCK,HOLDLOCK)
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
        WHERE c.VId=@CourseVId AND c.VFlag=1
          AND c.[Path] IS NOT NULL AND c.OrderId<>0
          AND c.Active<>0
          AND (s.VId IS NULL OR s.Active<>0)
          AND (h.ModuleVId IS NULL OR m.Active<>0);

        IF @ProcessId IS NULL
        BEGIN
            ROLLBACK TRANSACTION;
            SELECT 0 AS Result;
            RETURN;
        END;

        -- 13. Check existing questions for the selected course
        IF EXISTS
        (
            SELECT 1
            FROM dbo.TBL_Question_Ans_Master WITH (UPDLOCK,HOLDLOCK)
            WHERE SubProcessID=@CourseVId AND Active=1
        )
        BEGIN
            IF ISNULL(@ReplaceExisting,0)=0
            BEGIN
                ROLLBACK TRANSACTION;
                SELECT -1 AS Result;
                RETURN;
            END;

            -- Soft delete existing questions after confirmation
            UPDATE dbo.TBL_Question_Ans_Master
            SET Active=0
            WHERE SubProcessID=@CourseVId AND Active=1;
        END;

        -- 14. Bulk insert questions and answer indicators
        INSERT INTO dbo.TBL_Question_Ans_Master
        (
            ProcessName, ProcessId, SubprocessName, SubProcessID,
            [Description], TypeId, Option1, Option2, Option3, Option4,
            Ans1, Ans2, Ans3, Ans4, Active
        )
        SELECT @ProcessName, @ProcessId, @CourseName, @CourseVId,
               Question, TypeId, Option1, Option2, Option3, Option4,
               CONVERT(int,Ans1), CONVERT(int,Ans2),
               CONVERT(int,Ans3), CONVERT(int,Ans4), 1
        FROM #Questions;

        SET @InsertedCount=@@ROWCOUNT;

        COMMIT TRANSACTION;

        -- 15. Return successful upload count
        SELECT @InsertedCount AS Result;
    END TRY
    BEGIN CATCH
        IF XACT_STATE()<>0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;