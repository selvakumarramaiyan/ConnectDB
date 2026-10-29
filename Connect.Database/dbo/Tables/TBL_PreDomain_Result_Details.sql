CREATE TABLE [dbo].[TBL_PreDomain_Result_Details] (
    [RId]            INT            IDENTITY (1, 1) NOT NULL,
    [UserID]         INT            NULL,
    [Process]        INT            NULL,
    [ProcessName]    NVARCHAR (500) NULL,
    [Subprocess]     INT            NULL,
    [SubprocessName] NVARCHAR (500) NULL,
    [Mark]           REAL           NULL,
    [Total]          REAL           NULL,
    [Attempt]        INT            NULL,
    [Status]         NVARCHAR (50)  NULL,
    [EmpId]          NVARCHAR (50)  NULL,
    [Empname]        NVARCHAR (500) NULL,
    [CreatedDate]    DATETIME       NULL,
    [VideoTimeSpend] TIME (5)       NULL,
    [TestTimeSpend]  TIME (5)       NULL,
    [TotalTimeSpend] TIME (5)       NULL,
    [PathHide]       INT            CONSTRAINT [DF_PreDomainResult_PathHide] DEFAULT ((1)) NULL,
    [Active]         INT            NULL,
    CONSTRAINT [PK_TBL_PreDomain_Result_Details] PRIMARY KEY CLUSTERED ([RId] ASC)
);


GO
CREATE TRIGGER TRG_PreDomain_Result_Details_Clone
ON [dbo].[TBL_PreDomain_Result_Details]
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Handle INSERT: Insert new records into the clone table
    INSERT INTO [dbo].[TBL_PreDomain_Result_Details_Clone]
    (
        [RId], [UserID], [Process], [ProcessName], [Subprocess], [SubprocessName],
        [Mark], [Total], [Attempt], [Status], [EmpId], [Empname],
        [CreatedDate], [VideoTimeSpend], [TestTimeSpend], [TotalTimeSpend], 
        [PathHide], [Active]
    )
    SELECT 
        [RId], [UserID], [Process], [ProcessName], [Subprocess], [SubprocessName],
        [Mark], [Total], [Attempt], [Status], [EmpId], [Empname],
        [CreatedDate], [VideoTimeSpend], [TestTimeSpend], [TotalTimeSpend], 
        [PathHide], [Active]
    FROM inserted
    WHERE NOT EXISTS (
        SELECT 1 FROM [dbo].[TBL_PreDomain_Result_Details_Clone] c WHERE c.RId = inserted.RId
    );

    -- Handle UPDATE: Update the corresponding row in the clone table
    UPDATE c
    SET 
        c.[UserID] = i.[UserID], 
        c.[Process] = i.[Process], 
        c.[ProcessName] = i.[ProcessName], 
        c.[Subprocess] = i.[Subprocess], 
        c.[SubprocessName] = i.[SubprocessName],
        c.[Mark] = i.[Mark], 
        c.[Total] = i.[Total], 
        c.[Attempt] = i.[Attempt], 
        c.[Status] = i.[Status], 
        c.[EmpId] = i.[EmpId], 
        c.[Empname] = i.[Empname],
        c.[CreatedDate] = i.[CreatedDate], 
        c.[VideoTimeSpend] = i.[VideoTimeSpend], 
        c.[TestTimeSpend] = i.[TestTimeSpend], 
        c.[TotalTimeSpend] = i.[TotalTimeSpend], 
        c.[PathHide] = i.[PathHide], 
        c.[Active] = i.[Active]
    FROM [dbo].[TBL_PreDomain_Result_Details_Clone] c
    INNER JOIN inserted i ON c.RId = i.RId;

END;