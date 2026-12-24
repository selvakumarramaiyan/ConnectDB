/*
===============================================================================
Procedure Name : Conn.sp_GetUserClientAssign_Dig
Description    : Retrieves user-client assignment details along with the
                 associated client information.

Purpose        :
    1. Retrieves client assignments based on UserId, ClientId, and Active filters.   
    3. Splits the comma-separated ClientID values to retrieve client details.
    4. Returns assignment details and associated client information as
       separate result sets for Dapper QueryMultiple mapping.

Source Tables  :
    - Conn.TBL_USER_CLIENT_ASSIGN
    - Conn.TBL_CLIENT_DETAILS_LIST
    - Conn.TBL_USERS_MASTERS

Parameters     :
    @UserId     INT  = NULL  -- User identifier
    @ClientId   INT  = NULL  -- Client identifier
    @Active     BIT  = NULL  -- Active status filter

Result Sets   :
    Result Set 1 : User-client assignment details.
    Result Set 2 : Client details mapped to each assignment.

Notes          :
  
    - Existing table structures and response DTOs remain unchanged.
    - ClientID supports comma-separated client identifiers.

Created By     : [Developer Name]
Created Date   : [DD-MMM-YYYY]
Modified By    : 
Modified Date  :
===============================================================================
*/
CREATE  PROCEDURE [Conn].[sp_GetUserClientAssign_Dig]
(
    @UserId   INT = NULL,
    @ClientId INT = NULL,
    @Active   BIT = NULL
)
AS
BEGIN
    SET NOCOUNT ON;  
    -------------------------------------------------------
    -- NORMAL USERS
    -------------------------------------------------------
    SELECT
        A.CID,
        A.UserID,
        A.ClientID,
        A.Active,
        A.CreatedBy,
        A.Createddate
    INTO #FilteredAssignments
    FROM [Conn].[TBL_USER_CLIENT_ASSIGN] A
    WHERE
        (
            @UserId IS NOT NULL
            AND A.UserID = @UserId
        )
        OR
        (
            @UserId IS NULL
            AND @ClientId IS NOT NULL
            AND EXISTS
            (
                SELECT 1
                FROM STRING_SPLIT(A.ClientID, ',') S
                WHERE TRY_CONVERT(INT, TRIM(S.value)) = @ClientId
            )
        )
        OR
        (
            @UserId IS NULL
            AND @ClientId IS NULL
        );

    -- Active filter
    IF @Active IS NOT NULL
    BEGIN
        DELETE FROM #FilteredAssignments
        WHERE ISNULL(Active, 0) <> @Active;
    END;

    -- Result Set 1: Assignments
    SELECT
        CID AS Id,
        UserID AS UserId,
        ClientID AS ClientId,
        ISNULL(Active, 0) AS Active,
        CreatedBy,
        Createddate AS CreatedDate
    FROM #FilteredAssignments
    ORDER BY CID DESC;

    -- Result Set 2: Assigned client details
    SELECT DISTINCT
        A.CID AS AssignmentId,
        C.ClientId AS Id,
        C.ClientName AS Name
    FROM #FilteredAssignments A
    CROSS APPLY STRING_SPLIT(A.ClientID, ',') S
    INNER JOIN [Conn].[TBL_CLIENT_DETAILS_LIST] C
        ON C.ClientId = TRY_CONVERT(INT, TRIM(S.value))
    WHERE TRY_CONVERT(INT, TRIM(S.value)) > 0
    ORDER BY A.CID, C.ClientId;

    DROP TABLE #FilteredAssignments;
END;