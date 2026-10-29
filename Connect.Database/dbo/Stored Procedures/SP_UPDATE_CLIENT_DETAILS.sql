CREATE PROCEDURE [dbo].[SP_UPDATE_CLIENT_DETAILS]  
    @ClientId INT,  
    @ClientName NVARCHAR(MAX),  
    @Address NVARCHAR(500),  
    @City NVARCHAR(500),  
    @State NVARCHAR(50),  
    @Zip NVARCHAR(50),  
    @PhoneNo NVARCHAR(50),  
    @TypeOfClient VARCHAR(MAX),  
    @StartDate DATETIME,  
 @Updatedby INT  
AS  
BEGIN  
    SET NOCOUNT ON;  
  
    UPDATE TBL_CLIENT_DETAILS_LIST  
    SET ClientName=@ClientName, Address=@Address, City=@City, State=@State, Zip=@Zip,  
        PhoneNo=@PhoneNo, TypeOfClient=@TypeOfClient, StartDate=@StartDate,  
        Updatedby=@Updatedby, Updateddate=GETDATE()  
    WHERE ClientId=@ClientId;  
END;