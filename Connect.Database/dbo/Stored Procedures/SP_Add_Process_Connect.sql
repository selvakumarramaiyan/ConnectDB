CREATE PROCEDURE SP_Add_Process_Connect           
(        
    @ClientID INT = NULL,      
    @PSID INT = NULL,      
    @Process VARCHAR(MAX) = NULL,     
    @Active INT = NULL,    
    @Process_Createdby INT = NULL,    
    @Eff_Date DATETIME = NULL,
	@FTE DECIMAL(18,2)
)      
AS    
BEGIN    
    SET NOCOUNT ON;    
    
    INSERT INTO TBL_CLIENT_COMPILED    
    (    
        ClientID,    
        PSID,    
        Process,    
        Active,    
        Process_Createdby,    
        Process_Createddate,    
        Eff_Date,
		FTE
    )    
    VALUES    
    (    
        @ClientID,    
        @PSID,    
        @Process,    
        @Active,    
        @Process_Createdby,    
        GETDATE(),    
        @Eff_Date,
		@FTE
    );    
END;