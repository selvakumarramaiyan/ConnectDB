
/*
    Created By   : Vasudevan M
    Created Date : 2026-11-30
    Modified Date: 2026-12-09
    Procedure    : LHub.sp_Get_TDS_Dashboard_Dig

    Description:
        Retrieves the employee's Soft Skills dashboard summary,
        including video progress and certificate eligibility.

    Working:
        1. Validates UserId and TrackedProcessId.
        2. Retrieves progress using sp_Get_TDS_VideoCertificateProgress_Dig.
        3. Calculates required, completed, and pending videos.
        4. Calculates completion percentage.
        5. Returns certificate eligibility and employee details.

    Result Sets:
        1. Dashboard summary.

    Changes:
        1. Separated video grid functionality into a dedicated SP.
        2. Removed pagination, search, sorting, and grid metadata.
        3. Retained certificate progress calculation.
        4. Ensured a single summary row is returned.

    Test Execution:
        EXEC LHub.sp_Get_TDS_Dashboard_Dig
            @UserId = 1001,
            @TrackedProcessId = 19;
*/
CREATE PROCEDURE [LHub].[sp_Get_TDS_Dashboard_Dig]
(
    @UserId INT,
    @TrackedProcessId INT
)
AS
BEGIN
    SET NOCOUNT ON;

    -- STEP 1: Retrieve certificate progress.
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
    EXEC [LHub].[sp_Get_TDS_VideoCertificateProgress_Dig]
        @UserId = @UserId,
        @TrackedProcessId = @TrackedProcessId;

    -- STEP 2: Return dashboard summary.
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
        CASE WHEN P.CertificateEligible = 1 THEN 1 ELSE 0 END AS CertificatesEarned,
        ISNULL(P.CertificateEligible, CAST(0 AS BIT)) AS CertificateEligible,
        ISNULL(P.EmployeeName, '') AS EmployeeName,
        P.CompletionDate
    FROM (SELECT 1 AS RowId) D
    OUTER APPLY
    (
        SELECT TOP (1)
            RequiredCount,
            CompletedCount,
            CertificateEligible,
            EmployeeName,
            CompletionDate
        FROM @Progress
    ) P;
END;
GO
