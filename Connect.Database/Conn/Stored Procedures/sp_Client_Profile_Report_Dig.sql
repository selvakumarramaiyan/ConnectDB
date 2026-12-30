
/****************************************************************************************
    Stored Procedure : [Conn].[sp_Client_Profile_Report_Dig]

    Database         : Connect_47
    Schema           : Conn

    Purpose          : Client Profile Report with Client, Contact,
                       Process, Sub Process and SOW details.

    Created By       : Superadmin
    Modified By      : Karthikeyan
    Modified Date    : 29-Dec-2026

    Parameters:
        @ClientID     : Comma-separated Client IDs.
                        NULL / Empty = All active clients.

    Output:
        Client Profile Report

    Notes:
        1. Supports multiple Client IDs.
        2. Preserves ClientName only on the first row of each client.
        3. Preserves Process only on the first row of each process.
        4. Removes duplicate subprocess rows caused by Contact / SOW joins.
        5. Maintains the legacy report output structure.

        Sample execution:
         EXEC Conn.sp_Client_Profile_Report_Dig
         @ClientID = '12';
****************************************************************************************/
CREATE PROCEDURE [Conn].[sp_Client_Profile_Report_Dig]
(
    @ClientID VARCHAR(MAX) = NULL
)
AS
BEGIN
      SET NOCOUNT ON;

    WITH ClientData AS
    (
        SELECT
            CDL.ClientId,
            CDL.ClientName,
            CDL.[Address],
            CDL.City,
            CDL.[State],
            CDL.Zip,
            CDL.PhoneNo,
            CDL.TypeOfClient,
            CDL.StartDate AS Effective_Date,
            CContact.ContactName,
            CContact.Designation,
            CContact.EmailID,
            CContact.ContactNumber,
            CCompiled_P.PSID,
            CCompiled_P.Process,
            CCompiled_Sp.Sub_Process,
            SOW.FTE,
            SOW.HRLY,
            SOW.FlatFee
        FROM conn.TBL_CLIENT_DETAILS_LIST AS CDL

        LEFT JOIN conn.TBL_Client_Contact AS CContact
            ON CDL.ClientId = CContact.ClientID

        INNER JOIN conn.TBL_CLIENT_COMPILED AS CCompiled_P
            ON CCompiled_P.ClientID = CDL.ClientId

        INNER JOIN conn.TBL_CLIENT_COMPILED AS CCompiled_Sp
            ON CCompiled_Sp.ClientID = CDL.ClientId
            AND CCompiled_P.PSID = CCompiled_Sp.ParentID

        LEFT JOIN conn.TBL_SOW AS SOW
            ON SOW.CID = CDL.ClientId

        WHERE
            CDL.Active = 1
            AND CCompiled_P.Active = 1
            AND CCompiled_Sp.Active = 1
            AND CCompiled_P.Process IS NOT NULL
            AND CCompiled_P.Process <> ''
            AND CCompiled_Sp.Sub_Process IS NOT NULL
            AND CCompiled_Sp.Sub_Process <> ''

            -- Client filter
            AND
            (
                @ClientID IS NULL
                OR @ClientID = ''
                OR CDL.ClientId IN
                (
                    SELECT TRY_CAST(value AS INT)
                    FROM conn.SplitString_New(@ClientID, ',')
                    WHERE TRY_CAST(value AS INT) IS NOT NULL
                )
            )
    ),

    -- Remove repeated subprocess rows caused by multiple
    -- Contact / SOW records for the same client
    DeduplicatedData AS
    (
        SELECT *,
            ROW_NUMBER() OVER
            (
                PARTITION BY
                    ClientId,
                    PSID,
                    Sub_Process
                ORDER BY
                    CASE
                        WHEN ContactName IS NULL THEN 1
                        ELSE 0
                    END,
                    ContactName,
                    CASE
                        WHEN FTE IS NULL
                             AND HRLY IS NULL
                             AND FlatFee IS NULL
                        THEN 1
                        ELSE 0
                    END
            ) AS SubProcessRowNum
        FROM ClientData
    ),

    NumberedData AS
    (
        SELECT *,
            ROW_NUMBER() OVER
            (
                PARTITION BY ClientId
                ORDER BY PSID, Sub_Process
            ) AS ClientRowNum,

            ROW_NUMBER() OVER
            (
                PARTITION BY ClientId, PSID
                ORDER BY Sub_Process
            ) AS ProcessRowNum

        FROM DeduplicatedData

        WHERE SubProcessRowNum = 1
    )

  
    /* ============================================================
       FINAL REPORT OUTPUT + EMPTY ROW AFTER EACH CLIENT
       ============================================================ */

    SELECT
        ClientName,
        [Address],
        City,
        [State],
        Zip,
        PhoneNo,
        TypeOfClient,
        Effective_Date,
        ContactName,
        Designation,
        EmailID,
        ContactNumber,
        Process,
        Sub_Process,
        FTE,
        HRLY,
        FlatFee
    FROM
    (
        SELECT
            CASE WHEN ClientRowNum = 1 THEN ClientName END AS ClientName,
            CASE WHEN ClientRowNum = 1 THEN [Address] END AS [Address],
            CASE WHEN ClientRowNum = 1 THEN City END AS City,
            CASE WHEN ClientRowNum = 1 THEN [State] END AS [State],
            CASE WHEN ClientRowNum = 1 THEN Zip END AS Zip,
            CASE WHEN ClientRowNum = 1 THEN PhoneNo END AS PhoneNo,
            CASE WHEN ClientRowNum = 1 THEN TypeOfClient END AS TypeOfClient,
            CASE WHEN ClientRowNum = 1 THEN Effective_Date END AS Effective_Date,
            CASE WHEN ClientRowNum = 1 THEN ContactName END AS ContactName,
            CASE WHEN ClientRowNum = 1 THEN Designation END AS Designation,
            CASE WHEN ClientRowNum = 1 THEN EmailID END AS EmailID,
            CASE WHEN ClientRowNum = 1 THEN ContactNumber END AS ContactNumber,

            CASE WHEN ProcessRowNum = 1 THEN Process END AS Process,

            Sub_Process,
            FTE,
            HRLY,
            FlatFee,

            ClientId,
            PSID,
            0 AS SortOrder,
            ClientRowNum AS RowOrder

        FROM NumberedData

       
            UNION ALL

            /* Empty row only between clients, never after the last client */

            SELECT
                NULL AS ClientName,
                NULL AS [Address],
                NULL AS City,
                NULL AS [State],
                NULL AS Zip,
                NULL AS PhoneNo,
                NULL AS TypeOfClient,
                NULL AS Effective_Date,
                NULL AS ContactName,
                NULL AS Designation,
                NULL AS EmailID,
                NULL AS ContactNumber,
                NULL AS Process,
                NULL AS Sub_Process,
                NULL AS FTE,
                NULL AS HRLY,
                NULL AS FlatFee,

                ND.ClientId,
                NULL AS PSID,
                1 AS SortOrder,
                2147483647 AS RowOrder

            FROM NumberedData ND

            WHERE
                (
                    SELECT COUNT(DISTINCT TRY_CAST(value AS INT))
                    FROM conn.SplitString_New(@ClientID, ',')
                    WHERE TRY_CAST(value AS INT) IS NOT NULL
                ) > 1

                AND ND.ClientId <>
                (
                    SELECT MAX(ClientId)
                    FROM NumberedData
                )

            GROUP BY ND.ClientId
    ) AS FinalData

    ORDER BY
        ClientId ASC,
        SortOrder ASC,
        PSID ASC,
        RowOrder ASC;
;

END;