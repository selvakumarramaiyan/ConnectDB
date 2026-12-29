/****************************************************************************************
Procedure Name : Conn.sp_GetClientManagers_Dig
Description    : Retrieves active Client Managers assigned to the specified Client.

Parameters     :
    @ClientID  : Client ID for which the assigned managers need to be retrieved.

Business Rules :
    1. Retrieves users with Role_Id = 505 (Manager).
    2. Considers only users with Is_Manager = 'Yes'.
    3. Includes only active users and active client assignments.
    4. Supports multiple ClientIDs stored as comma-separated values.
    5. Returns distinct managers assigned to the specified Client.

Returns        :
    UserId      - Manager User ID
    FullName    - Manager Full Name
    Username    - Manager Username

Author         : Karthikeyan
Created Date   : 24-Dec-2026
Modified Date  : 24-Dec-2026

-- Sample Execution
EXEC [Conn].[sp_GetClientManagers_Dig]
    @ClientID = 12;
****************************************************************************************/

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