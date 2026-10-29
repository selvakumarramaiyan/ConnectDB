CREATE PROCEDURE [dbo].[SP_UPDATE_USER_MASTER]             
(            
    @User_ID INT,            
    @Username VARCHAR(MAX) = NULL,            
    @Password VARCHAR(MAX) = NULL,            
    @First_Name VARCHAR(MAX) = NULL,            
    @Last_Name VARCHAR(MAX) = NULL,            
    @Title VARCHAR(MAX) = NULL,            
    @Email VARCHAR(MAX) = NULL,            
    @Phone VARCHAR(MAX) = NULL,            
    @Reporting_manager VARCHAR(MAX) = NULL,            
    @Is_Manager VARCHAR(MAX) = NULL,            
    @Role_Id INT = 0,            
    @Active BIT,            
    @UpdatedBy NVARCHAR(200) = NULL,            
    @Location VARCHAR(500) = NULL,            
    @PA NVARCHAR(500) = NULL,            
                
 @DOJ Date = null,              
 @ShiftType varchar(50) = null,              
 @SuperManager int = null,              
 @IsMIS bit = null,        
 @Entity varchar(50) = null,         
 @IsSPLI bit = null,  
 @RoleName varchar(200) = null  
)            
AS            
BEGIN            
    SET NOCOUNT ON;            
            
    UPDATE TBL_USERS_MASTERS            
    SET            
        Username = @Username,            
        Password = @Password,            
        First_Name = @First_Name,            
        Last_Name = @Last_Name,            
        Title = @Title,            
        Email = @Email,            
        Phone = @Phone,            
        Reporting_manager = @Reporting_manager,            
        Is_Manager = @Is_Manager,            
        Role_Id = @Role_Id,            
        Active = @Active,            
        UpdatedBy = @UpdatedBy,            
        Updateddate = GETDATE(),            
        PA = @PA,            
        [Location] = @Location,          
          
  DOJ=@DOJ,           
  ShiftType=@ShiftType,           
  SuperManager=@SuperManager,           
  IsMIS=@IsMIS,        
  Entity=@Entity,        
  IsSPLI=@IsSPLI,  
  RoleName=@RoleName  
            
    WHERE User_ID = @User_ID AND Active = 1;            
END;