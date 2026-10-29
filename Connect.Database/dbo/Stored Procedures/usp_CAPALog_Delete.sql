CREATE PROCEDURE dbo.usp_CAPALog_Delete  
(  
    @CAPAID BIGINT,  
    @DeletedBy INT = NULL,  
    @DeletedByName NVARCHAR(200) = NULL  
)  
AS  
BEGIN  
    SET NOCOUNT OFF;  
  
    UPDATE dbo.TBL_CAPA_LOG  
    SET  
        Active = 0,  
        DeletedBy = @DeletedBy,  
        DeletedByName = @DeletedByName,  
        DeletedDate = GETDATE()  
    WHERE CAPAID = @CAPAID  
      AND Active = 1;  
END;