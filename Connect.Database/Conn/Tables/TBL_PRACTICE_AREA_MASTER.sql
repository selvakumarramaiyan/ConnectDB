CREATE TABLE [Conn].[TBL_PRACTICE_AREA_MASTER] (
    [PrId]         INT            IDENTITY (1, 1) NOT NULL,
    [Practice]     NVARCHAR (500) NULL,
    [Active]       INT            NULL,
    [CreatedOn]    DATETIME       CONSTRAINT [DF_TBL_PRACTICE_AREA_MASTER_CreatedOn] DEFAULT (getdate()) NULL,
    [CreatedById]  INT            NULL,
    [ModifiedOn]   DATETIME       NULL,
    [ModifiedById] INT            NULL,
    CONSTRAINT [PK_TBL_PRACTICE_AREA_MASTER] PRIMARY KEY CLUSTERED ([PrId] ASC)
);

