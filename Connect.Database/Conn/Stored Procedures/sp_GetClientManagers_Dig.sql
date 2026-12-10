CREATE   PROCEDURE [Conn].[sp_GetClientManagers_Dig]
(
    @ClientID INT
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT DISTINCT
        U.User_ID As UserId,
        U.First_Name + ' ' + U.Last_Name AS FullName,
        U.Username
    FROM Conn.TBL_USERS_MASTERS U
    INNER JOIN Conn.TBL_USER_CLIENT_ASSIGN A
        ON A.UserID = U.User_ID
    CROSS APPLY STRING_SPLIT(A.ClientID, ',') C
    WHERE
        U.Role_Id = 505
        AND U.Is_Manager = 'Yes'
        AND U.Active = 1
        AND A.Active = 1
        AND TRY_CAST(TRIM(C.value) AS INT) = @ClientID;
END;