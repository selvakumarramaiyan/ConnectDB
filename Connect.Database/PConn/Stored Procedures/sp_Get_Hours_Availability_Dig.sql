
/*
    Created By   : Jabeena J
    Created Date : 2026-12-23
    Modified     :

    Procedure    : PConn.sp_Get_Hours_Availability_Dig

    Description  :
        Retrieves active hours availability and FTE billing records
        for the selected client and year, ordered from January to December.

    Changes:
        1. Added validation for Client ID and Year.
        2. Filtered active records by client, year, and MonthId (1 to 12).
        3. Added Global Grid columns for Month, Year, Hours Available,
           and FTE Billed.
        4. Added View, Edit, and Delete actions with role-based
           visibility settings for Edit and Delete.
        5. Added a hidden Client ID filter and a numeric Year filter.
        6. Returned five result sets in order: records, total count,
           columns, actions, and filters.

    -- Sample execution for Client 3 in 2021
    EXEC [PConn].[sp_Get_Hours_Availability_Dig]
        @ClientId = 3, @Year = 2021, @Page = 1, @PageSize = 50, @Search = NULL, 
        @SortBy = 'MonthId', @SortDirection = 'asc', @Active = 1;
*/

CREATE PROCEDURE [PConn].[sp_Get_Hours_Availability_Dig]
(
    @ClientId      INT,
    @Year          INT,
    @Page          INT = 1,
    @PageSize      INT = 50,
    @Search        NVARCHAR(300) = NULL,
    @SortBy        VARCHAR(50) = 'MonthId',
    @SortDirection VARCHAR(10) = 'asc',
    @Active        BIT = 0
)
AS
BEGIN
    SET NOCOUNT ON;

    -- Validate both required inputs.
    IF @ClientId IS NULL OR @ClientId <= 0
        THROW 50001, 'Invalid Client ID.', 1;

    IF @Year IS NULL OR @Year NOT BETWEEN 1 AND 9999
        THROW 50002, 'Invalid year.', 1;

    -- Result 1 - Active monthly records for the selected client and year
    SELECT
        H.HId,
        H.MonthId,
        H.[Month],
        H.[Year],
        H.HrsAvl,
        H.FTEBilled AS FteBilled,
        H.ClientId,
        H.Active
    FROM [PConn].[TBL_Hours_Availability] AS H
    WHERE H.ClientId = @ClientId
      AND H.[Year] = @Year
      AND H.Active = 1
      AND H.MonthId BETWEEN 1 AND 12
    ORDER BY H.MonthId, H.HId;

    -- Result 2 - Total count (unpaged). Keep this immediately after Result 1.
    SELECT @@ROWCOUNT AS TotalCount;

    -- Result 3 - Global Grid columns, using the API's camelCase field names
    SELECT
        C.Field,
        C.Header,
        C.[Type],
        CAST(0 AS BIT) AS Sortable,
        CAST(NULL AS VARCHAR(50)) AS SortKey,
        C.Width,
        CAST(NULL AS VARCHAR(30)) AS DateFormat
    FROM
    (
        VALUES
            (1, 'month',     'Month',           'text',   '120px'),
            (2, 'year',      'Year',            'number', '100px'),
            (3, 'hrsAvl',    'Hours Available', 'number', '160px'),
            (4, 'fteBilled', 'FTE Billed',      'number', '130px')
    ) AS C (SortOrder, Field, Header, [Type], Width)
    ORDER BY C.SortOrder;

    -- Result 4 - Global Grid actions. Role lists follow the Production example.
    -- The API must authorize client access and each write independently.
    SELECT
        A.FieldName,
        A.Label,
        A.[Type],
        A.Method,
        A.Variant,
        A.HideWhenField,
        A.HideWhenEquals,
        A.Icon,
        A.CssClass,
        CAST(NULL AS VARCHAR(20)) AS Width,
        CAST(NULL AS VARCHAR(30)) AS DateFormat
    FROM
    (
        VALUES
            (1, 'actions', 'View', 'button', 'viewHoursAvailability',
                'default', NULL, NULL, 'pi pi-eye', 'text-center'),
            (2, 'actions', 'Edit', 'button', 'editHoursAvailability',
                'default', 'AllowedRole', '500', 'pi pi-pencil', 'text-center'),
            (3, 'actions', 'Delete', 'button', 'deleteHoursAvailability',
                'danger', 'AllowedRole', '500', 'pi pi-trash', 'text-center')
    ) AS A (SortOrder, FieldName, Label, [Type], Method, Variant,
            HideWhenField, HideWhenEquals, Icon, CssClass)
    ORDER BY A.SortOrder;

    -- Result 5 - Global Grid filters
    SELECT
        F.Field,
        F.Label,
        F.InputType,
        CAST(NULL AS VARCHAR(20)) AS [Format],
        CAST(NULL AS VARCHAR(100)) AS DropdownFunction,
        CAST(1 AS BIT) AS IsRequired,
        F.DefaultValue
    FROM
    (
        VALUES
            (1, 'clientId', 'Client', 'hidden', CONVERT(NVARCHAR(300), @ClientId)),
            (2, 'year',     'Year',   'number', CONVERT(NVARCHAR(300), @Year))
    ) AS F (SortOrder, Field, Label, InputType, DefaultValue)
    ORDER BY F.SortOrder;
END;
GO