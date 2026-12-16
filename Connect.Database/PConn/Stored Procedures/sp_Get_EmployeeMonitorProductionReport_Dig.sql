
/*
===============================================================================
Procedure Name : [PConn].[sp_Get_EmployeeMonitorProductionReport_Dig]

Created By     : Pragadeesh
Created Date   : 2026-12-16

Description    : Retrieves Employee Monitor Production Report records
                 for the Analytics by Processor module.
                 Supports employee-wise attendance summaries and
                 daily drill-down reports, pagination (default 50,
                 maximum 200 records), searching, dynamic sorting,
                 month/year and custom date-range filtering,
                 Processor, Practice Area, Reporting Manager,
                 Shift filtering, and role-based data authorization.

                 Accessible only to SuperAdmin (500), Client (503),
                 and Manager (505).

Table Used     :
                 [PConn].[TBL_Attendance_History]
                 [Conn].[TBL_USER_CLIENT_ASSIGN]
                 [Conn].[TBL_USERS_MASTERS]

Parameters     :
                 @ReportType, @LoggedInUserId, @RoleId,
                 @EmployeeUserId, @Month, @Year,
                 @FromDate, @ToDate, @ProcessorId,
                 @PracticeAreaId, @ReportingManagerId,
                 @Shift, @Search, @SortBy,
                 @SortDirection, @Page, @PageSize

Result Sets    :
                 1. Paginated records; Summary also appends the TOTAL row.
                 2. Total record count only (compatible with PagedResponseDto<T>).
                 3. Grid column configuration.
                 4. Processor hyperlink action for Summary only; Detail returns zero rows.
                 5. Empty grid filter result set (both modes).

Notes          : @ReportType = 'Summary' returns employee-wise
                 attendance and productivity summaries.

                 @ReportType = 'Detail' returns daily attendance
                 and productivity records for the selected employee.

                 The TOTAL row uses UserID=0 and must not open a hyperlink.
                 Verify the legacy table schemas and client
                 assignment mapping before deployment.

-- Test execution scripts are provided after the procedure body.
===============================================================================
*/

CREATE PROCEDURE [PConn].[sp_Get_EmployeeMonitorProductionReport_Dig]
    @ReportType VARCHAR(10) = 'Summary',
    @LoggedInUserId INT,
    @RoleId VARCHAR(10),
    @EmployeeUserId INT = NULL,
    @Month INT = NULL,
    @Year INT = NULL,
    @FromDate DATE = NULL,
    @ToDate DATE = NULL,
    @ProcessorId INT = NULL,
    @PracticeAreaId INT = NULL,
    @ReportingManagerId INT = NULL,
    @Shift VARCHAR(50) = NULL,
    @Search NVARCHAR(250) = NULL,
    @SortBy VARCHAR(30) = 'Name',
    @SortDirection VARCHAR(4) = 'ASC',
    @Page INT = 1,
    @PageSize INT = 50
AS
BEGIN
    SET NOCOUNT ON;

    -- STEP 1: validation and date-window normalization
    IF @RoleId IS NULL OR @RoleId NOT IN ('500','503','505') THROW 51001, 'Employee Monitor access denied.', 1;
    IF ISNULL(@LoggedInUserId,0) <= 0 THROW 51002, 'Invalid logged-in user.', 1;
    IF @ReportType IS NULL OR @ReportType NOT IN ('Summary','Detail') THROW 51003, 'Invalid report type.', 1;
    IF @ReportType = 'Detail' AND ISNULL(@EmployeeUserId,0) <= 0 THROW 51004, 'Employee User ID is required.', 1;
    IF @Page IS NULL OR @Page < 1 OR @PageSize IS NULL OR @PageSize NOT BETWEEN 1 AND 200 THROW 51005, 'Invalid pagination.', 1;
    IF (@Month IS NOT NULL AND @Month NOT BETWEEN 1 AND 12)
      OR (@Year IS NOT NULL AND @Year NOT BETWEEN 1900 AND 9999)
      THROW 51006, 'Invalid month/year.', 1;
    IF @FromDate IS NULL AND @ToDate IS NOT NULL SET @FromDate = @ToDate;
    IF @ToDate IS NULL AND @FromDate IS NOT NULL SET @ToDate = @FromDate;
    IF @FromDate IS NULL
    BEGIN
        SET @Month = COALESCE(@Month,MONTH(GETDATE()));
        SET @Year = COALESCE(@Year,YEAR(GETDATE()));
        SET @FromDate = DATEFROMPARTS(@Year,@Month,1);
        SET @ToDate = EOMONTH(@FromDate);
    END;
    IF @FromDate > @ToDate THROW 51007, 'From Date cannot exceed To Date.', 1;
    SET @Shift = NULLIF(LTRIM(RTRIM(@Shift)), '');
    SET @Search = NULLIF(LTRIM(RTRIM(@Search)), '');
    SET @SortDirection = CASE WHEN UPPER(@SortDirection)='DESC' THEN 'DESC' ELSE 'ASC' END;
    IF @SortBy IS NULL OR @SortBy NOT IN ('Name','MonthYear','TotalTime','OfficeTime','ProductivityPercent','Date')
        SET @SortBy = 'Name';

    -- STEP 2: role-based employee scope, always rechecked for detail requests.
    CREATE TABLE #AuthorizedUsers (UserID INT NOT NULL PRIMARY KEY);
    IF @RoleId = '500'
    BEGIN
        INSERT INTO #AuthorizedUsers(UserID)
        SELECT DISTINCT H.UserID FROM PConn.TBL_Attendance_History H
        WHERE H.UserID IS NOT NULL AND H.Active = 1;
    END
    ELSE IF @RoleId = '503'
    BEGIN
        -- Client users only see employees with a shared ACTIVE client assignment.
        -- Verify this legacy table's target schema during CONNECT deployment.
        INSERT INTO #AuthorizedUsers(UserID)
        SELECT DISTINCT A.UserID
        FROM Conn.TBL_USER_CLIENT_ASSIGN A
        WHERE A.Active = 1
          AND EXISTS (
                SELECT 1 FROM Conn.TBL_USER_CLIENT_ASSIGN Caller
                WHERE Caller.UserID = @LoggedInUserId AND Caller.Active = 1
                  AND Caller.ClientID = A.ClientID);
    END
    ELSE
    BEGIN
        ;WITH Hierarchy AS
        (
            SELECT U.User_ID, CAST('/' + CAST(U.User_ID AS VARCHAR(20)) + '/' AS VARCHAR(MAX)) AS Path
            FROM Conn.TBL_USERS_MASTERS U
            WHERE U.User_ID = @LoggedInUserId AND U.Active = 1
            UNION ALL
            SELECT C.User_ID,
                   CAST(H.Path + CAST(C.User_ID AS VARCHAR(20)) + '/' AS VARCHAR(MAX))
            FROM Conn.TBL_USERS_MASTERS C
            INNER JOIN Hierarchy H ON C.Reporting_manager = H.User_ID
            WHERE C.Active = 1 AND CHARINDEX('/' + CAST(C.User_ID AS VARCHAR(20)) + '/', H.Path)=0
        )
        INSERT INTO #AuthorizedUsers(UserID)
        SELECT DISTINCT User_ID FROM Hierarchy OPTION (MAXRECURSION 32767);
    END;

    IF @ReportType = 'Detail' AND NOT EXISTS (SELECT 1 FROM #AuthorizedUsers WHERE UserID = @EmployeeUserId)
        THROW 51008, 'Employee report access denied.', 1;

    -- STEP 3: Optional manager filter can narrow, never expand, authorized scope.
    IF @ReportingManagerId IS NOT NULL
    BEGIN
        ;WITH ManagerHierarchy AS
        (
            SELECT U.User_ID, CAST('/' + CAST(U.User_ID AS VARCHAR(20)) + '/' AS VARCHAR(MAX)) AS Path
            FROM Conn.TBL_USERS_MASTERS U
            WHERE U.User_ID = @ReportingManagerId AND U.Active=1
            UNION ALL
            SELECT C.User_ID, CAST(M.Path + CAST(C.User_ID AS VARCHAR(20)) + '/' AS VARCHAR(MAX))
            FROM Conn.TBL_USERS_MASTERS C
            JOIN ManagerHierarchy M ON C.Reporting_manager=M.User_ID
            WHERE C.Active=1 AND CHARINDEX('/' + CAST(C.User_ID AS VARCHAR(20)) + '/', M.Path)=0
        )
        SELECT DISTINCT User_ID INTO #ManagerUsers FROM ManagerHierarchy OPTION (MAXRECURSION 32767);
        DELETE AU FROM #AuthorizedUsers AU
        WHERE NOT EXISTS (SELECT 1 FROM #ManagerUsers MU WHERE MU.User_ID=AU.UserID AND MU.User_ID<>@ReportingManagerId);
        DROP TABLE #ManagerUsers;
    END;

    -- STEP 4: Parse attendance strings safely, once. Date is NVARCHAR in legacy table.
    SELECT H.UID, H.UserID, H.EmployeeID, H.Name, H.Practice_Area,
           H.PA, H.ShiftType, H.DOJ,
           D.AttendanceDate,
           CAST(H.Productivity AS DECIMAL(18,4)) AS Productivity,
           CAST(H.TotalTimeMinutes AS DECIMAL(18,4)) AS TotalTimeMinutes,
           CAST(H.OfficeTimeMinutes AS DECIMAL(18,4)) AS OfficeTimeMinutes,
           CAST(H.TotalTimeHours AS DECIMAL(18,8)) AS TotalTimeHours,
           CAST(H.OfficeTimeHours AS DECIMAL(18,8)) AS OfficeTimeHours
    INTO #Attendance
    FROM PConn.TBL_Attendance_History H
    CROSS APPLY (SELECT COALESCE(TRY_CONVERT(DATE,H.[Date],23), TRY_CONVERT(DATE,H.[Date],103),
                                 TRY_CONVERT(DATE,H.[Date],101), TRY_CONVERT(DATE,H.[Date])) AS AttendanceDate) D
    WHERE H.Active=1 AND H.UserID IS NOT NULL
      AND EXISTS (SELECT 1 FROM #AuthorizedUsers AU WHERE AU.UserID=H.UserID)
      AND D.AttendanceDate >= @FromDate AND D.AttendanceDate <= @ToDate
      AND (@ProcessorId IS NULL OR H.UserID=@ProcessorId)
      AND (@PracticeAreaId IS NULL OR H.PA=@PracticeAreaId)
      AND (@Shift IS NULL OR H.ShiftType=@Shift)
      AND (@ReportType='Summary' OR H.UserID=@EmployeeUserId)
      AND (@Search IS NULL OR H.Name LIKE '%' + @Search + '%'
           OR H.EmployeeID LIKE '%' + @Search + '%');

    IF @ReportType='Summary'
    BEGIN
        SELECT H.UserID, MAX(H.Name) AS Name, MAX(H.EmployeeID) AS EmployeeID,
               MAX(H.Practice_Area) AS PracticeArea, MAX(H.ShiftType) AS ShiftType,
               CAST(DATEDIFF(DAY, MAX(H.DOJ), GETDATE())/365.25 AS DECIMAL(10,1)) AS Tenure,
               RIGHT('0'+CAST(MONTH(H.AttendanceDate) AS VARCHAR(2)),2) + '-' + CAST(YEAR(H.AttendanceDate) AS VARCHAR(4)) AS MonthYear,
               DATEFROMPARTS(YEAR(H.AttendanceDate),MONTH(H.AttendanceDate),1) AS MonthSortDate,
               CAST(ROUND(AVG(H.Productivity),2) AS DECIMAL(10,2)) AS ProductivityPercent,
               CAST(ROUND(SUM(H.TotalTimeMinutes)/60.0,2) AS DECIMAL(18,2)) AS TotalTime,
               CAST(ROUND(SUM(H.OfficeTimeMinutes)/60.0,2) AS DECIMAL(18,2)) AS OfficeTime
        INTO #Summary
        FROM #Attendance H
        GROUP BY H.UserID, YEAR(H.AttendanceDate), MONTH(H.AttendanceDate);

        -- RESULT 1: paginated employees followed by the overall TOTAL row.
        -- Preserve dynamic sorting and original page order with ROW_NUMBER.
        ;WITH OrderedSummary AS
        (
            SELECT S.*,
                   ROW_NUMBER() OVER (ORDER BY
                       CASE WHEN @SortBy='Name' AND @SortDirection='ASC' THEN S.Name END ASC,
                       CASE WHEN @SortBy='Name' AND @SortDirection='DESC' THEN S.Name END DESC,
                       CASE WHEN @SortBy='MonthYear' AND @SortDirection='ASC' THEN S.MonthSortDate END ASC,
                       CASE WHEN @SortBy='MonthYear' AND @SortDirection='DESC' THEN S.MonthSortDate END DESC,
                       CASE WHEN @SortBy='TotalTime' AND @SortDirection='ASC' THEN S.TotalTime END ASC,
                       CASE WHEN @SortBy='TotalTime' AND @SortDirection='DESC' THEN S.TotalTime END DESC,
                       CASE WHEN @SortBy='OfficeTime' AND @SortDirection='ASC' THEN S.OfficeTime END ASC,
                       CASE WHEN @SortBy='OfficeTime' AND @SortDirection='DESC' THEN S.OfficeTime END DESC,
                       CASE WHEN @SortBy='ProductivityPercent' AND @SortDirection='ASC' THEN S.ProductivityPercent END ASC,
                       CASE WHEN @SortBy='ProductivityPercent' AND @SortDirection='DESC' THEN S.ProductivityPercent END DESC,
                       S.UserID ASC, S.MonthSortDate ASC) AS RowNumber
            FROM #Summary S
        )
        SELECT UserID, Name, EmployeeID, PracticeArea, ShiftType, Tenure, MonthYear,
               ProductivityPercent, TotalTime, OfficeTime
        FROM
        (
            SELECT 0 AS IsTotal, RowNumber AS DisplayOrder,
                   UserID, Name, EmployeeID, PracticeArea, ShiftType, Tenure,
                   MonthYear, ProductivityPercent, TotalTime, OfficeTime
            FROM OrderedSummary
            WHERE RowNumber BETWEEN
                  (CONVERT(BIGINT, @Page) - 1) * @PageSize + 1
                  AND CONVERT(BIGINT, @Page) * @PageSize

            UNION ALL

            SELECT 1 AS IsTotal, CAST(9223372036854775807 AS BIGINT) AS DisplayOrder,
                   0 AS UserID, CAST('TOTAL' AS NVARCHAR(500)) AS Name,
                   CAST(NULL AS NVARCHAR(50)) AS EmployeeID,
                   CAST(NULL AS NVARCHAR(300)) AS PracticeArea,
                   CAST(NULL AS VARCHAR(50)) AS ShiftType,
                   CAST(NULL AS DECIMAL(10,1)) AS Tenure,
                   CAST(NULL AS VARCHAR(7)) AS MonthYear,
                   CAST(CASE WHEN COALESCE(SUM(TotalTimeMinutes),0) > 0
                        THEN 100.0 * COALESCE(SUM(OfficeTimeMinutes),0) / SUM(TotalTimeMinutes)
                        ELSE 0 END AS DECIMAL(10,2)) AS ProductivityPercent,
                   CAST(COALESCE(SUM(TotalTimeMinutes),0)/60.0 AS DECIMAL(18,2)) AS TotalTime,
                   CAST(COALESCE(SUM(OfficeTimeMinutes),0)/60.0 AS DECIMAL(18,2)) AS OfficeTime
            FROM #Attendance
        ) R
        ORDER BY IsTotal, DisplayOrder;

        -- RESULT 2: normal paginated record count; footer is NOT included.
        SELECT COUNT(1) AS TotalCount FROM #Summary;

        SELECT Field,Header,Type,Sortable,SortKey FROM (VALUES
         ('name','Processor','link',1,'Name'),('tenure','Tenure (Years)','number',0,NULL),
         ('shiftType','Shift','text',0,NULL),('employeeID','Employee ID','text',0,NULL),
         ('monthYear','Date','text',1,'MonthYear'),('productivityPercent','Productivity (%)','number',1,'ProductivityPercent'),
         ('totalTime','Total Hrs','number',1,'TotalTime'),('officeTime','Production Hrs','number',1,'OfficeTime'),
         ('practiceArea','Practice Area','text',0,NULL)) C(Field,Header,Type,Sortable,SortKey);
        -- RESULT 4: only the Processor name is a clickable hyperlink on Summary.
        SELECT
            A.FieldName, A.Label, A.Type, A.Method, A.Variant,
            A.HideWhenField, A.HideWhenEquals, A.Icon,
            A.CssClass, A.Width, A.DateFormat
        FROM (VALUES
            (CAST('name' AS VARCHAR(50)), CAST('Processor' AS VARCHAR(100)),
             CAST('link' AS VARCHAR(30)), CAST('openEmployeeMonitorDetails' AS VARCHAR(100)),
             CAST(NULL AS VARCHAR(30)), CAST(NULL AS VARCHAR(100)),
             CAST(NULL AS INT), CAST('pi pi-external-link' AS VARCHAR(100)),
             CAST('text-center' AS VARCHAR(100)), CAST('150px' AS VARCHAR(30)),
             CAST(NULL AS VARCHAR(30)))
        ) A(FieldName, Label, Type, Method, Variant, HideWhenField,
            HideWhenEquals, Icon, CssClass, Width, DateFormat)
        WHERE @ReportType = 'Summary';
    END
    ELSE
    BEGIN
        
    -- RESULT 1: Detail Records + Final TOTAL Row

    SELECT
        UID,
        UserID,
        Name,
        EmployeeID,
        CAST(
            DATEDIFF(DAY, DOJ, GETDATE()) / 365.25
            AS DECIMAL(10,1)
        ) AS Tenure,
        ShiftType,
        AttendanceDate AS [Date],
        Productivity,
        TotalTimeHours,
        OfficeTimeHours
    INTO #Details
    FROM #Attendance;


    -- Paginated detail records
    SELECT
        ROW_NUMBER() OVER (
            ORDER BY
                CASE WHEN @SortDirection = 'DESC'
                    THEN [Date] END DESC,
                CASE WHEN @SortDirection <> 'DESC'
                    THEN [Date] END ASC,
                UID ASC
        ) AS DisplayOrder,
        *
    INTO #PagedDetails
    FROM #Details;


    -- Return records + TOTAL at the end
    SELECT
        UID,
        UserID,
        Name,
        EmployeeID,
        Tenure,
        ShiftType,
        [Date],
        CAST(ROUND(Productivity, 2) AS DECIMAL(18,2)) AS Productivity,
        CAST(ROUND(TotalTimeHours, 2) AS DECIMAL(18,2)) AS TotalTimeHours,
        CAST(ROUND(OfficeTimeHours, 2) AS DECIMAL(18,2)) AS OfficeTimeHours
    FROM
    (
        -- Detail records
        SELECT
            0 AS IsTotal,
            DisplayOrder,
            UID,
            UserID,
            Name,
            EmployeeID,
            Tenure,
            ShiftType,
            [Date],
            Productivity,
            TotalTimeHours,
            OfficeTimeHours
        FROM #PagedDetails
        WHERE DisplayOrder BETWEEN
            ((CONVERT(BIGINT, @Page) - 1) * @PageSize + 1)
            AND (CONVERT(BIGINT, @Page) * @PageSize)

        UNION ALL

        -- Final TOTAL row
        SELECT
            1 AS IsTotal,
            CAST(9223372036854775807 AS BIGINT) AS DisplayOrder,
            0 AS UID,
            0 AS UserID,
            'TOTAL' AS Name,
            NULL AS EmployeeID,
            NULL AS Tenure,
            NULL AS ShiftType,
            NULL AS [Date],


        -- TOTAL Productivity - 2 decimal places
        CAST(
            ROUND(
                CASE
                    WHEN COALESCE(SUM(TotalTimeHours), 0) > 0
                    THEN 100.0 * SUM(OfficeTimeHours)
                         / SUM(TotalTimeHours)
                    ELSE 0
                END, 2
            ) AS DECIMAL(18,2)
        ) AS Productivity,

        -- TOTAL Hours - 2 decimal places
        CAST(
            ROUND(COALESCE(SUM(TotalTimeHours), 0), 2)
            AS DECIMAL(18,2)
        ) AS TotalTimeHours,

        -- Production Hours - 2 decimal places
        CAST(
            ROUND(COALESCE(SUM(OfficeTimeHours), 0), 2)
            AS DECIMAL(18,2)
        ) AS OfficeTimeHours

        FROM #Details
    ) AS Result
    ORDER BY IsTotal, DisplayOrder;

    
    -- RESULT 2: Total Count (excluding TOTAL row)
    SELECT COUNT(1) AS TotalCount
    FROM #Details;


    -- RESULT 3: Detail Grid Columns
    SELECT
        Field,
        Header,
        Type,
        Sortable,
        SortKey
    FROM
    (
        VALUES
            ('name', 'Employee Name', 'text', 0, NULL),
            ('tenure', 'Tenure (Years)', 'number', 0, NULL),
            ('shiftType', 'Shift', 'text', 0, NULL),
            ('employeeID', 'Employee ID', 'text', 0, NULL),
            ('date', 'Date', 'date', 1, 'Date'),
            ('productivity', 'Productivity (%)', 'number', 0, NULL),
            ('totalTimeHours', 'Total Hrs', 'number', 0, NULL),
            ('officeTimeHours', 'Production Hrs', 'number', 0, NULL)
    ) C(Field, Header, Type, Sortable, SortKey);


    -- RESULT 4: Grid Actions - No records for Detail
    SELECT
        CAST(NULL AS VARCHAR(50)) AS FieldName,
        CAST(NULL AS VARCHAR(100)) AS Label,
        CAST(NULL AS VARCHAR(30)) AS Type,
        CAST(NULL AS VARCHAR(100)) AS Method,
        CAST(NULL AS VARCHAR(30)) AS Variant,
        CAST(NULL AS VARCHAR(100)) AS HideWhenField,
        CAST(NULL AS INT) AS HideWhenEquals,
        CAST(NULL AS VARCHAR(100)) AS Icon,
        CAST(NULL AS VARCHAR(100)) AS CssClass,
        CAST(NULL AS VARCHAR(30)) AS Width,
        CAST(NULL AS VARCHAR(30)) AS DateFormat
    WHERE 1 = 0; 
    END;
   
    -- RESULT 5: no dynamic grid filters required for Summary or Detail.
    -- Retain an empty fifth result set for the Dapper QueryMultiple reader.
    SELECT
        CAST(NULL AS NVARCHAR(100)) AS Field,
        CAST(NULL AS NVARCHAR(100)) AS Label,
        CAST(NULL AS NVARCHAR(30)) AS InputType,
        CAST(NULL AS NVARCHAR(20)) AS Format,
        CAST(NULL AS NVARCHAR(100)) AS DropdownFunction,
        CAST(NULL AS BIT) AS IsRequired,
        CAST(NULL AS NVARCHAR(100)) AS DefaultValue
    WHERE 1 = 0;
END;