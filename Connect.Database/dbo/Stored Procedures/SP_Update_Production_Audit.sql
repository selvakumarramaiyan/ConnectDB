CREATE PROCEDURE SP_Update_Production_Audit      
(      
    @ProductionID INT,      
    @Audit_Error VARCHAR(50),      
    @Audit_Error_Count INT = NULL,      
    @Issue_Description VARCHAR(MAX),      
    @Audit_Status VARCHAR(50),      
    @QC_Start VARCHAR(MAX),      
    @QC_End VARCHAR(MAX),      
    @QC_Time VARCHAR(50),    
    @QC_Createdby VARCHAR(50),    
    @QC_Createddate DATETIME,  
    @Audit_Pause_Comments VARCHAR(MAX) = NULL  
)      
AS      
BEGIN      
    SET NOCOUNT ON;      
      
    UPDATE TBL_PRODUCTION      
    SET      
        Audit_Error = COALESCE(NULLIF(@Audit_Error, ''), Audit_Error),  
  
        Audit_Error_Count = COALESCE(@Audit_Error_Count, Audit_Error_Count),  
  
        Issue_Description = COALESCE(NULLIF(@Issue_Description, ''), Issue_Description),  
  
        Audit_Status = COALESCE(NULLIF(@Audit_Status, ''), Audit_Status),  
  
        QC_Start = COALESCE(NULLIF(@QC_Start, ''), QC_Start),  
  
        QC_End = COALESCE(NULLIF(@QC_End, ''), QC_End),  
  
        QC_Time = COALESCE(NULLIF(@QC_Time, ''), QC_Time),  
  
        QC_Createdby = COALESCE(NULLIF(@QC_Createdby, ''), QC_Createdby),  
  
        QC_Createddate = COALESCE(@QC_Createddate, QC_Createddate),  
  
        Audit_Pause_Comments = COALESCE(NULLIF(@Audit_Pause_Comments, ''), Audit_Pause_Comments)  
    WHERE      
        ProductionID = @ProductionID      
        AND Active = 1;  
END