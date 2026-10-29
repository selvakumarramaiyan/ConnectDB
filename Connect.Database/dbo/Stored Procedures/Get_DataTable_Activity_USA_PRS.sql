/*==========================================================================================       
Author:        CreateDate/MofidiedDate  Description    
Renish Vekariya   07-05-2023            Dashboard Solid details  
    
exec [Get_DataTable_Activity_USA_PRS] '2022',29
============================================================================================*/    
CREATE PROCEDURE [dbo].[Get_DataTable_Activity_USA_PRS]
	@Year nvarchar(50),
	@ClientId int = 0
AS
BEGIN
	
	SET NOCOUNT ON;

	CREATE table #tempTask(Task_Type nvarchar(50),CompiledId nvarchar(50), Jan float,Feb float,Mar float,Apr float,
	May float,Jun float,Jul float,Aug float,Sep float,Oct float,Nov float,
	[Dec] float,YTD float)

	INSERT INTO #tempTask(Task_Type,CompiledId)
    select distinct(Task_Type),0 from  [tbl_PRS_Details] where Client_ID=@ClientId and YEAR(Processed_date) = @Year and Active=1 and Task_Type!='0'

	UPDATE t
SET t.Jan = ISNULL(sub.TotalCount,0)
FROM #tempTask t
INNER JOIN (
    SELECT Task_Type, COUNT(ProductionID) AS TotalCount
    FROM [tbl_PRS_Details]
    WHERE YEAR(Processed_date) = @Year
        AND MONTH(Processed_date) = 1
        AND Client_ID = @ClientId
        AND Active = 1
    GROUP BY Task_Type
) sub ON sub.Task_Type = t.Task_Type

	UPDATE t
SET t.Feb = ISNULL(sub.TotalCount,0)
FROM #tempTask t
INNER JOIN (
    SELECT Task_Type, COUNT(ProductionID) AS TotalCount
    FROM [tbl_PRS_Details]
    WHERE YEAR(Processed_date) = @Year
        AND MONTH(Processed_date) = 2
        AND Client_ID = @ClientId
        AND Active = 1
    GROUP BY Task_Type
) sub ON sub.Task_Type = t.Task_Type


	UPDATE t
SET t.Mar = ISNULL(sub.TotalCount,0)
FROM #tempTask t
INNER JOIN (
    SELECT Task_Type, COUNT(ProductionID) AS TotalCount
    FROM [tbl_PRS_Details]
    WHERE YEAR(Processed_date) = @Year
        AND MONTH(Processed_date) = 3
        AND Client_ID = @ClientId
        AND Active = 1
    GROUP BY Task_Type
) sub ON sub.Task_Type = t.Task_Type


	UPDATE t
SET t.Apr = ISNULL(sub.TotalCount,0)
FROM #tempTask t
INNER JOIN (
    SELECT Task_Type, COUNT(ProductionID) AS TotalCount
    FROM [tbl_PRS_Details]
    WHERE YEAR(Processed_date) = @Year
        AND MONTH(Processed_date) = 4
        AND Client_ID = @ClientId
        AND Active = 1
    GROUP BY Task_Type
) sub ON sub.Task_Type = t.Task_Type

	UPDATE t
SET t.May = ISNULL(sub.TotalCount,0)
FROM #tempTask t
INNER JOIN (
    SELECT Task_Type, COUNT(ProductionID) AS TotalCount
    FROM [tbl_PRS_Details]
    WHERE YEAR(Processed_date) = @Year
        AND MONTH(Processed_date) = 5
        AND Client_ID = @ClientId
        AND Active = 1
    GROUP BY Task_Type
) sub ON sub.Task_Type = t.Task_Type

	UPDATE t
SET t.Jun = ISNULL(sub.TotalCount,0)
FROM #tempTask t
INNER JOIN (
    SELECT Task_Type, COUNT(ProductionID) AS TotalCount
    FROM [tbl_PRS_Details]
    WHERE YEAR(Processed_date) = @Year
        AND MONTH(Processed_date) = 6
        AND Client_ID = @ClientId
        AND Active = 1
    GROUP BY Task_Type
) sub ON sub.Task_Type = t.Task_Type


	UPDATE t
SET t.Jul = ISNULL(sub.TotalCount,0)
FROM #tempTask t
INNER JOIN (
    SELECT Task_Type, COUNT(ProductionID) AS TotalCount
    FROM [tbl_PRS_Details]
    WHERE YEAR(Processed_date) = @Year
        AND MONTH(Processed_date) = 7
        AND Client_ID = @ClientId
        AND Active = 1
    GROUP BY Task_Type
) sub ON sub.Task_Type = t.Task_Type

	UPDATE t
SET t.Aug = ISNULL(sub.TotalCount,0)
FROM #tempTask t
INNER JOIN (
    SELECT Task_Type, COUNT(ProductionID) AS TotalCount
    FROM [tbl_PRS_Details]
    WHERE YEAR(Processed_date) = @Year
        AND MONTH(Processed_date) = 8
        AND Client_ID = @ClientId
        AND Active = 1
    GROUP BY Task_Type
) sub ON sub.Task_Type = t.Task_Type

	UPDATE t
SET t.Sep = ISNULL(sub.TotalCount,0)
FROM #tempTask t
INNER JOIN (
    SELECT Task_Type, COUNT(ProductionID) AS TotalCount
    FROM [tbl_PRS_Details]
    WHERE YEAR(Processed_date) = @Year
        AND MONTH(Processed_date) = 9
        AND Client_ID = @ClientId
        AND Active = 1
    GROUP BY Task_Type
) sub ON sub.Task_Type = t.Task_Type

	UPDATE t
SET t.Oct = ISNULL(sub.TotalCount,0)
FROM #tempTask t
INNER JOIN (
    SELECT Task_Type, COUNT(ProductionID) AS TotalCount
    FROM [tbl_PRS_Details]
    WHERE YEAR(Processed_date) = @Year
        AND MONTH(Processed_date) = 10
        AND Client_ID = @ClientId
        AND Active = 1
    GROUP BY Task_Type
) sub ON sub.Task_Type = t.Task_Type

	UPDATE t
SET t.Nov = ISNULL(sub.TotalCount,0)
FROM #tempTask t
INNER JOIN (
    SELECT Task_Type, COUNT(ProductionID) AS TotalCount
    FROM [tbl_PRS_Details]
    WHERE YEAR(Processed_date) = @Year
        AND MONTH(Processed_date) = 11
        AND Client_ID = @ClientId
        AND Active = 1
    GROUP BY Task_Type
) sub ON sub.Task_Type = t.Task_Type

	UPDATE t
SET t.[Dec] = ISNULL(sub.TotalCount,0)
FROM #tempTask t
INNER JOIN (
    SELECT Task_Type, COUNT(ProductionID) AS TotalCount
    FROM [tbl_PRS_Details]
    WHERE YEAR(Processed_date) = @Year
        AND MONTH(Processed_date) = 12
        AND Client_ID = @ClientId
        AND Active = 1
    GROUP BY Task_Type
) sub ON sub.Task_Type = t.Task_Type

	
	Update #tempTask Set YTD = (
	ISNULL(round(Jan,2),0)+
	ISNULL(round(Feb,2),0)+
	ISNULL(round(Mar,2),0)+
	ISNULL(round(Apr,2),0)+
	ISNULL(round(May,2),0)+
	ISNULL(round(Jun,2),0)+
	ISNULL(round(Jul,2),0)+
	ISNULL(round(Aug,2),0)+
	ISNULL(round(Sep,2),0)+
	ISNULL(round(Oct,2),0)+
	ISNULL(round(Nov,2),0)+
	ISNULL(round([Dec],2),0)
	)
	
	

INSERT INTO #tempTask(Task_Type,CompiledId, Jan ,Feb ,Mar ,Apr ,
	May ,Jun ,Jul ,Aug ,Sep ,Oct ,Nov ,
	[Dec],YTD)
Select 'TOTAL UNITS',
0,
SUM(Jan),
SUM(Feb) ,
SUM(Mar) ,
SUM(Apr) ,
SUM(May) ,
SUM(Jun) ,
SUM(Jul) ,
SUM(Aug) ,
SUM(Sep) ,
SUM(Oct) ,
SUM(Nov) ,
SUM([Dec]),
SUM(YTD) from #tempTask

	Select Task_Type as 'Unit Processed',CompiledId,Isnull(Jan,0) as Jan ,Isnull(Feb,0) as Feb ,Isnull(Mar,0) as Mar ,Isnull(Apr,0) as Apr ,
	Isnull(May,0) as May ,Isnull(Jul,0) as Jun ,Isnull(Jul,0) as Jul ,Isnull(Aug,0) as Aug ,Isnull(Sep,0) as Sep ,Isnull(Oct,0) as Oct ,Isnull(Nov,0) as Nov ,
	Isnull(Dec,0) as Dec,Isnull(YTD,0) as YTD from #tempTask

	Drop table #tempTask
	
END