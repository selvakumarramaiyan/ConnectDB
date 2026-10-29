CREATE TABLE [dbo].[TBL_Security_Ques_Ans_Master] (
    [QId]            INT            IDENTITY (1, 1) NOT NULL,
    [DepartmentId]   INT            NULL,
    [DepartmentName] NVARCHAR (200) NULL,
    [CourseId]       INT            NULL,
    [CourseName]     NVARCHAR (200) NULL,
    [ImagePath]      NVARCHAR (300) NULL,
    [Question]       NVARCHAR (MAX) NULL,
    [TypeId]         INT            NULL,
    [Option1]        NVARCHAR (500) NULL,
    [Option2]        NVARCHAR (500) NULL,
    [Option3]        NVARCHAR (500) NULL,
    [Option4]        NVARCHAR (500) NULL,
    [Ans1]           INT            NULL,
    [Ans2]           INT            NULL,
    [Ans3]           INT            NULL,
    [Ans4]           INT            NULL,
    [Active]         INT            NULL,
    CONSTRAINT [PK_TBL_Security_Ques_Ans_Master] PRIMARY KEY CLUSTERED ([QId] ASC)
);

