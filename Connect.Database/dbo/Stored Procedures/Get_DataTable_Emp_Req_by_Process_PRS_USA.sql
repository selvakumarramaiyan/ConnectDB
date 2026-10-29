/*==========================================================================================       
Author:        CreateDate/MofidiedDate  Description    
Renish Vekariya   07-05-2023            Dashboard Solid details  
    
exec [Get_DataTable_Emp_Req_by_Process_PRS_USA] '2023',7
============================================================================================*/ 
CREATE PROCEDURE [dbo].[Get_DataTable_Emp_Req_by_Process_PRS_USA]
	@Year nvarchar(50),
	@ClientId int = 0
AS
BEGIN
	SET NOCOUNT ON;

	IF OBJECT_ID('tempdb..#tempTask') IS NOT NULL
		DROP TABLE #tempTask;

	CREATE table #tempTask(Task_Type nvarchar(50),Jan float,Feb float,Mar float,Apr float,
	May float,Jun float,Jul float,Aug float,Sep float,Oct float,Nov float,
	[Dec] float,YTD float)

	INSERT INTO #tempTask(Task_Type)
    select distinct(Task_Type) from  [tbl_PRS_Details] where Client_ID=@ClientId 
	and YEAR(Processed_date) = @Year and Active=1 and ISNULL(Task_Type,'0') <> '0'


	DECLARE @Task_Type nvarchar(max);
	DECLARE @Hrs numeric(18,2);
	DECLARE @NoOfMinutes float;

	DECLARE task_cursor CURSOR LOCAL FAST_FORWARD FOR
	SELECT Task_Type FROM #tempTask;

	OPEN task_cursor;

	FETCH NEXT FROM task_cursor INTO @Task_Type

	WHILE @@FETCH_STATUS = 0
	BEGIN
		
		SET @Hrs = (
			select HrsAvl from TBL_Hours_Availability where MonthId = 1
			ANd [Year] = @Year
				AND ClientId = @ClientId
				AND Active = 1 );

		SET @NoOfMinutes = (
				SELECT SUM(Process_Min)
				FROM [tbl_PRS_Details]
				WHERE YEAR(Processed_date) = @Year
					AND Month(Processed_date) = 1
					AND Client_ID = @ClientId
					AND Active = 1
					And Task_Type = @Task_Type
			);



		UPDATE #tempTask
		SET Jan = ((@NoOfMinutes / 60) / @Hrs)
		WHERE Task_Type = @Task_Type;

		
		SET @Hrs = (
			select HrsAvl from TBL_Hours_Availability where MonthId = 2
			ANd [Year] = @Year
				AND ClientId = @ClientId
				AND Active = 1 );

		SET @NoOfMinutes = (
				SELECT SUM(Process_Min)
				FROM [tbl_PRS_Details]
				WHERE YEAR(Processed_date) = @Year
					AND Month(Processed_date) = 2
					AND Client_ID = @ClientId
					
					AND Active = 1
					And Task_Type = @Task_Type
			);

		UPDATE #tempTask
		SET Feb = ((@NoOfMinutes / 60) / @Hrs)
		WHERE Task_Type = @Task_Type;
		
		SET @Hrs = (
			select HrsAvl from TBL_Hours_Availability where MonthId = 3
			ANd [Year] = @Year
				AND ClientId = @ClientId
				AND Active = 1 );

		SET @NoOfMinutes = (
				SELECT SUM(Process_Min)
				FROM [tbl_PRS_Details]
				WHERE YEAR(Processed_date) = @Year
					AND Month(Processed_date) = 3
					AND Client_ID = @ClientId
					
					AND Active = 1
					And Task_Type = @Task_Type
			);

		UPDATE #tempTask
		SET Mar = ((@NoOfMinutes / 60) / @Hrs)
		WHERE Task_Type = @Task_Type;

		SET @Hrs = (
			select HrsAvl from TBL_Hours_Availability where MonthId = 4
			ANd [Year] = @Year
				AND ClientId = @ClientId
				AND Active = 1 );

		SET @NoOfMinutes = (
				SELECT SUM(Process_Min)
				FROM [tbl_PRS_Details]
				WHERE YEAR(Processed_date) = @Year
					AND Month(Processed_date) = 4
					AND Client_ID = @ClientId
					
					AND Active = 1
					And Task_Type = @Task_Type
			);

		UPDATE #tempTask
		SET Apr = ((@NoOfMinutes / 60) / @Hrs)
		WHERE Task_Type = @Task_Type;

		SET @Hrs = (
			select HrsAvl from TBL_Hours_Availability where MonthId = 5
			ANd [Year] = @Year
				AND ClientId = @ClientId
				AND Active = 1 );

		SET @NoOfMinutes = (
				SELECT SUM(Process_Min)
				FROM [tbl_PRS_Details]
				WHERE YEAR(Processed_date) = @Year
					AND Month(Processed_date) = 5
					AND Client_ID = @ClientId
					
					AND Active = 1
					And Task_Type = @Task_Type
			);

		UPDATE #tempTask
		SET May = ((@NoOfMinutes / 60) / @Hrs)
		WHERE Task_Type = @Task_Type;
		
		SET @Hrs = (
			select HrsAvl from TBL_Hours_Availability where MonthId = 6
			ANd [Year] = @Year
				AND ClientId = @ClientId
				AND Active = 1 );

		SET @NoOfMinutes = (
				SELECT SUM(Process_Min)
				FROM [tbl_PRS_Details]
				WHERE YEAR(Processed_date) = @Year
					AND Month(Processed_date) = 6
					AND Client_ID = @ClientId
					
					AND Active = 1
					And Task_Type = @Task_Type
			);

		UPDATE #tempTask
		SET Jun = ((@NoOfMinutes / 60) / @Hrs)
		WHERE Task_Type = @Task_Type;

		SET @Hrs = (
			select HrsAvl from TBL_Hours_Availability where MonthId = 7
			ANd [Year] = @Year
				AND ClientId = @ClientId
				AND Active = 1 );

		SET @NoOfMinutes = (
				SELECT SUM(Process_Min)
				FROM [tbl_PRS_Details]
				WHERE YEAR(Processed_date) = @Year
					AND Month(Processed_date) = 7
					AND Client_ID = @ClientId
					
					AND Active = 1
					And Task_Type = @Task_Type
			);

		UPDATE #tempTask
		SET Jul = ((@NoOfMinutes / 60) / @Hrs)
		WHERE Task_Type = @Task_Type;


		SET @Hrs = (
			select HrsAvl from TBL_Hours_Availability where MonthId = 8
			ANd [Year] = @Year
				AND ClientId = @ClientId
				AND Active = 1 );

		SET @NoOfMinutes = (
				SELECT SUM(Process_Min)
				FROM [tbl_PRS_Details]
				WHERE YEAR(Processed_date) = @Year
					AND Month(Processed_date) = 8
					AND Client_ID = @ClientId
					
					AND Active = 1
					And Task_Type = @Task_Type
			);

		UPDATE #tempTask
		SET Aug = ((@NoOfMinutes / 60) / @Hrs)
		WHERE Task_Type = @Task_Type;

		SET @Hrs = (
			select HrsAvl from TBL_Hours_Availability where MonthId = 9
			ANd [Year] = @Year
				AND ClientId = @ClientId
				AND Active = 1 );

		SET @NoOfMinutes = (
				SELECT SUM(Process_Min)
				FROM [tbl_PRS_Details]
				WHERE YEAR(Processed_date) = @Year
					AND Month(Processed_date) = 9
					AND Client_ID = @ClientId
					
					AND Active = 1
					And Task_Type = @Task_Type
			);

		UPDATE #tempTask
		SET Sep = ((@NoOfMinutes / 60) / @Hrs)
		WHERE Task_Type = @Task_Type;

		SET @Hrs = (
			select HrsAvl from TBL_Hours_Availability where MonthId = 10
			ANd [Year] = @Year
				AND ClientId = @ClientId
				AND Active = 1 );

		SET @NoOfMinutes = (
				SELECT SUM(Process_Min)
				FROM [tbl_PRS_Details]
				WHERE YEAR(Processed_date) = @Year
					AND Month(Processed_date) = 10
					AND Client_ID = @ClientId
					
					AND Active = 1
					And Task_Type = @Task_Type
			);

		UPDATE #tempTask
		SET Oct = ((@NoOfMinutes / 60) / @Hrs)
		WHERE Task_Type = @Task_Type;

		SET @Hrs = (
			select HrsAvl from TBL_Hours_Availability where MonthId = 11
			ANd [Year] = @Year
				AND ClientId = @ClientId
				AND Active = 1 );

		SET @NoOfMinutes = (
				SELECT SUM(Process_Min)
				FROM [tbl_PRS_Details]
				WHERE YEAR(Processed_date) = @Year
					AND Month(Processed_date) = 11
					AND Client_ID = @ClientId
					
					AND Active = 1
					And Task_Type = @Task_Type
			);

		UPDATE #tempTask
		SET Nov = ((@NoOfMinutes / 60) / @Hrs)
		WHERE Task_Type = @Task_Type;


		SET @Hrs = (
			select HrsAvl from TBL_Hours_Availability where MonthId = 12
			ANd [Year] = @Year
				AND ClientId = @ClientId
				AND Active = 1 );

		SET @NoOfMinutes = (
				SELECT SUM(Process_Min)
				FROM [tbl_PRS_Details]
				WHERE YEAR(Processed_date) = @Year
					AND Month(Processed_date) = 12
					AND Client_ID = @ClientId
					
					AND Active = 1
					And Task_Type = @Task_Type
			);

		UPDATE #tempTask
		SET [Dec] = ((@NoOfMinutes / 60) / @Hrs)
		WHERE Task_Type = @Task_Type;
		
		FETCH NEXT FROM task_cursor INTO @Task_Type
	END;

	CLOSE task_cursor;
	DEALLOCATE task_cursor;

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
Select 'REQUIRED FTE',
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

		Select Task_Type as Process,
		ROUND(ISNULL(Jan,0),2) Jan  ,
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
	ROUND(ISNULL(YTD,0)  ,2) YTD 
		from #tempTask

	Drop table #tempTask

END