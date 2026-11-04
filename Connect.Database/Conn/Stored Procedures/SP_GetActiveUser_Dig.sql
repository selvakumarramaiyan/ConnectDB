CREATE   PROCEDURE [Conn].[SP_GetActiveUser_Dig]
    @Username VARCHAR(MAX) = NULL,
    @Email VARCHAR(MAX) = NULL,
    @UserId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        User_ID,
        Username,
        Password,
        pwdModifiedOn,
        Role_Id,
        RoleName,
        Email,
        First_Name,
        Last_Name,
        IsMFA,
        TextNotify,
        EmailNotify,
        Phone,
        CountryCode,
        Active
    FROM [Conn].[TBL_USERS_MASTERS]
    WHERE [Active] = 1
      AND
      (
          (@UserId IS NOT NULL AND [User_ID] = @UserId)
          OR
          (@UserId IS NULL AND @Email IS NULL AND [Username] = @Username)
          OR
          (@UserId IS NULL AND @Username IS NULL AND [Email] = @Email)
          
      );
END;