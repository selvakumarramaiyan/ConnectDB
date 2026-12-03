--Change the DB name if need

USE master;
GO
 
ALTER DATABASE [Connect]
SET COMPATIBILITY_LEVEL = 130;
GO
 
 
SELECT
    name,
    compatibility_level
FROM sys.databases
WHERE name = 'Connect';