CREATE   PROCEDURE dbo.sp_BulkUploadProduction_Dig
(
    @ClientId INT,
    @CreatedBy NVARCHAR(200),
    @ProductionRows dbo.UDT_ProductionUpload_Dig READONLY
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    -- STEP 1: Validate Client ID
    IF @ClientId IS NULL OR @ClientId <= 0
        THROW 50001, 'Invalid ClientId.', 1;

    -- STEP 2: Validate CreatedBy
    IF NULLIF(LTRIM(RTRIM(@CreatedBy)), '') IS NULL
        THROW 50002, 'CreatedBy is required.', 1;

    IF LEN(@CreatedBy) > 50
        THROW 50003, 'CreatedBy must not exceed 50 characters.', 1;

    -- STEP 3: Validate production records
    IF NOT EXISTS (SELECT 1 FROM @ProductionRows)
        THROW 50004, 'No production records supplied.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- STEP 4: Bulk insert
        INSERT INTO dbo.TBL_PRODUCTION
        (
            Client_ID,
            User_ID,
            PrevProdID,
            Received_date,
            Processed_date,
            Process,
            SubProcess,
            Client_Name_Email_Subject,
            [Count],
            Start_Time,
            End_Time,
            Process_time,
            [Status],
            Processed_By,
            Process_Comments,
            Active,
            Createdby,
            Createddate,
            Insured_Payroll_Date,
            EE_Name,
            [File_Name],
            Queries,
            SP_Std_Time,
            Audit_Count,
            Process_Min,
            Process_Min_Decimal,
            Std_Min,
            Activity_ID,
            PracticeArea,
            Shift
        )
        SELECT
            @ClientId,
            0,
            NULL,
            R.Received_date,
            R.Processed_date,
            R.Process,
            R.SubProcess,
            R.Client_Name_Email_Subject,
            R.[Count],
            R.Start_Time,
            R.End_Time,
            R.Process_time,
            R.[Status],
            R.Processed_By,
            R.Process_Comments,
            1,
            @CreatedBy,
            GETDATE(),
            CONVERT(DATETIME, '19900101', 112),
            R.EE_Name,
            '0',
            '',
            '00:00',
            0,
            R.Process_Min,
            R.Process_Min_Decimal,
            0,
            R.Activity_ID,
            PA.Practice,
            U.ShiftType

        FROM @ProductionRows AS R

        -- STEP 5: Lookup user Practice Area and Shift
        OUTER APPLY
        (
            SELECT TOP (1)
                M.PA,
                M.ShiftType
            FROM dbo.TBL_USERS_MASTERS AS M
            WHERE CONVERT(VARCHAR(20), M.User_ID) =
                  LTRIM(RTRIM(R.Processed_By))
              AND M.Active = 1
        ) AS U

        -- STEP 6: Lookup Practice Area name
        OUTER APPLY
        (
            SELECT TOP (1)
                P.Practice
            FROM dbo.TBL_PRACTICE_AREA_MASTER AS P
            WHERE CONVERT(VARCHAR(20), P.PrId) =
                  LTRIM(RTRIM(CONVERT(VARCHAR(20), U.PA)))
              AND P.Active = 1
        ) AS PA;

        DECLARE @InsertedCount INT = @@ROWCOUNT;

        -- STEP 7: Commit
        COMMIT TRANSACTION;

        -- STEP 8: Return inserted count to Dapper
        SELECT @InsertedCount AS InsertedCount;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH
END;