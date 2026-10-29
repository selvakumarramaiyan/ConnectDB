CREATE PROCEDURE dbo.usp_CAPA_ErrorSubCategory_GetByCategoryId  
(  
    @ErrorCategoryId INT  
)  
AS  
BEGIN  
    SET NOCOUNT ON;  
  
    SELECT  
        ErrorId,  
        ErrorName,  
        ParentErrorId  
    FROM dbo.TBL_CAPA_ERROR_MASTER  
    WHERE ParentErrorId = @ErrorCategoryId  
      AND Active = 1  
    ORDER BY  
        SortOrder,  
        ErrorName;  
END;