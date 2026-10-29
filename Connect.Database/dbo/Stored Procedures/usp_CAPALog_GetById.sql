CREATE   PROCEDURE dbo.usp_CAPALog_GetById  
(  
    @CAPAID BIGINT  
)  
AS  
BEGIN  
    SET NOCOUNT ON;  
  
    SELECT *  
    FROM dbo.TBL_CAPA_LOG  
    WHERE CAPAID = @CAPAID  
      AND Active = 1;  
END;