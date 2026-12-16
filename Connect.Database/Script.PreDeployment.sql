/*
 Pre-Deployment Script Template							
--------------------------------------------------------------------------------------
 This file contains SQL statements that will be executed before the build script.	
 Use SQLCMD syntax to include a file in the pre-deployment script.			
 Example:      :r .\myfile.sql								
 Use SQLCMD syntax to reference a variable in the pre-deployment script.		
 Example:      :setvar TableName MyTable							
               SELECT * FROM [$(TableName)]					
--------------------------------------------------------------------------------------
*/


/*
    Project      : Connect.Database
    Script       : Script.PreDeployment.sql
    Description  : Executes database migration scripts
                   before DACPAC schema deployment.

    Notes:
        1. Referenced migration files must exist.
        2. Migration files must be excluded from Build.
        3. Pre-deployment runs during Publish.
*/

PRINT '========================================';
PRINT 'CONNECT DATABASE - PRE DEPLOYMENT START';
PRINT '========================================';
GO

-- Database column datatype and index changes
:r .\Scripts\Migrations\Database_Alterations_And_Index_Updates.sql

PRINT '========================================';
PRINT 'CONNECT DATABASE - PRE DEPLOYMENT END';
PRINT '========================================';
GO
