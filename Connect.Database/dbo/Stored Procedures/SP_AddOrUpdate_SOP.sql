CREATE PROCEDURE SP_AddOrUpdate_SOP      
(      
    @SOPID INT = NULL,       
    
    @CID INT = NULL,      
    @Client NVARCHAR(500) = NULL,      
    @PSID INT = NULL,      
    @Process NVARCHAR(500) = NULL,      
    @SPID INT = NULL,      
    @SubProcess NVARCHAR(500) = NULL,      
    @ActivityId INT = NULL,    
    @ActivityName NVARCHAR(500) = NULL,    
    @SOPName NVARCHAR(MAX) = NULL,      
    @SOPPath NVARCHAR(MAX) = NULL,      
    @CreatedByID INT = NULL,      
    @CreatedByName NVARCHAR(500) = NULL,      
 @UpdatedByID INT = NULL,    
 @UpdatedByName NVARCHAR(500) = NULL,    
    @Active INT = 1      
)    
AS    
BEGIN    
    SET NOCOUNT ON;    
    
    IF EXISTS (SELECT 1 FROM TBL_SOP WHERE SOPID = @SOPID)    
    BEGIN    
        UPDATE TBL_SOP    
        SET    
            SOPName = @SOPName,    
            SOPPath = @SOPPath,    
            UpdatedDate = GETDATE(),    
            UpdatedByID = @UpdatedByID,    
   UpdatedByName = @UpdatedByName,    
   Active = @Active    
        WHERE CID = @CID AND ActivityId = @ActivityId AND SOPID = @SOPID;    
    
        SELECT @SOPID AS SOPID;    
    END    
    ELSE    
    BEGIN    
        INSERT INTO TBL_SOP    
        (    
            CID, Client, PSID, Process, SPID, SubProcess,    
            ActivityId, ActivityName,    
            SOPName, SOPPath, CreatedDate,    
            CreatedByID, CreatedByName,    
            Active    
        )    
        VALUES    
        (    
            @CID, @Client, @PSID, @Process, @SPID, @SubProcess,    
            @ActivityId, @ActivityName,    
            @SOPName, @SOPPath, GETDATE(),    
            @CreatedByID, @CreatedByName,     
            @Active    
        );    
    
        SELECT SCOPE_IDENTITY() AS SOPID;    
    END    
END