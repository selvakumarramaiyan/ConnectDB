
/*
    Created By    : Vasudevan M
    Created Date  : 2026-11-24
    Modified Date : 2026-11-25

    Procedure     : LHub.sp_Get_TDS_VideoCertificateProgress_Dig

    Description   :
        Retrieves an employee's tracked video completion
        progress, certificate eligibility, full name,
        and latest completion date.

    Notes:
        1. Handles invalid parameters without THROW.
        2. Prevents duplicate completion counting.
        3. Returns completion date only when eligible.
        4. Preserves existing API response structure.
*/

CREATE PROCEDURE LHub.sp_Get_TDS_VideoCertificateProgress_Dig
(
    @UserId INT,
    @TrackedProcessId INT
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @RequiredCount INT = 0,
        @CompletedCount INT = 0,
        @EmployeeName NVARCHAR(250) = NULL,
        @CompletionDate DATETIME = NULL,
        @CertificateEligible BIT = 0;

    -- STEP 1: Validate input parameters.
    IF ISNULL(@UserId, 0) <= 0
       OR ISNULL(@TrackedProcessId, 0) <= 0
    BEGIN
        SELECT
            @RequiredCount AS RequiredCount,
            @CompletedCount AS CompletedCount,
            @CertificateEligible AS CertificateEligible,
            @EmployeeName AS EmployeeName,
            @CompletionDate AS CompletionDate;

        RETURN;
    END;

    -- STEP 2: Identify required tracked videos.
    SELECT DISTINCT
        M.VId
    INTO #RequiredVideos
    FROM LHub.TBL_TDS_MenuLists_Master M
    WHERE M.ProcessTraining = @TrackedProcessId
      AND M.VFlag = 1
      AND M.Active = 1
      AND NULLIF(LTRIM(RTRIM(M.VideoId)), '') IS NOT NULL;

    -- STEP 3: Calculate required video count.
    SELECT
        @RequiredCount = COUNT(*)
    FROM #RequiredVideos;

    -- STEP 4: Calculate completed video count
    -- and latest completion date.
    SELECT
        @CompletedCount = COUNT(DISTINCT VC.VId),
        @CompletionDate = MAX(VC.CompletedOn)
    FROM LHub.TBL_TDS_Video_Completion VC
    INNER JOIN #RequiredVideos RV
        ON RV.VId = VC.VId
    WHERE VC.UserId = @UserId
      AND VC.Active = 1;

    -- STEP 5: Determine certificate eligibility.
    SET @CertificateEligible =
        CASE
            WHEN @RequiredCount > 0
             AND @CompletedCount = @RequiredCount
            THEN 1
            ELSE 0
        END;

    -- STEP 6: Retrieve employee full name.
    SELECT
        @EmployeeName =
            NULLIF(
                LTRIM(RTRIM(
                    ISNULL(First_Name, '') + ' ' +
                    ISNULL(Last_Name, '')
                )),
                ''
            )
    FROM Conn.TBL_USERS_MASTERS
    WHERE User_ID = @UserId
      AND Active = 1;

    -- STEP 7: Return completion date only
    -- when the certificate is eligible.
    IF @CertificateEligible = 0
    BEGIN
        SET @CompletionDate = NULL;
    END;

    -- STEP 8: Return certificate progress.
    SELECT
        @RequiredCount AS RequiredCount,
        @CompletedCount AS CompletedCount,
        @CertificateEligible AS CertificateEligible,
        @EmployeeName AS EmployeeName,
        @CompletionDate AS CompletionDate;
END;
GO
