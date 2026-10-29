CREATE   PROCEDURE dbo.sp_GetActiveUsers
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        User_ID AS UserId,
        Username,
        First_Name AS FirstName,
        Last_Name AS LastName,
        Email,
        Role_Id AS RoleId,
        Active
    FROM dbo.TBL_USERS_MASTERS
    WHERE Active = 1
    ORDER BY User_ID;
END;