CREATE PROCEDURE [dbo].[SP_Get_Client_Lists_ByUserId]
    @UserId INT  
AS
BEGIN
    SET NOCOUNT ON;

    WITH SplitClientIds AS
(
    SELECT 
        t1.UserId, 
        CAST('<x>' + REPLACE(t1.ClientId, ',', '</x><x>') + '</x>' AS XML) AS ClientIdXML
    FROM 
        TBL_USER_CLIENT_ASSIGN t1
    WHERE 
        t1.UserId = @UserId and t1.Active=1
)
SELECT 
    STUFF((
        SELECT 
            ', ' + t2.ClientName  
        FROM 
            SplitClientIds S
        CROSS APPLY 
            S.ClientIdXML.nodes('/x') T(c)
        INNER JOIN 
            TBL_CLIENT_DETAILS_LIST t2 ON T.c.value('.', 'INT') = t2.ClientId
        FOR XML PATH(''), TYPE
    ).value('.', 'NVARCHAR(MAX)'), 1, 2, '') AS ClientNames;  
END