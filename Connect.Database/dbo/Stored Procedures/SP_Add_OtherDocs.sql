CREATE PROCEDURE SP_Add_OtherDocs  
(      
    @CID INT,      
    @Client NVARCHAR(500),      
    @OtherDocs NVARCHAR(MAX),      
    @OtherDocsPath NVARCHAR(MAX),      
    @CreatedDate DATE,      
    @CreatedByID INT,      
    @CreatedByName NVARCHAR(500),      
    @Active INT      
)      
AS      
BEGIN      
    SET NOCOUNT ON;      
      
    INSERT INTO TBL_Connect_OtherDocs   
    (      
        CID, Client,          
        OtherDocs, OtherDocsPath,      
        CreatedDate, CreatedByID, CreatedByName, Active      
    )      
    VALUES      
    (      
        @CID, @Client,      
		@OtherDocs, @OtherDocsPath,      
        @CreatedDate, @CreatedByID, @CreatedByName, @Active      
    );      
END