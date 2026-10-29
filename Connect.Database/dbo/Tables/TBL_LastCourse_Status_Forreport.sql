CREATE TABLE [dbo].[TBL_LastCourse_Status_Forreport] (
    [UId]           INT            IDENTITY (1, 1) NOT NULL,
    [UserId]        INT            NULL,
    [VId]           INT            NULL,
    [EmpId]         NVARCHAR (50)  NULL,
    [EmpName]       NVARCHAR (400) NULL,
    [Department]    NVARCHAR (200) NULL,
    [Module]        NVARCHAR (200) NULL,
    [LastCourse]    NVARCHAR (200) NULL,
    [AssignedDate]  DATE           NULL,
    [CompletedDate] DATE           NULL,
    [Active]        INT            NULL,
    PRIMARY KEY CLUSTERED ([UId] ASC)
);

