CREATE PROCEDURE dbo.usp_CAPALog_Update      
(      
    @CAPAId BIGINT,      
      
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
      
    @ModifiedBy INT = NULL,      
    @ModifiedByName NVARCHAR(200) = NULL      
)      
AS      
BEGIN      
    SET NOCOUNT OFF;      
      
    UPDATE dbo.TBL_CAPA_LOG      
    SET      
        IssueType = @IssueType,      
      
        ErrorCategory = @ErrorCategory,      
        ErrorSubCategory = @ErrorSubCategory,      
      
        NoOfErrors = @NoOfErrors,      
      
        ClientId = @ClientId,      
        ClientName = @ClientName,      
      
        ProcessId = @ProcessId,      
        ProcessName = @ProcessName,      
      
        SubProcessId = @SubProcessId,      
        SubProcessName = @SubProcessName,      
      
        ActivityId = @ActivityId,      
        ActivityName = @ActivityName, 
		TaskType = @TaskType,
      
  ReferenceID = @ReferenceID,    
    
        IssueDate = @IssueDate,      
      
        IssueDescription = @IssueDescription,      
  RootCause = @RootCause,  
        CorrectiveAction = @CorrectiveAction,      
        PreventiveAction = @PreventiveAction,      
        Comments = @Comments,      
      
        Criticality = @Criticality,      
        FrequencyOfIssue = @FrequencyOfIssue,      
      
        ReportedBy = @ReportedBy,      
      
        ProcessorId = @ProcessorId,      
        ProcessorName = @ProcessorName,      
      
        IssueCorrectedDate = @IssueCorrectedDate,      
        EmployeesAffected = @EmployeesAffected,      
      
        [Status] = @Status,      
      
        ModifiedBy = @ModifiedBy,      
        ModifiedByName = @ModifiedByName,      
        ModifiedDate = GETDATE()      
      
    WHERE CAPAId = @CAPAId      
      AND Active = 1;      
END;