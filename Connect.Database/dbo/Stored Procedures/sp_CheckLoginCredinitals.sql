
/*            
Name:  sp_CheckLoginCredinitals            
Description:  use to Check login credintials and entry in Login History table            
Author:  Thirumal            
Modification Log: Change            
            
Description                  Date         Changed By            
Created procedure            11/30/2015    Thirumal            
*/            
            
CREATE PROCEDURE [dbo].[sp_CheckLoginCredinitals]          
@username varchar(50),                
@password varchar(50)            
            
AS            
            
DECLARE             
@USERID INT,            
@EMPNAME NVARCHAR(50)          
        
SELECT *             
FROM TBL_USERS_MASTERS WHERE username=@username and Password=@password and Active=1            
            
SELECT @USERID = User_ID,            
@EMPNAME = Username            
            
FROM TBL_USERS_MASTERS WHERE username=@username and Password=@password and Active=1