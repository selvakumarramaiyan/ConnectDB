CREATE   PROCEDURE dbo.sp_GetUserTimeSpendDetails
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;

    -- Result Set 1: User Master
    SELECT
        User_ID AS UserId,
        Username,
        First_Name AS FirstName,
        Last_Name AS LastName,
        Title,
        Email,
        Phone,
        Reporting_manager AS ReportingManager,
        Is_Manager AS IsManager,
        Notification_Email AS NotificationEmail,
        Role_Id AS RoleId,
        Active,
        Location,
        PerUnit,
        PA,
        DOJ,
        ShiftType,
        SuperManager,
        IsMIS,
        Entity,
        IsSPLI,
        RoleName
    FROM dbo.TBL_USERS_MASTERS
    WHERE User_ID = @UserId;

    -- Result Set 2: User Time Spend
    SELECT
        UniqueId,
        VId,
        UserId,
        Training,
        Module,
        SubModule,
        SubProcess,
        ParentId,
        VideoLastDate,
        VideoTimeSpend,
        TestLastDate,
        TestTimeSpend,
        TotalTimeSpend,
        Active
    FROM dbo.TBL_Users_TimeSpend
    WHERE UserId = @UserId
    ORDER BY UniqueId DESC;
END;