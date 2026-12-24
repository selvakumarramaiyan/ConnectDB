/*
====================================================================
Stored Procedure : [Conn].[sp_Get_Production_Assignable_Users_Dig]
Module           : Connect API - Production Management

Purpose:
    Retrieves eligible employees for the Production Assign dropdown
    based on the logged-in user's role and reporting hierarchy.

Parameters:
    @ActorUserId - Logged-in User ID.
    @RoleId      - Logged-in User Role ID.

Business Rules:
    1. Admin (500)     - Eligible active employees.
    2. Manager (505)   - Self, direct and indirect reportees.
    3. Team Lead (504) - Self and direct reportees.
    4. Other roles     - Logged-in user only.

Output:
    Id   - Employee User ID.
    Item - Employee Name and Username.

API Endpoint:
    GET /api/Production/assignable-users

Sample Execution:
    EXEC [Conn].[sp_Get_Production_Assignable_Users_Dig]
        @ActorUserId = 647,
        @RoleId = '505';
====================================================================
*/

CREATE PROCEDURE [Conn].[sp_Get_Production_Assignable_Users_Dig]
    @ActorUserId INT,
    @RoleId VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    IF ISNULL(@ActorUserId, 0) <= 0 THROW 50002, 'Invalid authenticated user.', 1;

    ;WITH Hierarchy AS
    (
        SELECT U.User_ID, 1 AS Depth
        FROM Conn.TBL_USERS_MASTERS U
        WHERE U.Reporting_manager = @ActorUserId AND U.Active = 1
          AND @RoleId IN ('504', '505')
        UNION ALL
        SELECT U.User_ID, H.Depth + 1
        FROM Conn.TBL_USERS_MASTERS U
        JOIN Hierarchy H ON U.Reporting_manager = H.User_ID
        WHERE @RoleId = '505' AND U.Active = 1
    ), Eligible AS
    (
        SELECT @ActorUserId AS User_ID WHERE @RoleId <> '500'
        UNION
        SELECT User_ID FROM Hierarchy
        UNION
        SELECT U.User_ID
        FROM Conn.TBL_USERS_MASTERS U
        WHERE @RoleId = '500' AND U.Active = 1
          AND (U.Username LIKE 'C____' OR U.Username LIKE 'CG___')
    )
    SELECT U.User_ID AS Id,
           CONCAT(LTRIM(RTRIM(CONCAT(U.First_Name, ' ', U.Last_Name))), ' - ', U.Username) AS Item
    FROM Eligible E
    JOIN Conn.TBL_USERS_MASTERS U ON U.User_ID = E.User_ID
    WHERE U.Active = 1
    ORDER BY Item
    OPTION (MAXRECURSION 32767);
END;