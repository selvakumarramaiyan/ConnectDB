/*==========================================================================================       
Author:        CreateDate/MofidiedDate  Description    
Renish Vekariya   07-05-2023            Dashboard Solid details  
    
exec [Get_DataTable_Total_Process_Time_PRS_USA] '2022',7
============================================================================================*/    
CREATE PROCEDURE [dbo].[Get_DataTable_Total_Process_Time_PRS_USA]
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


	Update #tempTask Set #tempTask.Jan = TotalTime 
	From #tempTask
	INNER JOIN (
	Select (sum(Process_Min) / 60) as TotalTime ,#tempTask.Task_Type from #tempTask 
	INNER JOIN [tbl_PRS_Details] ON [tbl_PRS_Details].Task_Type = #tempTask.Task_Type
	where YEAR(Processed_date) = @Year
	and Month(Processed_date) = 1
	and Client_ID=@ClientId
	GROUP BY #tempTask.Task_Type
	) TT ON TT.Task_Type = #tempTask.Task_Type
	
	Update #tempTask Set #tempTask.Feb = TotalTime 
	From #tempTask
	INNER JOIN (
	Select (sum(Process_Min) / 60) as TotalTime ,#tempTask.Task_Type from #tempTask 
	INNER JOIN [tbl_PRS_Details] ON [tbl_PRS_Details].Task_Type = #tempTask.Task_Type
	where YEAR(Processed_date) = @Year
	and Month(Processed_date) = 2
	and Client_ID=@ClientId
	GROUP BY #tempTask.Task_Type
	) TT ON TT.Task_Type = #tempTask.Task_Type

	Update #tempTask Set #tempTask.Mar = TotalTime 
	From #tempTask
	INNER JOIN (
	Select (sum(Process_Min) / 60) as TotalTime ,#tempTask.Task_Type from #tempTask 
	INNER JOIN [tbl_PRS_Details] ON [tbl_PRS_Details].Task_Type = #tempTask.Task_Type
	where YEAR(Processed_date) = @Year
	and Month(Processed_date) = 3
	and Client_ID=@ClientId
	GROUP BY #tempTask.Task_Type
	) TT ON TT.Task_Type = #tempTask.Task_Type

	Update #tempTask Set #tempTask.Apr = TotalTime 
	From #tempTask
	INNER JOIN (
	Select (sum(Process_Min) / 60) as TotalTime ,#tempTask.Task_Type from #tempTask 
	INNER JOIN [tbl_PRS_Details] ON [tbl_PRS_Details].Task_Type = #tempTask.Task_Type
	where YEAR(Processed_date) = @Year
	and Month(Processed_date) = 4
	and Client_ID=@ClientId
	GROUP BY #tempTask.Task_Type
	) TT ON TT.Task_Type = #tempTask.Task_Type

	Update #tempTask Set #tempTask.May = TotalTime 
	From #tempTask
	INNER JOIN (
	Select (sum(Process_Min) / 60) as TotalTime ,#tempTask.Task_Type from #tempTask 
	INNER JOIN [tbl_PRS_Details] ON [tbl_PRS_Details].Task_Type = #tempTask.Task_Type
	where YEAR(Processed_date) = @Year
	and Month(Processed_date) = 5
	and Client_ID=@ClientId
	GROUP BY #tempTask.Task_Type
	) TT ON TT.Task_Type = #tempTask.Task_Type

	Update #tempTask Set #tempTask.Jun = TotalTime 
	From #tempTask
	INNER JOIN (
	Select (sum(Process_Min) / 60) as TotalTime ,#tempTask.Task_Type from #tempTask 
	INNER JOIN [tbl_PRS_Details] ON [tbl_PRS_Details].Task_Type = #tempTask.Task_Type
	where YEAR(Processed_date) = @Year
	and Month(Processed_date) = 6
	and Client_ID=@ClientId
	GROUP BY #tempTask.Task_Type
	) TT ON TT.Task_Type = #tempTask.Task_Type

	Update #tempTask Set #tempTask.Jul = TotalTime 
	From #tempTask
	INNER JOIN (
	Select (sum(Process_Min) / 60) as TotalTime ,#tempTask.Task_Type from #tempTask 
	INNER JOIN [tbl_PRS_Details] ON [tbl_PRS_Details].Task_Type = #tempTask.Task_Type
	where YEAR(Processed_date) = @Year
	and Month(Processed_date) = 7
	and Client_ID=@ClientId
	GROUP BY #tempTask.Task_Type
	) TT ON TT.Task_Type = #tempTask.Task_Type

	Update #tempTask Set #tempTask.Aug = TotalTime 
	From #tempTask
	INNER JOIN (
	Select (sum(Process_Min) / 60) as TotalTime ,#tempTask.Task_Type from #tempTask 
	INNER JOIN [tbl_PRS_Details] ON [tbl_PRS_Details].Task_Type = #tempTask.Task_Type
	where YEAR(Processed_date) = @Year
	and Month(Processed_date) = 8
	and Client_ID=@ClientId
	GROUP BY #tempTask.Task_Type
	) TT ON TT.Task_Type = #tempTask.Task_Type

	Update #tempTask Set #tempTask.Sep = TotalTime 
	From #tempTask
	INNER JOIN (
	Select (sum(Process_Min) / 60) as TotalTime ,#tempTask.Task_Type from #tempTask 
	INNER JOIN [tbl_PRS_Details] ON [tbl_PRS_Details].Task_Type = #tempTask.Task_Type
	where YEAR(Processed_date) = @Year
	and Month(Processed_date) = 9
	and Client_ID=@ClientId
	GROUP BY #tempTask.Task_Type
	) TT ON TT.Task_Type = #tempTask.Task_Type

	Update #tempTask Set #tempTask.Oct = TotalTime 
	From #tempTask
	INNER JOIN (
	Select (sum(Process_Min) / 60) as TotalTime ,#tempTask.Task_Type from #tempTask 
	INNER JOIN [tbl_PRS_Details] ON [tbl_PRS_Details].Task_Type = #tempTask.Task_Type
	where YEAR(Processed_date) = @Year
	and Month(Processed_date) = 10
	and Client_ID=@ClientId
	GROUP BY #tempTask.Task_Type
	) TT ON TT.Task_Type = #tempTask.Task_Type


	Update #tempTask Set #tempTask.Nov = TotalTime 
	From #tempTask
	INNER JOIN (
	Select (sum(Process_Min) / 60) as TotalTime ,#tempTask.Task_Type from #tempTask 
	INNER JOIN [tbl_PRS_Details] ON [tbl_PRS_Details].Task_Type = #tempTask.Task_Type
	where YEAR(Processed_date) = @Year
	and Month(Processed_date) = 11
	and Client_ID=@ClientId
	GROUP BY #tempTask.Task_Type
	) TT ON TT.Task_Type = #tempTask.Task_Type

	Update #tempTask Set #tempTask.[Dec] = TotalTime 
	From #tempTask
	INNER JOIN (
	Select (sum(Process_Min) / 60) as TotalTime ,#tempTask.Task_Type from #tempTask 
	INNER JOIN [tbl_PRS_Details] ON [tbl_PRS_Details].Task_Type = #tempTask.Task_Type
	where YEAR(Processed_date) = @Year
	and Month(Processed_date) = 12
	and Client_ID=@ClientId
	GROUP BY #tempTask.Task_Type
	) TT ON TT.Task_Type = #tempTask.Task_Type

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
Select 'TOTAL HOURS',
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
	ROUND(ISNULL(YTD,0),2) YTD  from #tempTask

	Drop table #tempTask
	
END