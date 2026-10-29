CREATE PROCEDURE dbo.usp_CAPALog_GetAll      
(      
    @LoggedInUserId INT,      
    @RoleId VARCHAR(10),  
    @Month INT,
    @Year INT,
    @CAPAID BIGINT = NULL,      
    @ReferenceID BIGINT = NULL,      
    @SearchText NVARCHAR(250) = NULL,      
    @Status VARCHAR(30) = NULL      
)      
AS      
BEGIN      
    SET NOCOUNT ON;      
      
    DECLARE @FromDate DATE = DATEFROMPARTS(@Year, @Month, 1);
    DECLARE @ToDate DATE = DATEADD(MONTH, 1, @FromDate);

    SET @SearchText = NULLIF(LTRIM(RTRIM(@SearchText)), '');      
    SET @Status = NULLIF(LTRIM(RTRIM(@Status)), '');      
      
    DECLARE @TLReportingManagerId INT = NULL;      
      
    -- Get TL's Reporting Manager      
    IF @RoleId = '504'      
    BEGIN      
        SELECT @TLReportingManagerId = Reporting_manager      
        FROM dbo.TBL_USERS_MASTERS      
        WHERE User_ID = @LoggedInUserId      
          AND Active = 1;      
    END;      
      
    ;WITH ManagerReportees AS      
    (      
        -- Manager's direct reportees      
        SELECT User_ID      
        FROM dbo.TBL_USERS_MASTERS      
        WHERE Reporting_manager = @LoggedInUserId      
          AND Active = 1      
      
        UNION ALL      
      
        -- Manager's indirect reportees      
        SELECT U.User_ID      
        FROM dbo.TBL_USERS_MASTERS U      
        INNER JOIN ManagerReportees R ON U.Reporting_manager = R.User_ID      
        WHERE U.Active = 1      
    )      
    SELECT      
        C.CAPAID,      
        C.ReferenceID,      
        C.IssueType,      
        C.ErrorCategory,      
        C.ErrorSubCategory,      
        C.NoOfErrors,      
        C.ClientId,      
        C.ClientName,      
        C.ProcessId,      
        C.ProcessName,      
        C.SubProcessId,      
        C.SubProcessName,      
        C.ActivityId,      
        C.ActivityName,   
	C.TaskType,  
        C.IssueDate,      
        C.IssueDescription,     
	C.RootCause,    
        C.CorrectiveAction,      
        C.PreventiveAction,      
        C.Comments,      
        C.Criticality,      
        C.FrequencyOfIssue,      
        C.ReportedBy,      
        C.ProcessorId,      
        C.ProcessorName,      
        C.IssueCorrectedDate,      
        C.EmployeesAffected,      
        C.[Status],      
        C.CreatedBy,      
        C.CreatedByName,      
        C.CreatedDate,      
        C.ModifiedBy,      
        C.ModifiedByName,      
        C.ModifiedDate      
    FROM dbo.TBL_CAPA_LOG C      
    WHERE C.Active = 1  
	AND C.CreatedDate >= @FromDate
	AND C.CreatedDate < @ToDate
      
      -- CAPA ID exact search      
      AND (@CAPAID IS NULL OR C.CAPAID = @CAPAID)      
      
      -- Reference ID exact search      
      AND (@ReferenceID IS NULL OR C.ReferenceID = @ReferenceID)      
      
      -- Status filter      
      AND (@Status IS NULL OR C.[Status] = @Status)      
      
      -- Common text search      
      AND      
      (      
          @SearchText IS NULL      
          OR C.IssueType LIKE '%' + @SearchText + '%'      
          OR C.ErrorCategory LIKE '%' + @SearchText + '%'      
          OR C.ErrorSubCategory LIKE '%' + @SearchText + '%'      
          OR C.ClientName LIKE '%' + @SearchText + '%'      
          OR C.ProcessName LIKE '%' + @SearchText + '%'      
          OR C.SubProcessName LIKE '%' + @SearchText + '%'      
          OR C.ActivityName LIKE '%' + @SearchText + '%'   
    	  OR C.TaskType LIKE '%' + @SearchText + '%'  
          OR C.IssueDescription LIKE '%' + @SearchText + '%'      
    	  OR C.RootCause LIKE '%' + @SearchText + '%'    
          OR C.CorrectiveAction LIKE '%' + @SearchText + '%'      
          OR C.PreventiveAction LIKE '%' + @SearchText + '%'      
          OR C.Comments LIKE '%' + @SearchText + '%'      
          OR C.Criticality LIKE '%' + @SearchText + '%'      
          OR C.FrequencyOfIssue LIKE '%' + @SearchText + '%'      
          OR C.ReportedBy LIKE '%' + @SearchText + '%'      
          OR C.ProcessorName LIKE '%' + @SearchText + '%'      
          OR C.CreatedByName LIKE '%' + @SearchText + '%'      
          OR C.ModifiedByName LIKE '%' + @SearchText + '%'      
      )      
      
      -- Authorization      
      AND      
      (      
        -- ADMIN: All active CAPA records      
          @RoleId = '500'      
      
          -- MANAGEMENT:      
          -- CAPAs created by Manager      
          -- + CAPAs where Processor is direct/indirect reportee      
          OR      
          (      
              @RoleId = '505'      
  	      AND      
              (      
                  C.CreatedBy = @LoggedInUserId      
                  OR C.ProcessorId IN      
                  (      
                      SELECT User_ID      
                      FROM ManagerReportees      
                  )      
              )      
          )      
      
          -- TL:      
          -- CAPAs where TL is the Processor      
          -- + CAPAs created by TL's Reporting Manager      
          -- + CAPAs where Processor is TL's direct reportee      
          OR      
          (      
              @RoleId = '504'      
              AND      
              (      
                  C.ProcessorId = @LoggedInUserId      
                  OR C.CreatedBy = @TLReportingManagerId      
                  OR C.ProcessorId IN      
                  (      
                      SELECT User_ID      
                      FROM dbo.TBL_USERS_MASTERS      
                      WHERE Reporting_manager = @LoggedInUserId      
                        AND Active = 1      
                  )      
              )      
          )      
      
          -- OTHER ROLES:      
          -- CAPAs assigned to logged-in user as Processor      
          OR      
          (      
              @RoleId NOT IN ('500', '505', '504')      
              AND C.ProcessorId = @LoggedInUserId      
          )      
      )      
    ORDER BY C.CAPAID DESC      
    OPTION (MAXRECURSION 100);      
END;