CREATE PROCEDURE SP_AddOrUpdate_Activity_Master      
(      
    @ActivityId INT = NULL,      
      
    @CID INT,      
    @PID INT,      
    @SPID INT,      
    @ActivityName VARCHAR(MAX),      
    @Active INT,      
    @AddedById INT = NULL,      
    @UpdatedById INT = NULL,      
    @Frequency VARCHAR(500) = NULL,      
    @Description VARCHAR(MAX) = NULL,      
    @Eff_Date DATETIME = NULL,      
    @SLA_TAT VARCHAR(500) = NULL,      
    @SLA_Accuracy DECIMAL(18,0) = NULL,      
    @IsStdTime INT = NULL,      
    @Std_Time VARCHAR(50) = NULL,      
    @FTE VARCHAR(500) = NULL,      
    @BulkTime INT = NULL,      
    @Audit_Billing INT = NULL,      
    @ClientSPOC_One VARCHAR(500) = NULL,      
    @ClientSPOC_Two VARCHAR(500) = NULL,      
    @ClientSPOC_Three VARCHAR(500) = NULL      
)      
AS      
BEGIN      
    SET NOCOUNT ON;      
      
    IF EXISTS (SELECT 1 FROM TBL_Activity_Master WHERE ActivityId = @ActivityId)      
    BEGIN      
        UPDATE TBL_Activity_Master      
        SET      
            PID = @PID,      
            SPID = @SPID,      
            ActivityName = @ActivityName,      
            Active = @Active,      
            UpdatedById = @UpdatedById,      
            UpdatedDate = GETDATE(),      
            Frequency = @Frequency,      
            [Description] = @Description,      
            Eff_Date = @Eff_Date,      
            SLA_TAT = @SLA_TAT,      
            SLA_Accuracy = @SLA_Accuracy,      
            IsStdTime = @IsStdTime,      
            Std_Time = @Std_Time,      
            FTE = @FTE,      
            BulkTime = @BulkTime,      
            Audit_Billing = @Audit_Billing,      
            ClientSPOC_One = @ClientSPOC_One,      
            ClientSPOC_Two = @ClientSPOC_Two,      
            ClientSPOC_Three = @ClientSPOC_Three      
        WHERE CID = @CID AND PID = @PID AND SPID = @SPID AND ActivityId = @ActivityId;      
      
        SELECT @ActivityId AS ActivityId;      
    END      
    ELSE      
    BEGIN      
        INSERT INTO TBL_Activity_Master      
        (      
            CID, PID, SPID, ActivityName, Active,      
            AddedById, AddedDate,      
            Frequency, [Description], Eff_Date,      
            SLA_TAT, SLA_Accuracy, IsStdTime, Std_Time,      
            FTE, BulkTime, Audit_Billing,      
            ClientSPOC_One, ClientSPOC_Two, ClientSPOC_Three      
        )      
        VALUES      
        (      
            @CID, @PID, @SPID, @ActivityName, @Active,      
            @AddedById, GETDATE(),      
            @Frequency, @Description, @Eff_Date,      
            @SLA_TAT, @SLA_Accuracy, @IsStdTime, @Std_Time,      
            @FTE, @BulkTime, @Audit_Billing,      
            @ClientSPOC_One, @ClientSPOC_Two, @ClientSPOC_Three      
        );      
      
        SELECT SCOPE_IDENTITY() AS ActivityId;      
    END      
END