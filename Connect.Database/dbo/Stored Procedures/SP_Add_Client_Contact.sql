CREATE PROCEDURE SP_Add_Client_Contact    
(    
 @ClientID INT,  
    @ContactName NVARCHAR(500),  
    @Designation NVARCHAR(400),  
    @ContactNumber NVARCHAR(20),  
    @EmailID NVARCHAR(150),  
    @CreatedDate DATE,  
    @CreatedByID INT,  
    @CreatedByName NVARCHAR(500),  
    @Active INT  
)    
AS    
BEGIN    
    SET NOCOUNT ON;    
    
 INSERT INTO TBL_Client_Contact    
 (ClientID, ContactName, Designation, ContactNumber, EmailID, CreatedDate,     
  CreatedByID, CreatedByName, Active)    
 VALUES    
 (@ClientID, @ContactName, @Designation, @ContactNumber, @EmailID, @CreatedDate,     
  @CreatedByID, @CreatedByName, @Active);    
    
END