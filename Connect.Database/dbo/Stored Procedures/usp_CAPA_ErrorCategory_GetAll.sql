CREATE PROCEDURE dbo.usp_CAPA_ErrorCategory_GetAll  
AS  
BEGIN  
    SET NOCOUNT ON;  
  
    SELECT  
        ErrorId,  
        ErrorName  
    FROM dbo.TBL_CAPA_ERROR_MASTER  
    WHERE ParentErrorId IS NULL  
      AND Active = 1  
    ORDER BY  
        SortOrder,  
        ErrorName;  
END;