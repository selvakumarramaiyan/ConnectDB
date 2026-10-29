/*==========================================================================================       
Author:        CreateDate/MofidiedDate  Description    
Renish Vekariya   07-05-2023            Dashboard Solid details  
    
exec [Get_DataTable_AvgTimetoProcess_PRS_USA] '2022',7
============================================================================================*/    
CREATE PROCEDURE [dbo].[Get_DataTable_AvgTimetoProcess_PRS_USA]
	@Year nvarchar(50),
	@ClientId int = 0
AS
BEGIN
	
	SET NOCOUNT ON;

	CREATE table #tempTask(Task_Type nvarchar(50),Jan float,Feb float,Mar float,Apr float,
	May float,Jun float,Jul float,Aug float,Sep float,Oct float,Nov float,
	[Dec] float,YTD float)

	INSERT INTO #tempTask(Task_Type)
    select distinct(Task_Type) from  [tbl_PRS_Details] where Client_ID=@ClientId 
	and YEAR(Processed_date) = @Year and Active=1 and ISNULL(Task_Type,'0') <> '0'

	CREATE TABLE #TotalMinute(Task_Type varchar(max) ,TotalMin int)
	CREATE TABLE #TotalProspect(Task_Type varchar(max) ,TotalPros int)


	INSERT INTO #TotalMinute(Task_Type,TotalMin)
	Select Task_Type, sum(Process_Min)  TotalMin
    FROM [tbl_PRS_Details]
    WHERE YEAR(Processed_date) = @Year
        AND MONTH(Processed_date) = 1
        AND Client_ID = @ClientId
        AND Active = 1 
		group by Task_Type
	
	INSERT INTO #TotalProspect(Task_Type,TotalPros)
	Select Task_Type, COUNT(ProductionID)  
	FROM [tbl_PRS_Details]
    WHERE YEAR(Processed_date) = @Year
        AND MONTH(Processed_date) = 1
        AND Client_ID =@ClientId
        AND Active = 1 
		group by Task_Type

	UPDATE t
SET t.Jan = ISNULL(sub.Result,0)
FROM #tempTask t
INNER JOIN (
   Select #tempTask.Task_Type,(#TotalMinute.TotalMin / #TotalProspect.TotalPros) as Result from #tempTask
	INNER JOIN #TotalMinute on #TotalMinute.Task_Type = #tempTask.Task_Type
	INNER JOIN #TotalProspect on #TotalProspect.Task_Type = #tempTask.Task_Type
) sub ON sub.Task_Type = t.Task_Type

truncate table #TotalMinute
truncate table #TotalProspect

INSERT INTO #TotalMinute(Task_Type,TotalMin)
Select Task_Type, sum(Process_Min)  TotalMin
    FROM [tbl_PRS_Details]
    WHERE YEAR(Processed_date) = @Year
        AND MONTH(Processed_date) = 2
        AND Client_ID = @ClientId
        AND Active = 1 
		group by Task_Type
		
	INSERT INTO #TotalProspect(Task_Type,TotalPros)
	Select Task_Type, COUNT(ProductionID)  TotalPros
	FROM [tbl_PRS_Details]
    WHERE YEAR(Processed_date) = @Year
        AND MONTH(Processed_date) = 2
        AND Client_ID =@ClientId
        AND Active = 1 
		group by Task_Type

			UPDATE t
SET t.Feb = ISNULL(sub.Result,0)
FROM #tempTask t
INNER JOIN (
   Select #tempTask.Task_Type,(#TotalMinute.TotalMin / #TotalProspect.TotalPros) as Result from #tempTask
	INNER JOIN #TotalMinute on #TotalMinute.Task_Type = #tempTask.Task_Type
	INNER JOIN #TotalProspect on #TotalProspect.Task_Type = #tempTask.Task_Type
) sub ON sub.Task_Type = t.Task_Type


truncate table #TotalMinute
truncate table #TotalProspect

INSERT INTO #TotalMinute(Task_Type,TotalMin)
Select Task_Type, sum(Process_Min)  TotalMin
    FROM [tbl_PRS_Details]
    WHERE YEAR(Processed_date) = @Year
        AND MONTH(Processed_date) = 3
        AND Client_ID = @ClientId
        AND Active = 1 
		group by Task_Type
		
	INSERT INTO #TotalProspect(Task_Type,TotalPros)
	Select Task_Type, COUNT(ProductionID)  TotalPros
	FROM [tbl_PRS_Details]
    WHERE YEAR(Processed_date) = @Year
        AND MONTH(Processed_date) = 3
        AND Client_ID =@ClientId
        AND Active = 1 
		group by Task_Type

			UPDATE t
SET t.Mar = ISNULL(sub.Result,0)
FROM #tempTask t
INNER JOIN (
   Select #tempTask.Task_Type,(#TotalMinute.TotalMin / #TotalProspect.TotalPros) as Result from #tempTask
	INNER JOIN #TotalMinute on #TotalMinute.Task_Type = #tempTask.Task_Type
	INNER JOIN #TotalProspect on #TotalProspect.Task_Type = #tempTask.Task_Type
) sub ON sub.Task_Type = t.Task_Type

truncate table #TotalMinute
truncate table #TotalProspect

INSERT INTO #TotalMinute(Task_Type,TotalMin)
Select Task_Type, sum(Process_Min)  TotalMin
    FROM [tbl_PRS_Details]
    WHERE YEAR(Processed_date) = @Year
        AND MONTH(Processed_date) = 4
        AND Client_ID = @ClientId
        AND Active = 1 
		group by Task_Type
		
	INSERT INTO #TotalProspect(Task_Type,TotalPros)
	Select Task_Type, COUNT(ProductionID)  TotalPros
	FROM [tbl_PRS_Details]
    WHERE YEAR(Processed_date) = @Year
        AND MONTH(Processed_date) = 4
        AND Client_ID =@ClientId
        AND Active = 1 
		group by Task_Type

			UPDATE t
SET t.Apr = ISNULL(sub.Result,0)
FROM #tempTask t
INNER JOIN (
   Select #tempTask.Task_Type,(#TotalMinute.TotalMin / #TotalProspect.TotalPros) as Result from #tempTask
	INNER JOIN #TotalMinute on #TotalMinute.Task_Type = #tempTask.Task_Type
	INNER JOIN #TotalProspect on #TotalProspect.Task_Type = #tempTask.Task_Type
) sub ON sub.Task_Type = t.Task_Type

	
	truncate table #TotalMinute
truncate table #TotalProspect

INSERT INTO #TotalMinute(Task_Type,TotalMin)
Select Task_Type, sum(Process_Min)  TotalMin
    FROM [tbl_PRS_Details]
    WHERE YEAR(Processed_date) = @Year
        AND MONTH(Processed_date) = 5
        AND Client_ID = @ClientId
        AND Active = 1 
		group by Task_Type
		
	INSERT INTO #TotalProspect(Task_Type,TotalPros)
	Select Task_Type, COUNT(ProductionID)  TotalPros
	FROM [tbl_PRS_Details]
    WHERE YEAR(Processed_date) = @Year
        AND MONTH(Processed_date) = 5
        AND Client_ID =@ClientId
        AND Active = 1 
		group by Task_Type

			UPDATE t
SET t.May = ISNULL(sub.Result,0)
FROM #tempTask t
INNER JOIN (
   Select #tempTask.Task_Type,(#TotalMinute.TotalMin / #TotalProspect.TotalPros) as Result from #tempTask
	INNER JOIN #TotalMinute on #TotalMinute.Task_Type = #tempTask.Task_Type
	INNER JOIN #TotalProspect on #TotalProspect.Task_Type = #tempTask.Task_Type
) sub ON sub.Task_Type = t.Task_Type


truncate table #TotalMinute
truncate table #TotalProspect

INSERT INTO #TotalMinute(Task_Type,TotalMin)
Select Task_Type, sum(Process_Min)  TotalMin
    FROM [tbl_PRS_Details]
    WHERE YEAR(Processed_date) = @Year
        AND MONTH(Processed_date) = 6
        AND Client_ID = @ClientId
        AND Active = 1 
		group by Task_Type
		
	INSERT INTO #TotalProspect(Task_Type,TotalPros)
	Select Task_Type, COUNT(ProductionID)  TotalPros
	FROM [tbl_PRS_Details]
    WHERE YEAR(Processed_date) = @Year
        AND MONTH(Processed_date) = 6
        AND Client_ID =@ClientId
        AND Active = 1 
		group by Task_Type

			UPDATE t
SET t.Jun = ISNULL(sub.Result,0)
FROM #tempTask t
INNER JOIN (
   Select #tempTask.Task_Type,(#TotalMinute.TotalMin / #TotalProspect.TotalPros) as Result from #tempTask
	INNER JOIN #TotalMinute on #TotalMinute.Task_Type = #tempTask.Task_Type
	INNER JOIN #TotalProspect on #TotalProspect.Task_Type = #tempTask.Task_Type
) sub ON sub.Task_Type = t.Task_Type

truncate table #TotalMinute
truncate table #TotalProspect

INSERT INTO #TotalMinute(Task_Type,TotalMin)
Select Task_Type, sum(Process_Min)  TotalMin
    FROM [tbl_PRS_Details]
    WHERE YEAR(Processed_date) = @Year
        AND MONTH(Processed_date) = 7
        AND Client_ID = @ClientId
        AND Active = 1 
		group by Task_Type
		
	INSERT INTO #TotalProspect(Task_Type,TotalPros)
	Select Task_Type, COUNT(ProductionID)  TotalPros
	FROM [tbl_PRS_Details]
    WHERE YEAR(Processed_date) = @Year
        AND MONTH(Processed_date) = 7
        AND Client_ID =@ClientId
        AND Active = 1 
		group by Task_Type

			UPDATE t
SET t.Jul = ISNULL(sub.Result,0)
FROM #tempTask t
INNER JOIN (
   Select #tempTask.Task_Type,(#TotalMinute.TotalMin / #TotalProspect.TotalPros) as Result from #tempTask
	INNER JOIN #TotalMinute on #TotalMinute.Task_Type = #tempTask.Task_Type
	INNER JOIN #TotalProspect on #TotalProspect.Task_Type = #tempTask.Task_Type
) sub ON sub.Task_Type = t.Task_Type

truncate table #TotalMinute
truncate table #TotalProspect

INSERT INTO #TotalMinute(Task_Type,TotalMin)
Select Task_Type, sum(Process_Min)  TotalMin
    FROM [tbl_PRS_Details]
    WHERE YEAR(Processed_date) = @Year
        AND MONTH(Processed_date) = 8
        AND Client_ID = @ClientId
        AND Active = 1 
		group by Task_Type
		
	INSERT INTO #TotalProspect(Task_Type,TotalPros)
	Select Task_Type, COUNT(ProductionID)  TotalPros
	FROM [tbl_PRS_Details]
    WHERE YEAR(Processed_date) = @Year
        AND MONTH(Processed_date) = 8
        AND Client_ID =@ClientId
        AND Active = 1 
		group by Task_Type

			UPDATE t
SET t.Aug = ISNULL(sub.Result,0)
FROM #tempTask t
INNER JOIN (
   Select #tempTask.Task_Type,(#TotalMinute.TotalMin / #TotalProspect.TotalPros) as Result from #tempTask
	INNER JOIN #TotalMinute on #TotalMinute.Task_Type = #tempTask.Task_Type
	INNER JOIN #TotalProspect on #TotalProspect.Task_Type = #tempTask.Task_Type
) sub ON sub.Task_Type = t.Task_Type


truncate table #TotalMinute
truncate table #TotalProspect

INSERT INTO #TotalMinute(Task_Type,TotalMin)
Select Task_Type, sum(Process_Min)  TotalMin
    FROM [tbl_PRS_Details]
    WHERE YEAR(Processed_date) = @Year
        AND MONTH(Processed_date) = 9
        AND Client_ID = @ClientId
        AND Active = 1 
		group by Task_Type
		
	INSERT INTO #TotalProspect(Task_Type,TotalPros)
	Select Task_Type, COUNT(ProductionID)  TotalPros
	FROM [tbl_PRS_Details]
    WHERE YEAR(Processed_date) = @Year
        AND MONTH(Processed_date) = 9
        AND Client_ID =@ClientId
        AND Active = 1 
		group by Task_Type

			UPDATE t
SET t.Sep = ISNULL(sub.Result,0)
FROM #tempTask t
INNER JOIN (
   Select #tempTask.Task_Type,(#TotalMinute.TotalMin / #TotalProspect.TotalPros) as Result from #tempTask
	INNER JOIN #TotalMinute on #TotalMinute.Task_Type = #tempTask.Task_Type
	INNER JOIN #TotalProspect on #TotalProspect.Task_Type = #tempTask.Task_Type
) sub ON sub.Task_Type = t.Task_Type


truncate table #TotalMinute
truncate table #TotalProspect

INSERT INTO #TotalMinute(Task_Type,TotalMin)
Select Task_Type, sum(Process_Min)  TotalMin
    FROM [tbl_PRS_Details]
    WHERE YEAR(Processed_date) = @Year
        AND MONTH(Processed_date) =10
        AND Client_ID = @ClientId
        AND Active = 1 
		group by Task_Type
		
	INSERT INTO #TotalProspect(Task_Type,TotalPros)
	Select Task_Type, COUNT(ProductionID)  TotalPros
	FROM [tbl_PRS_Details]
    WHERE YEAR(Processed_date) = @Year
        AND MONTH(Processed_date) = 10
        AND Client_ID =@ClientId
        AND Active = 1 
		group by Task_Type

			UPDATE t
SET t.Oct = ISNULL(sub.Result,0)
FROM #tempTask t
INNER JOIN (
   Select #tempTask.Task_Type,(#TotalMinute.TotalMin / #TotalProspect.TotalPros) as Result from #tempTask
	INNER JOIN #TotalMinute on #TotalMinute.Task_Type = #tempTask.Task_Type
	INNER JOIN #TotalProspect on #TotalProspect.Task_Type = #tempTask.Task_Type
) sub ON sub.Task_Type = t.Task_Type


truncate table #TotalMinute
truncate table #TotalProspect

INSERT INTO #TotalMinute(Task_Type,TotalMin)
Select Task_Type, sum(Process_Min)  TotalMin
    FROM [tbl_PRS_Details]
    WHERE YEAR(Processed_date) = @Year
        AND MONTH(Processed_date) = 11
        AND Client_ID = @ClientId
        AND Active = 1 
		group by Task_Type
		
	INSERT INTO #TotalProspect(Task_Type,TotalPros)
	Select Task_Type, COUNT(ProductionID)  TotalPros
	FROM [tbl_PRS_Details]
    WHERE YEAR(Processed_date) = @Year
        AND MONTH(Processed_date) = 11
        AND Client_ID =@ClientId
        AND Active = 1 
		group by Task_Type

			UPDATE t
SET t.Nov = ISNULL(sub.Result,0)
FROM #tempTask t
INNER JOIN (
   Select #tempTask.Task_Type,(#TotalMinute.TotalMin / #TotalProspect.TotalPros) as Result from #tempTask
	INNER JOIN #TotalMinute on #TotalMinute.Task_Type = #tempTask.Task_Type
	INNER JOIN #TotalProspect on #TotalProspect.Task_Type = #tempTask.Task_Type
) sub ON sub.Task_Type = t.Task_Type

truncate table #TotalMinute
truncate table #TotalProspect

INSERT INTO #TotalMinute(Task_Type,TotalMin)
Select Task_Type, sum(Process_Min)  TotalMin
    FROM [tbl_PRS_Details]
    WHERE YEAR(Processed_date) = @Year
        AND MONTH(Processed_date) = 12
        AND Client_ID = @ClientId
        AND Active = 1 
		group by Task_Type
		
	INSERT INTO #TotalProspect(Task_Type,TotalPros)
	Select Task_Type, COUNT(ProductionID)  TotalPros
	FROM [tbl_PRS_Details]
    WHERE YEAR(Processed_date) = @Year
        AND MONTH(Processed_date) = 12
        AND Client_ID =@ClientId
        AND Active = 1 
		group by Task_Type

			UPDATE t
SET t.Dec = ISNULL(sub.Result,0)
FROM #tempTask t
INNER JOIN (
   Select #tempTask.Task_Type,(#TotalMinute.TotalMin / #TotalProspect.TotalPros) as Result from #tempTask
	INNER JOIN #TotalMinute on #TotalMinute.Task_Type = #tempTask.Task_Type
	INNER JOIN #TotalProspect on #TotalProspect.Task_Type = #tempTask.Task_Type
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
	
	

INSERT INTO #tempTask(Task_Type,Jan ,Feb ,Mar ,Apr ,
	May ,Jun ,Jul ,Aug ,Sep ,Oct ,Nov ,
	[Dec],YTD)
Select 'TOTAL MIN',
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

	Select Task_Type as Process,ROUND(ISNULL(Jan,0),2) Jan  ,
	ROUND(ISNULL(Feb,0),2) Feb  ,
	ROUND(ISNULL(Mar,0),2) Mar  ,
	ROUND(ISNULL(Apr,0),2) Apr  ,
	ROUND(ISNULL(May,0),2) May  ,
	ROUND(ISNULL(Jun,0),2) Jun  ,
	ROUND(ISNULL(Jul,0),2) Jul  ,
	ROUND(ISNULL(Aug,0),2) Aug  ,
	ROUND(ISNULL(Sep,0),2) Sep  ,
	ROUND(ISNULL(Oct,0),2) Oct  ,
	ROUND(ISNULL(Nov,0),2) Nov  ,
	ROUND(ISNULL([Dec],0),2) [Dec],
	ROUND(ISNULL(YTD,0)  ,2) YTD  from #tempTask

	Drop table #tempTask
	
END