CREATE TABLE [dbo].[TBL_POSH_Ques_Ans_Users] (
    [QId]            INT            IDENTITY (1, 1) NOT NULL,
    [QIdMaster]      INT            NULL,
    [UserId]         INT            NULL,
    [DepartmentId]   INT            NULL,
    [DepartmentName] NVARCHAR (200) NULL,
    [CourseId]       INT            NULL,
    [CourseName]     NVARCHAR (200) NULL,
    [Question]       NVARCHAR (MAX) NULL,
    [TypeId]         INT            NULL,
    [Option1]        NVARCHAR (500) NULL,
    [Option2]        NVARCHAR (500) NULL,
    [Option3]        NVARCHAR (500) NULL,
    [Ans1]           INT            NULL,
    [Ans2]           INT            NULL,
    [Ans3]           INT            NULL,
    [EmpAns1]        INT            NULL,
    [EmpAns2]        INT            NULL,
    [EmpAns3]        INT            NULL,
    [Active]         INT            NULL,
    CONSTRAINT [PK_TBL_POSH_Ques_Ans_Users] PRIMARY KEY CLUSTERED ([QId] ASC)
);

