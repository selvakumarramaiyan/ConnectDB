CREATE PROCEDURE [dbo].[SP_Add_SOW]    
(    
    @CID INT,    
    @Client NVARCHAR(500),    
    @PID INT,    
    @Process NVARCHAR(500),    
    @SOW NVARCHAR(MAX),    
    @SOWPath NVARCHAR(MAX),    
    @CreatedDate DATE,    
    @CreatedByID INT,    
    @CreatedByName NVARCHAR(500),    
    @Active INT    
)    
AS    
BEGIN    
    SET NOCOUNT ON;    
    
    INSERT INTO [dbo].[TBL_SOW]    
    (    
        CID, Client, PID, Process,         
        SOW, SOWPath,    
        CreatedDate, CreatedByID, CreatedByName, Active    
    )    
    VALUES    
    (    
        @CID, @Client, @PID, @Process,    
  @SOW, @SOWPath,    
        @CreatedDate, @CreatedByID, @CreatedByName, @Active    
    );    
  
    -- return the new identity      
    SELECT SCOPE_IDENTITY() AS NewID;   
END