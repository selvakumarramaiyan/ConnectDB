CREATE PROCEDURE SP_ADD_CLIENT_DETAILS        
@ClientName nvarchar(MAX),        
@Address nvarchar(500),       
@City nvarchar(500),      
@State nvarchar(50),       
@Zip nvarchar(50),        
@PhoneNo nvarchar(50),   
@TypeOfClient varchar(MAX),  
@StartDate datetime,  
@Active INT,  
@Createdby INT  
  
AS        
BEGIN        
    SET NOCOUNT ON;        
        
    INSERT INTO TBL_CLIENT_DETAILS_LIST        
    (ClientName, Address, City, State, Zip, PhoneNo, TypeOfClient, StartDate, Active, Createdby, Createddate)        
    VALUES        
    (@ClientName, @Address, @City, @State, @Zip, @PhoneNo, @TypeOfClient, @StartDate, @Active, @Createdby, GETDATE());       
        
    SELECT SCOPE_IDENTITY() AS NewClientID;        
END;