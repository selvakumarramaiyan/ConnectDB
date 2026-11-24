CREATE TABLE [Conn].[TBL_CLIENT_COMPILED] (
    [CompiledID]             INT             IDENTITY (1, 1) NOT NULL,
    [ClientID]               INT             NULL,
    [PSID]                   INT             NULL,
    [Process]                VARCHAR (MAX)   NULL,
    [Sub_Process]            VARCHAR (MAX)   NULL,
    [ParentID]               INT             NULL,
    [Active]                 INT             NULL,
    [Process_Createdby]      INT             NULL,
    [Process_Createddate]    DATETIME        NULL,
    [Process_Updatedby]      INT             NULL,
    [Process_updateddate]    DATETIME        NULL,
    [Subprocess_Createdby]   INT             NULL,
    [Subprocess_Createddate] DATETIME        NULL,
    [Subprocess_Updatedby]   INT             NULL,
    [Subprocess_Updateddate] DATETIME        NULL,
    [Std_Time]               VARCHAR (MAX)   NULL,
    [Eff_Date]               DATETIME        NULL,
    [IsStdTime]              INT             NULL,
    [IsGoverance]            INT             NULL,
    [BulkTime]               INT             NULL,
    [ContactName]            NVARCHAR (500)  NULL,
    [FTE]                    DECIMAL (18, 2) NULL,
    [PA]                     NVARCHAR (50)   NULL,
    [TermDate]               DATETIME        NULL,
    CONSTRAINT [PK_TBL_CLIENT_COMPILED] PRIMARY KEY CLUSTERED ([CompiledID] ASC)
);




GO
CREATE NONCLUSTERED INDEX [IX_CLIENT_COMPILED_PARENT_ACTIVE]
    ON [Conn].[TBL_CLIENT_COMPILED]([ParentID] ASC, [Active] ASC)
    INCLUDE([CompiledID], [Sub_Process]);


GO
CREATE NONCLUSTERED INDEX [IX_COMPILED_CompiledID]
    ON [Conn].[TBL_CLIENT_COMPILED]([CompiledID] ASC);


GO
CREATE NONCLUSTERED INDEX [IX_CLIENT_COMPILED_CLIENT_ACTIVE]
    ON [Conn].[TBL_CLIENT_COMPILED]([ClientID] ASC, [Active] ASC)
    INCLUDE([PSID], [Process]);

