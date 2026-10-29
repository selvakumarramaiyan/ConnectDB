CREATE PROCEDURE dbo.usp_CAPALog_Insert        
(        
    @IssueType VARCHAR(20),        
        
    @ErrorCategory NVARCHAR(200),        
    @ErrorSubCategory NVARCHAR(200),        
        
    @NoOfErrors INT,        
        
    @ClientId INT,        
    @ClientName NVARCHAR(250),        
        
    @ProcessId INT = NULL,
	@ProcessName NVARCHAR(250) = NULL,
	@SubProcessId INT = NULL,
	@SubProcessName NVARCHAR(250) = NULL,
	@ActivityId INT = NULL,
	@ActivityName NVARCHAR(250) = NULL,
	@TaskType NVARCHAR(250) = NULL,  
        
	@ReferenceID BIGINT = NULL,    
    
    @IssueDate DATE,        
        
    @IssueDescription NVARCHAR(MAX) = NULL,    
	@RootCause NVARCHAR(MAX) = NULL,  
    @CorrectiveAction NVARCHAR(MAX) = NULL,        
    @PreventiveAction NVARCHAR(MAX) = NULL,        
    @Comments NVARCHAR(MAX) = NULL,        
        
    @Criticality VARCHAR(20),        
    @FrequencyOfIssue NVARCHAR(100) = NULL,        
        
    @ReportedBy NVARCHAR(200),        
        
    @ProcessorId INT,        
    @ProcessorName NVARCHAR(250) = NULL,        
        
    @IssueCorrectedDate DATE = NULL,        
    @EmployeesAffected INT = NULL,        
        
    @Status VARCHAR(30),        
        
    @CreatedBy INT = NULL,        
    @CreatedByName NVARCHAR(200) = NULL,        
        
    @NewCAPAId BIGINT OUTPUT        
)        
AS        
BEGIN        
    SET NOCOUNT ON;        
        
    INSERT INTO dbo.TBL_CAPA_LOG        
    (        
        IssueType,        
        
        ErrorCategory,        
        ErrorSubCategory,        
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

		ReferenceID,    
    
        IssueDate,        
        
        IssueDescription,    
		RootCause,  
        CorrectiveAction,        
        PreventiveAction,        
        Comments,        
        
        Criticality,        
        FrequencyOfIssue,        
        
        ReportedBy,        
        
        ProcessorId,        
        ProcessorName,        
        
        IssueCorrectedDate,        
        EmployeesAffected,        
        
        [Status],        
        
        CreatedBy,        
        CreatedByName,        
        CreatedDate,        
        
        Active        
    )        
    VALUES        
    (        
        @IssueType,        
        
        @ErrorCategory,        
        @ErrorSubCategory,        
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
  @ReferenceID,    
    
        @IssueDate,        
        
        @IssueDescription,    
  @RootCause,  
        @CorrectiveAction,        
        @PreventiveAction,        
        @Comments,        
        
        @Criticality,        
        @FrequencyOfIssue,        
        
        @ReportedBy,        
        
        @ProcessorId,        
        @ProcessorName,        
        
        @IssueCorrectedDate,        
        @EmployeesAffected,        
        
        @Status,        
        
        @CreatedBy,        
        @CreatedByName,        
        GETDATE(),        
        
        1        
    );        
        
    SET @NewCAPAId = SCOPE_IDENTITY();        
END;