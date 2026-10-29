CREATE PROCEDURE SP_Add_Subprocess_In_SP_Add           
(        
    @ClientID INT = NULL,      
 @ParentID INT = NULL,   
    @Sub_Process VARCHAR(MAX) = NULL,     
    @Active INT = NULL,    
    @Subprocess_Createdby INT = NULL,    
    @Eff_Date DATETIME = NULL             
)      
AS    
BEGIN    
    SET NOCOUNT ON;    
    
    INSERT INTO TBL_CLIENT_COMPILED    
    (    
        ClientID,    
        ParentID,    
        Sub_Process,    
        Active,    
        Subprocess_Createdby,    
        Subprocess_Createddate,    
        Eff_Date    
    )    
    VALUES    
    (    
  @ClientID,    
        @ParentID,    
        @Sub_Process,    
        @Active,    
        @Subprocess_Createdby,    
        GETDATE(),    
        @Eff_Date    
    );    
END;