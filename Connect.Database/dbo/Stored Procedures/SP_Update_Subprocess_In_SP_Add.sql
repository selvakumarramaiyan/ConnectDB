CREATE PROCEDURE SP_Update_Subprocess_In_SP_Add  
(  
    @CompiledID INT,                
    @ClientID INT = NULL,  
    @ParentID INT = NULL,  
    @Sub_Process VARCHAR(MAX) = NULL,  
    @Active INT = NULL,  
    @Subprocess_Updatedby INT = NULL,  
    @Eff_Date DATETIME = NULL  
)  
AS  
BEGIN  
    SET NOCOUNT ON;  
  
    UPDATE TBL_CLIENT_COMPILED  
    SET  
        ParentID = @ParentID,  
        Sub_Process = @Sub_Process,  
        Active = @Active,  
        Subprocess_Updatedby = @Subprocess_Updatedby,  
  Subprocess_Updateddate = GETDATE(),  
        Eff_Date = @Eff_Date  
  
    WHERE CompiledID = @CompiledID AND ClientID = @ClientID;   
END;