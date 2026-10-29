
CREATE PROCEDURE dbo.usp_CAPALog_Insert_Automatic
    @IssueType VARCHAR(20),
    @NoOfErrors INT,
    @ClientId INT,
    @ClientName NVARCHAR(250),

    @ProcessId INT = NULL,
    @ProcessName NVARCHAR(250) = NULL,
    @SubProcessId INT = NULL,
    @SubProcessName NVARCHAR(250) = NULL,
    @ActivityId INT = NULL,
    @ActivityName NVARCHAR(250) = NULL,

    @IssueDate DATE,
    @IssueDescription NVARCHAR(MAX),
    @ReportedBy NVARCHAR(200),
    @ProcessorId INT,
    @ProcessorName NVARCHAR(250),
    @Status VARCHAR(30),
    @ReferenceID BIGINT,
    @CreatedBy INT = NULL,
    @CreatedByName NVARCHAR(200) = NULL,
    @TaskType NVARCHAR(250) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    -- SPLI Client
    IF @ClientId = 6
    BEGIN
        SET @ProcessId = NULL;
        SET @ProcessName = NULL;
        SET @SubProcessId = NULL;
        SET @SubProcessName = NULL;
        SET @ActivityId = NULL;
        SET @ActivityName = NULL;
    END
    ELSE
    BEGIN
        -- Task Type is applicable only for SPLI
        SET @TaskType = NULL;
    END;

    INSERT INTO dbo.TBL_CAPA_LOG
    (
        IssueType,
        NoOfErrors,
        ClientId,
        ClientName,
        ProcessId,
        ProcessName,
        SubProcessId,
        SubProcessName,
        ActivityId,
        ActivityName,
        TaskType,
        IssueDate,
        IssueDescription,
        ReportedBy,
        ProcessorId,
        ProcessorName,
        Status,
        ReferenceID,
        CreatedBy,
        CreatedByName,
        CreatedDate,
        Active
    )
    VALUES
    (
        @IssueType,
        @NoOfErrors,
        @ClientId,
        @ClientName,
        @ProcessId,
        @ProcessName,
        @SubProcessId,
        @SubProcessName,
        @ActivityId,
        @ActivityName,
        @TaskType,
        @IssueDate,
        @IssueDescription,
        @ReportedBy,
        @ProcessorId,
        @ProcessorName,
        @Status,
        @ReferenceID,
        @CreatedBy,
        @CreatedByName,
        GETDATE(),
        1
    );

    SELECT CAST(SCOPE_IDENTITY() AS BIGINT) AS CAPAID;
END;