/*
    Created By   : Vasudevan M
    Created Date : 2026-11-30
    Modified Date: 2026-11-30
    Procedure    : LHub.sp_Get_TDS_Dashboard_Dig

    Description  :
        Retrieves the employee's Soft Skills dashboard summary
        and individual video completion details.

    Working:
        1. Validates UserId and TrackedProcessId.
        2. Retrieves progress using sp_Get_TDS_VideoCertificateProgress_Dig.
        3. Calculates required, completed, pending videos and percentage.
        4. Retrieves active training videos for the tracked process.
        5. Matches completed videos for the specified employee.
        6. Returns dashboard summary and video completion details.

    Changes:
        1. Fixed ambiguous column references in ORDER BY.
        2. Qualified columns using table aliases.
        3. Removed unnecessary spaces and blank lines.

    Test execution:
        EXEC LHub.sp_Get_TDS_Dashboard_Dig @UserId = 1001, @TrackedProcessId = 19;
*/
CREATE PROCEDURE LHub.sp_Get_TDS_Dashboard_Dig
(
    @UserId INT,
    @TrackedProcessId INT
)
AS
BEGIN
    SET NOCOUNT ON;

    -- STEP 1: Validate parameters.
    IF ISNULL(@UserId, 0) <= 0 OR ISNULL(@TrackedProcessId, 0) <= 0
    BEGIN
        SELECT
            CAST(0 AS INT) AS RequiredVideos,
            CAST(0 AS INT) AS CompletedVideos,
            CAST(0 AS INT) AS PendingVideos,
            CAST(0 AS DECIMAL(6,2)) AS CompletionPercentage,
            CAST(0 AS INT) AS CertificatesEarned,
            CAST(0 AS BIT) AS CertificateEligible,
            CAST('' AS NVARCHAR(300)) AS EmployeeName,
            CAST(NULL AS DATETIME) AS CompletionDate;

        SELECT
            CAST(NULL AS INT) AS VId,
            CAST(NULL AS NVARCHAR(500)) AS VideoTitle,
            CAST(NULL AS INT) AS OrderId,
            CAST(NULL AS BIT) AS IsCompleted,
            CAST(NULL AS DATETIME) AS CompletedOn
        WHERE 1 = 0;
        RETURN;
    END;

    -- STEP 2: Retrieve certificate progress.
    DECLARE @Progress TABLE
    (
        RequiredCount INT,
        CompletedCount INT,
        CertificateEligible BIT,
        EmployeeName NVARCHAR(300),
        CompletionDate DATETIME
    );

    INSERT INTO @Progress
    (
        RequiredCount,
        CompletedCount,
        CertificateEligible,
        EmployeeName,
        CompletionDate
    )
    EXEC LHub.sp_Get_TDS_VideoCertificateProgress_Dig
        @UserId = @UserId,
        @TrackedProcessId = @TrackedProcessId;

    -- STEP 3: Return dashboard summary.
    SELECT
        ISNULL(P.RequiredCount, 0) AS RequiredVideos,
        ISNULL(P.CompletedCount, 0) AS CompletedVideos,
        CASE
            WHEN ISNULL(P.RequiredCount, 0) > ISNULL(P.CompletedCount, 0)
            THEN ISNULL(P.RequiredCount, 0) - ISNULL(P.CompletedCount, 0)
            ELSE 0
        END AS PendingVideos,
        CAST(
            CASE
                WHEN ISNULL(P.RequiredCount, 0) > 0
                THEN ISNULL(P.CompletedCount, 0) * 100.0 / P.RequiredCount
                ELSE 0
            END AS DECIMAL(6,2)
        ) AS CompletionPercentage,
        CASE
            WHEN P.CertificateEligible = 1 THEN 1
            ELSE 0
        END AS CertificatesEarned,
        ISNULL(P.CertificateEligible, CAST(0 AS BIT)) AS CertificateEligible,
        ISNULL(P.EmployeeName, '') AS EmployeeName,
        P.CompletionDate
    FROM @Progress P;

    -- STEP 4: Retrieve required and completed video details.
    ;WITH RequiredVideos AS
    (
        SELECT DISTINCT
            M.VId,
            M.Training AS VideoTitle,
            M.OrderId
        FROM LHub.TBL_TDS_MenuLists_Master AS M
        WHERE M.ProcessTraining = @TrackedProcessId
          AND M.VFlag = 1
          AND M.Active = 1
          AND NULLIF(LTRIM(RTRIM(M.VideoId)), '') IS NOT NULL
    ),
    CompletedVideos AS
    (
        SELECT
            C.VId,
            MAX(C.CompletedOn) AS CompletedOn
        FROM LHub.TBL_TDS_Video_Completion AS C
        WHERE C.UserId = @UserId
          AND C.Active = 1
        GROUP BY C.VId
    )
    SELECT
        R.VId,
        ISNULL(R.VideoTitle, '') AS VideoTitle,
        ISNULL(R.OrderId, 0) AS OrderId,
        CAST(CASE WHEN C.VId IS NOT NULL THEN 1 ELSE 0 END AS BIT) AS IsCompleted,
        C.CompletedOn
    FROM RequiredVideos AS R
    LEFT JOIN CompletedVideos AS C ON R.VId = C.VId
    ORDER BY R.OrderId, R.VId;
END;
GO
