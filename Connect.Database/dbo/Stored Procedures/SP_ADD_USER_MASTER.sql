CREATE procedure [dbo].[SP_ADD_USER_MASTER]                                                          
(                                                                                              
@ACTION int,                                           
@Username varchar(Max) = null,                   
@Password varchar(Max) = null,                   
@First_Name varchar(Max) = null,                   
@Last_Name varchar(Max) = null,                  
@Title varchar(Max) = null,                     
@Email varchar(Max) = null,                     
@Phone varchar(Max) = null,                    
@Reporting_manager varchar(Max) = null,                   
@Is_Manager varchar(Max) = null,                   
@Notification_Email varchar(Max) = null,                   
@Role_Id int = 0,                    
@Createdby nvarchar(200) = null,                                 
@Active bit,              
@Location varchar(500) = null,              
@PA nvarchar(500) = null,               
@Photo nvarchar(max)=null,           
          
@DOJ Date = null,          
@ShiftType varchar(50) = null,          
@SuperManager int = null,          
@IsMIS bit = null,        
@Entity varchar(50) = null,       
@IsSPLI bit = null,    
@RoleName varchar(200) = null,  
          
@UserId int = 0 output                                 
)                                                          
as                                                          
BEGIN                            
  IF (@ACTION = 1)                            
   BEGIN                                                      
   INSERT INTO TBL_USERS_MASTERS             
   (Username, Password, First_Name, Last_Name, Title, Email, Phone, Reporting_manager, Is_Manager, Notification_Email, Role_Id, Active, Createdby, Createddate, UpdatedBy, Updateddate, Login_Status, Location, PerUnit, PA, Photo,  DOJ, ShiftType, SuperManager, IsMIS, Entity, IsSPLI, RoleName)            
   VALUES(@Username,@Password,@First_Name,@Last_Name,@Title,@Email,                    
   @Phone,@Reporting_manager,@Is_Manager,@Notification_Email,@Role_Id,@Active,@Createdby,GETDATE(),NULL,NULL,1,@Location,0,@PA,@Photo,  @DOJ, @ShiftType, @SuperManager, @IsMIS, @Entity, @IsSPLI, @RoleName)                     
   SET @UserId = SCOPE_IDENTITY()                                                   
   END                                                          
  IF(@ACTION = 2)                                                          
   BEGIN                                                          
   UPDATE TBL_USERS_MASTERS set                     
   Username=@Username,Password=@Password,First_Name=@First_Name,Last_Name=@Last_Name,                    
   Title=@Title,Email=@Email,Phone=@Phone,Reporting_manager=@Reporting_manager,                    
   Is_Manager=@Is_Manager,Notification_Email=@Notification_Email,Role_Id=@Role_Id,Active=@Active,                    
   UpdatedBy=@CreatedBy,Updateddate=GETDATE(),PA=@PA,Photo=@Photo,  DOJ=@DOJ, ShiftType=@ShiftType, SuperManager=@SuperManager, IsMIS=@IsMIS, Entity=@Entity, IsSPLI=@IsSPLI, RoleName=@RoleName           
                       
    where User_ID=@UserId                       
                         
   END                                                  
  IF(@ACTION = 3)                                                          
   BEGIN                                                          
   DELETE FROM TBL_USERS_MASTERS where User_ID=@UserId                                            
   END                                 
  if(@ACTION = 4)                                                          
   BEGIN                                                          
   SELECT * FROM TBL_USERS_MASTERS WHERE ACTIVE=1                                              
   END                         
                              
                                                      
END