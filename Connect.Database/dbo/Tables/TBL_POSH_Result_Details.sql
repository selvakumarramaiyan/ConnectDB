CREATE TABLE [dbo].[TBL_POSH_Result_Details] (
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
    [Result]         NVARCHAR (20)  NULL,
    [Reason]         NVARCHAR (300) NULL,
    [Attempt]        INT            NULL,
    [CreatedDate]    DATETIME       NULL,
    [CourseTaken]    INT            NULL,
    [PathHide]       INT            CONSTRAINT [DF_POSHResult_PathHide] DEFAULT ((1)) NULL,
    [Active]         INT            NULL,
    CONSTRAINT [PK_TBL_POSH_Result_Details] PRIMARY KEY CLUSTERED ([RId] ASC)
);

