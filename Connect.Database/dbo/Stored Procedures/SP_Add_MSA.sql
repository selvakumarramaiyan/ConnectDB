CREATE PROCEDURE [dbo].[SP_Add_MSA]  
(  
    @CID INT,  
    @Client NVARCHAR(500),  
    @MSA NVARCHAR(MAX),  
    @MSAPath NVARCHAR(MAX),  
    @CreatedDate DATE,  
    @CreatedByID INT,  
    @CreatedByName NVARCHAR(500),  
    @Active INT  
)  
AS  
BEGIN  
    SET NOCOUNT ON;  
  
    INSERT INTO [dbo].[TBL_MSA]  
    (  
        CID, Client,      
        MSA, MSAPath,  
        CreatedDate, CreatedByID, CreatedByName, Active  
    )  
    VALUES  
    (  
        @CID, @Client,  
  @MSA, @MSAPath,  
        @CreatedDate, @CreatedByID, @CreatedByName, @Active  
    );  
END