
/*
===============================================================================
 Procedure Name : [Conn].[sp_Consolidated_Report_In_SPLI]

 Description    : Retrieves SPLI consolidated production and audit report
                  details for the specified date range and client(s).

                  Includes production information, BDM, agency, processor,
                  audit processor, production count, audit count, and
                  total count.

                  Supports multiple client IDs through CSV input.

 Tables Used    : [Conn].[TBL_PRODUCTION]
                  [Conn].[tbl_PRS_BDM]
                  [Conn].[tbl_PRS_Agency]
                  [Conn].[TBL_CLIENT_DETAILS_LIST]
                  [Conn].[TBL_USERS_MASTERS]

 Functions Used : STRING_SPLIT

 Parameters     :
                  @FromDate  - Report start date.
                  @ToDate    - Report end date.
                  @ClientID  - Optional CSV client IDs.
                               NULL / 0 = All clients.

 Sample
 Execution      : EXEC [Conn].[sp_Consolidated_Report_In_SPLI]
                  @FromDate = '2026-12-01',
                  @ToDate = '2026-12-22',
                  @ClientID = '6';

 Created By     : SuperAdmin
 Created Date   :

 Modified By    : Karthikeyan
 Modified Date  : 2026-12-23

 Changes Made   : Migrated stored procedure and dependent table references
                  from dbo schema to Conn schema.
                  Updated client filtering to support CSV client IDs.
                  Added date validation and temporary filter table.
===============================================================================
*/

CREATE PROCEDURE [Conn].[sp_Consolidated_Report_In_SPLI]
(
    @FromDate DATETIME,
    @ToDate DATETIME,
    @ClientID VARCHAR(MAX) = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    --------------------------------------------------------------------------
    -- 1. VALIDATION
    --------------------------------------------------------------------------

    IF @FromDate IS NULL OR @ToDate IS NULL
        THROW 50001, 'From Date and To Date are required.', 1;

    IF @FromDate > @ToDate
        THROW 50002, 'From Date cannot be greater than To Date.', 1;

    --------------------------------------------------------------------------
    -- 2. CLIENT FILTER VALIDATION
    --------------------------------------------------------------------------

    DECLARE @HasClientFilter BIT =
        CASE
            WHEN NULLIF(LTRIM(RTRIM(@ClientID)), '') IS NULL
                 OR LTRIM(RTRIM(@ClientID)) = '0'
            THEN 0
            ELSE 1
        END;

    --------------------------------------------------------------------------
    -- 3. CLIENT FILTER TABLE
    --------------------------------------------------------------------------

    CREATE TABLE #ClientIds
    (
        ID INT NOT NULL PRIMARY KEY
    );

    IF @HasClientFilter = 1
    BEGIN
        INSERT INTO #ClientIds (ID)
        SELECT DISTINCT
            TRY_CONVERT(INT, LTRIM(RTRIM(value)))
        FROM STRING_SPLIT(@ClientID, ',')
        WHERE TRY_CONVERT(INT, LTRIM(RTRIM(value))) IS NOT NULL;
    END;

    --------------------------------------------------------------------------
    -- 4. FILTER PRODUCTION RECORDS FIRST
    --------------------------------------------------------------------------

    SELECT
        P.ProductionID,
        P.Client_ID,
        P.Received_date,
        P.Processed_date,
        P.Task_Type,
        P.BDM,
        P.Agency,
        P.Estimated_Payroll,
        P.EE_Name,
        P.Start_Time,
        P.End_Time,
        P.Process_time,
        P.[Count],
        P.Process_Comments,
        P.[Status],
        P.Processed_By,
        P.QC_Start,
        P.QC_End,
        P.QC_Time,
        P.QC_Createdby,
        P.Audit_Error,
        P.Audit_Error_Count,
        P.Issue_Description,
        P.Audit_Status

    INTO #FilteredProduction

    FROM Conn.TBL_PRODUCTION P

    WHERE
        P.Active = 1

        AND P.Processed_date >= @FromDate

        AND P.Processed_date < DATEADD(DAY, 1, @ToDate)

        ----------------------------------------------------------------------
        -- CLIENT FILTER
        ----------------------------------------------------------------------

        AND
        (
            @HasClientFilter = 0

            OR EXISTS
            (
                SELECT 1
                FROM #ClientIds F
                WHERE F.ID = P.Client_ID
            )
        )

    OPTION (RECOMPILE);

    --------------------------------------------------------------------------
    -- 5. TEMP TABLE INDEX
    --------------------------------------------------------------------------

    CREATE UNIQUE CLUSTERED INDEX IX_FilteredProduction_ProductionID
        ON #FilteredProduction (ProductionID);

    --------------------------------------------------------------------------
    -- 6. CONSOLIDATED SPLI REPORT
    --------------------------------------------------------------------------

    SELECT

        ----------------------------------------------------------------------
        -- PRODUCTION DETAILS
        ----------------------------------------------------------------------

        P.ProductionID AS Reference_ID,

        C.clientname AS Client,

        CONVERT(VARCHAR(10), P.Received_date, 101)
            AS [Received Date],

        CONVERT(VARCHAR(10), P.Processed_date, 101)
            AS [Processed Date],

        P.Task_Type,

        BDM.BDM_Name,

        Agency.AgencyName AS Agency,

        P.Estimated_Payroll,

        P.EE_Name AS Client_Name,

        P.Start_Time,

        P.End_Time,

        P.Process_time AS Total_Process_Time,

        ----------------------------------------------------------------------
        -- PRODUCTION COUNT
        ----------------------------------------------------------------------

        SUM(P.[Count]) AS Production_Count,

        P.Process_Comments,

        P.[Status] AS Production_Status,

        U.First_Name + ' ' + U.Last_Name
            AS Processor_Name,

        U.Username AS Processor_EmpID,

        ----------------------------------------------------------------------
        -- AUDIT DETAILS
        ----------------------------------------------------------------------

        P.QC_Start AS Audit_Start_Time,

        P.QC_End AS Audit_End_Time,

        P.QC_Time AS Audit_Total_Time,

        COUNT(P.QC_Createdby) AS Audit_Count,

        P.Audit_Error,

        P.Audit_Error_Count,

        P.Issue_Description,

        P.Audit_Status,

        UQC.First_Name + ' ' + UQC.Last_Name
            AS Audit_Processor_Name,

        UQC.Username AS Audit_Processor_EmpID,

        ----------------------------------------------------------------------
        -- TOTAL COUNT
        ----------------------------------------------------------------------

        (
            SUM(P.[Count])
            +
            COUNT(P.QC_Createdby)
        ) AS Total_Count

    FROM #FilteredProduction P

    --------------------------------------------------------------------------
    -- 7. MASTER TABLE JOINS
    --------------------------------------------------------------------------

    LEFT JOIN Conn.tbl_PRS_BDM BDM
        ON BDM.BDM_ID = P.BDM

    LEFT JOIN Conn.tbl_PRS_Agency Agency
        ON Agency.AgencyID = P.Agency

    LEFT JOIN Conn.TBL_CLIENT_DETAILS_LIST C
        ON C.ClientId = P.Client_ID

    LEFT JOIN Conn.TBL_USERS_MASTERS U
        ON U.User_ID = P.Processed_By

    LEFT JOIN Conn.TBL_USERS_MASTERS UQC
        ON UQC.User_ID = P.QC_Createdby

    --------------------------------------------------------------------------
    -- 8. GROUP BY
    --------------------------------------------------------------------------

    GROUP BY

        P.ProductionID,

        C.clientname,

        P.Received_date,

        P.Processed_date,

        P.Task_Type,

        BDM.BDM_Name,

        Agency.AgencyName,

        P.Estimated_Payroll,

        P.EE_Name,

        P.Start_Time,

        P.End_Time,

        P.Process_time,

        P.Process_Comments,

        P.[Status],

        U.First_Name,

        U.Last_Name,

        U.Username,

        P.QC_Start,

        P.QC_End,

        P.QC_Time,

        P.Audit_Error,

        P.Audit_Error_Count,

        P.Issue_Description,

        P.Audit_Status,

        UQC.First_Name,

        UQC.Last_Name,

        UQC.Username

    --------------------------------------------------------------------------
    -- 9. FINAL SORT
    --------------------------------------------------------------------------

    ORDER BY
        P.Processed_date ASC

    OPTION (RECOMPILE);

END;