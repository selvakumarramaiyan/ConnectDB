CREATE TABLE [Conn].[TBL_Reporting_Manager_Master] (
    [UID]               INT IDENTITY (1, 1) NOT NULL,
    [UserID]            INT NULL,
    [Reporting_manager] INT NULL,
    [Active]            INT NULL,
    CONSTRAINT [PK_TBL_Reporting_Manager_Master] PRIMARY KEY CLUSTERED ([UID] ASC)
);

