CREATE TABLE [BenRec].[Tbl_State_Master] (
    [StateId] INT           IDENTITY (1, 1) NOT NULL,
    [State]   NVARCHAR (50) NULL,
    [Active]  INT           NULL,
    CONSTRAINT [PK_STATE] PRIMARY KEY CLUSTERED ([StateId] ASC)
);

