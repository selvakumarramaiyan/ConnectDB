CREATE PROCEDURE SP_Add_Process_TermDate  
    @CompiledID INT,  
    @ClientID INT,  
    @Process NVARCHAR(500),  
    @TermDate DATE,  
    @Active INT  
AS  
BEGIN  
    SET NOCOUNT ON;  
  
    INSERT INTO TBL_Process_TermDate   
 (CompiledID, ClientID, Process, TermDate, Active)  
    VALUES(@CompiledID, @ClientID, @Process, @TermDate, @Active);  
END;