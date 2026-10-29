CREATE PROCEDURE SP_Client_Profile_Report
    @ClientID VARCHAR(MAX) = NULL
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
        FROM TBL_CLIENT_DETAILS_LIST AS CDL

        LEFT JOIN TBL_Client_Contact AS CContact
            ON CDL.ClientId = CContact.ClientID

        INNER JOIN TBL_CLIENT_COMPILED AS CCompiled_P
            ON CCompiled_P.ClientID = CDL.ClientId

        INNER JOIN TBL_CLIENT_COMPILED AS CCompiled_Sp
            ON CCompiled_Sp.ClientID = CDL.ClientId
            AND CCompiled_P.PSID = CCompiled_Sp.ParentID

        LEFT JOIN TBL_SOW AS SOW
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
                    FROM SplitString_New(@ClientID, ',')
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
        FlatFee

    FROM NumberedData

    ORDER BY
        NumberedData.ClientName ASC,
        PSID ASC,
        Sub_Process ASC;

END;