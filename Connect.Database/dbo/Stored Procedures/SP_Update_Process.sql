CREATE PROCEDURE SP_Update_Process      
(      
    @CompiledID INT,       
	@Process varchar(MAX),    
	@Eff_Date datetime,    
	@FTE decimal(18,2),
	@Process_Updatedby int    
)      
AS      
BEGIN      
    SET NOCOUNT ON;      
      
    UPDATE TBL_CLIENT_COMPILED      
    SET       
   Process = @Process,      
   Eff_Date = @Eff_Date, FTE = @FTE, Process_Updatedby = @Process_Updatedby,  Process_updateddate = GETDATE()    
  WHERE CompiledID = @CompiledID AND PSID IS NOT NULL AND Active = 1;       
END