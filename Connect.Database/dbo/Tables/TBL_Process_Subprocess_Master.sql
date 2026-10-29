CREATE TABLE [dbo].[TBL_Process_Subprocess_Master] (
    [PSID]       INT            IDENTITY (1, 1) NOT NULL,
    [Process]    NVARCHAR (200) NULL,
    [Subprocess] NVARCHAR (200) NULL,
    [Active]     BIT            NULL,
    CONSTRAINT [PK_TBL_Process_Subprocess_Master] PRIMARY KEY CLUSTERED ([PSID] ASC)
);

