CREATE TABLE [dbo].[TBL_USER_LMS_ASSIGN] (
    [AId]         INT      IDENTITY (1, 1) NOT NULL,
    [UserID]      INT      NULL,
    [ProcesssID]  INT      NULL,
    [CreatedBy]   INT      NULL,
    [Createddate] DATETIME NULL,
    [Active]      INT      NULL,
    CONSTRAINT [PK_TBL_USER_LMS_ASSIGN] PRIMARY KEY CLUSTERED ([AId] ASC)
);

