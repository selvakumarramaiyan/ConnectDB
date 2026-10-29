CREATE PROCEDURE SP_Update_Client_Contact  
(  
    @CCID INT,  
    @ClientID INT,  
    @ContactName NVARCHAR(500),  
    @Designation NVARCHAR(400),  
    @ContactNumber NVARCHAR(20),  
    @EmailID NVARCHAR(150),  
    @UpdatedDate DATE,  
    @UpdatedByID INT,  
    @UpdatedByName NVARCHAR(500)  
)  
AS  
BEGIN  
    SET NOCOUNT ON;  
  
    UPDATE TBL_Client_Contact  
    SET  
        ContactName = @ContactName,  
        Designation = @Designation,  
        ContactNumber = @ContactNumber,  
        EmailID = @EmailID,  
        UpdatedDate = @UpdatedDate,  
        UpdatedByID = @UpdatedByID,  
        UpdatedByName = @UpdatedByName  
    WHERE  
        CCID = @CCID AND ClientID = @ClientID AND Active = 1;  
END