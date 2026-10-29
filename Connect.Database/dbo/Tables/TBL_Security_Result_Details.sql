CREATE TABLE [dbo].[TBL_Security_Result_Details] (
    [RId]            INT            IDENTITY (1, 1) NOT NULL,
    [UserId]         INT            NULL,
    [EmpId]          NVARCHAR (50)  NULL,
    [Empname]        NVARCHAR (500) NULL,
    [DepartmentId]   INT            NULL,
    [DepartmentName] NVARCHAR (500) NULL,
    [CourseId]       INT            NULL,
    [CourseName]     NVARCHAR (500) NULL,
    [Mark]           REAL           NULL,
    [Total]          REAL           NULL,
    [Attempt]        INT            NULL,
    [Status]         NVARCHAR (50)  NULL,
    [CompletedDate]  DATETIME       NULL,
    [CourseTaken]    INT            NULL,
    [PathHide]       INT            CONSTRAINT [DF_SecurityResult_PathHide] DEFAULT ((1)) NULL,
    [Active]         INT            NULL,
    CONSTRAINT [PK_TBL_Security_Result_Details] PRIMARY KEY CLUSTERED ([RId] ASC)
);

