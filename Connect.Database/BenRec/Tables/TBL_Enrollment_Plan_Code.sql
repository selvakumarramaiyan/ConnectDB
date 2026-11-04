CREATE TABLE [BenRec].[TBL_Enrollment_Plan_Code] (
    [EPCodeId]           INT           IDENTITY (1, 1) NOT NULL,
    [EnrollmentPlanCode] VARCHAR (500) NULL,
    [Active]             INT           NULL,
    PRIMARY KEY CLUSTERED ([EPCodeId] ASC)
);

