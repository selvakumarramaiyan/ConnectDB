/*==========================================================================================       
Author:        CreateDate/MofidiedDate  Description    
Renish Vekariya   07-05-2023            Dashboard Solid details  
    
exec [Get_DataTable_Utilization_PRS_USA] '2023',7
============================================================================================*/ 
CREATE PROCEDURE [dbo].[Get_DataTable_Utilization_PRS_USA]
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

	INSERT INTO #tempTask(Task_Type) values('Hours of Work')

	Update #tempTask 
	Set Jan = 
	(select  sum(Process_Min)  / 60 from tbl_PRS_Details 
	where Month(Processed_date) = 1 and 
	YEAR(Processed_date) = @Year
	and Client_ID=@ClientId),
	Feb = 
	(select  sum(Process_Min)  / 60 from tbl_PRS_Details 
	where Month(Processed_date) = 2 and 
	YEAR(Processed_date) = @Year
	and Client_ID=@ClientId),
	Mar = 
	(select  sum(Process_Min)  / 60 from tbl_PRS_Details 
	where Month(Processed_date) = 3 and 
	YEAR(Processed_date) = @Year
	and Client_ID=@ClientId),
	Apr= 
	(select  sum(Process_Min)  / 60 from tbl_PRS_Details 
	where Month(Processed_date) = 4 and 
	YEAR(Processed_date) = @Year
	and Client_ID=@ClientId),
	May = 
	(select  sum(Process_Min)  / 60 from tbl_PRS_Details 
	where Month(Processed_date) = 5 and 
	YEAR(Processed_date) = @Year
	and Client_ID=@ClientId),
	Jun = 
	(select  sum(Process_Min)  / 60 from tbl_PRS_Details 
	where Month(Processed_date) = 6 and 
	YEAR(Processed_date) = @Year
	and Client_ID=@ClientId),
	Jul = 
	(select  sum(Process_Min)  / 60 from tbl_PRS_Details 
	where Month(Processed_date) = 7 and 
	YEAR(Processed_date) = @Year
	and Client_ID=@ClientId),
	Aug = 
	(select  sum(Process_Min)  / 60 from tbl_PRS_Details 
	where Month(Processed_date) = 8 and 
	YEAR(Processed_date) = @Year
	and Client_ID=@ClientId),
	Sep = 
	(select  sum(Process_Min)  / 60 from tbl_PRS_Details 
	where Month(Processed_date) = 9 and 
	YEAR(Processed_date) = @Year
	and Client_ID=@ClientId),
	Oct= 
	(select  sum(Process_Min)  / 60 from tbl_PRS_Details 
	where Month(Processed_date) = 10 and 
	YEAR(Processed_date) = @Year
	and Client_ID=@ClientId),
	Nov= 
	(select  sum(Process_Min)  / 60 from tbl_PRS_Details 
	where Month(Processed_date) = 11 and 
	YEAR(Processed_date) = @Year
	and Client_ID=@ClientId),
	[Dec] = 
	(select  sum(Process_Min)  / 60 from tbl_PRS_Details 
	where Month(Processed_date) = 12 and 
	YEAR(Processed_date) = @Year
	and Client_ID=@ClientId)
	Where Task_Type = 'Hours of Work'

	INSERT INTO #tempTask(Task_Type) values('Hours Available per 1 EE (1)')

	Update #tempTask 
	Set 
	Jan = (select  HrsAvl from TBL_Hours_Availability 
	where MonthId = 1 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	Feb = (select  HrsAvl from TBL_Hours_Availability 
	where MonthId = 2 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	Mar = (select  HrsAvl from TBL_Hours_Availability 
	where MonthId = 3 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	Apr = (select  HrsAvl from TBL_Hours_Availability 
	where MonthId = 4 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	May = (select  HrsAvl from TBL_Hours_Availability 
	where MonthId = 5 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	Jun = (select  HrsAvl from TBL_Hours_Availability 
	where MonthId = 6 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	Jul = (select  HrsAvl from TBL_Hours_Availability 
	where MonthId = 7 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	Aug = (select  HrsAvl from TBL_Hours_Availability 
	where MonthId = 8 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	Sep = (select  HrsAvl from TBL_Hours_Availability 
	where MonthId = 9 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	Oct = (select  HrsAvl from TBL_Hours_Availability 
	where MonthId = 10 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	Nov = (select  HrsAvl from TBL_Hours_Availability 
	where MonthId = 11 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	[Dec] = (select  HrsAvl from TBL_Hours_Availability 
	where MonthId = 12 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId)
	Where Task_Type = 'Hours Available per 1 EE (1)'

	INSERT INTO #tempTask(Task_Type) values('Required FTE')

	Update #tempTask 
	Set 
	Jan = (select  sum(CAST(Process_Min as float)) / 60 from tbl_PRS_Details 
	where Month(Processed_date) = 1 and 
	YEAR(Processed_date) = @Year and Active=1
	and Client_ID=@ClientId) / 
	(select  HrsAvl from TBL_Hours_Availability 
	where MonthId = 1 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	Feb = (select  sum(CAST(Process_Min as float))/ 60 from tbl_PRS_Details 
	where Month(Processed_date) = 2 and 
	YEAR(Processed_date) = @Year and Active=1
	and Client_ID=@ClientId) / 
	(select  HrsAvl from TBL_Hours_Availability 
	where MonthId = 2 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	Mar = (select  sum(CAST(Process_Min as float))/ 60 from tbl_PRS_Details 
	where Month(Processed_date) = 3 and 
	YEAR(Processed_date) = @Year and Active=1
	and Client_ID=@ClientId) / 
	(select  HrsAvl from TBL_Hours_Availability 
	where MonthId = 3 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	Apr = (select  sum(CAST(Process_Min as float))/ 60 from tbl_PRS_Details 
	where Month(Processed_date) = 4 and 
	YEAR(Processed_date) = @Year and Active=1
	and Client_ID=@ClientId) / 
	(select  HrsAvl from TBL_Hours_Availability 
	where MonthId = 4 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	May = (select  sum(CAST(Process_Min as float))/ 60 from tbl_PRS_Details 
	where Month(Processed_date) = 5 and 
	YEAR(Processed_date) = @Year and Active=1
	and Client_ID=@ClientId) / 
	(select  HrsAvl from TBL_Hours_Availability 
	where MonthId = 5 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	Jun = (select  sum(CAST(Process_Min as float))/ 60 from tbl_PRS_Details 
	where Month(Processed_date) = 6 and 
	YEAR(Processed_date) = @Year and Active=1
	and Client_ID=@ClientId) / 
	(select  HrsAvl from TBL_Hours_Availability 
	where MonthId = 6 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	Jul = (select  sum(CAST(Process_Min as float))/ 60 from tbl_PRS_Details 
	where Month(Processed_date) = 7 and 
	YEAR(Processed_date) = @Year and Active=1
	and Client_ID=@ClientId) / 
	(select  HrsAvl from TBL_Hours_Availability 
	where MonthId = 7 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	Aug = (select  sum(CAST(Process_Min as float))/ 60 from tbl_PRS_Details 
	where Month(Processed_date) = 8 and 
	YEAR(Processed_date) = @Year and Active=1
	and Client_ID=@ClientId) / 
	(select  HrsAvl from TBL_Hours_Availability 
	where MonthId = 8 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	Sep = (select  sum(CAST(Process_Min as float))/ 60 from tbl_PRS_Details 
	where Month(Processed_date) =9 and 
	YEAR(Processed_date) = @Year and Active=1
	and Client_ID=@ClientId) / 
	(select  HrsAvl from TBL_Hours_Availability 
	where MonthId = 9 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	Oct = (select  sum(CAST(Process_Min as float))/ 60 from tbl_PRS_Details 
	where Month(Processed_date) = 10 and 
	YEAR(Processed_date) = @Year and Active=1
	and Client_ID=@ClientId) / 
	(select  HrsAvl from TBL_Hours_Availability 
	where MonthId = 10 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	Nov = (select  sum(CAST(Process_Min as float))/ 60 from tbl_PRS_Details 
	where Month(Processed_date) = 11 and 
	YEAR(Processed_date) = @Year and Active=1
	and Client_ID=@ClientId) / 
	(select  HrsAvl from TBL_Hours_Availability 
	where MonthId = 11 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	[Dec] = (select  sum(CAST(Process_Min as float))/ 60 from tbl_PRS_Details 
	where Month(Processed_date) = 12 and 
	YEAR(Processed_date) = @Year and Active=1
	and Client_ID=@ClientId) / 
	(select  HrsAvl from TBL_Hours_Availability 
	where MonthId = 12 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId)
	Where Task_Type = 'Required FTE'

	INSERT INTO #tempTask(Task_Type) values('FTE Billed')

	Update #tempTask 
	Set 
	Jan = (select  FTEBilled from TBL_Hours_Availability 
	where MonthId = 1 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	Feb = (select  FTEBilled from TBL_Hours_Availability 
	where MonthId = 2 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	Mar = (select  FTEBilled from TBL_Hours_Availability 
	where MonthId = 3 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	Apr = (select  FTEBilled from TBL_Hours_Availability 
	where MonthId = 4 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	May = (select  FTEBilled from TBL_Hours_Availability 
	where MonthId = 5 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	Jun = (select  FTEBilled from TBL_Hours_Availability 
	where MonthId = 6 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	Jul = (select  FTEBilled from TBL_Hours_Availability 
	where MonthId = 7 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	Aug = (select  FTEBilled from TBL_Hours_Availability 
	where MonthId = 8 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	Sep = (select  FTEBilled from TBL_Hours_Availability 
	where MonthId = 9 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	Oct = (select  FTEBilled from TBL_Hours_Availability 
	where MonthId = 10 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	Nov = (select  FTEBilled from TBL_Hours_Availability 
	where MonthId = 11 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	[Dec] = (select  FTEBilled from TBL_Hours_Availability 
	where MonthId = 12 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId)
	Where Task_Type = 'FTE Billed'


	INSERT INTO #tempTask(Task_Type) values('FTE Utilization')
	Declare @TotalMin float = 0;
	Declare @FTEReq2 float = 0;
	Declare @HrsAvl float = 0;
	Declare @FTEBilled float = 0;

	Set @TotalMin = (
	select sum(Process_Min) as TotalMin from tbl_PRS_Details where Month(Processed_date)=1
	and YEAR(Processed_date)= @Year and Client_ID=@ClientId)

	Set @FTEReq2 = @TotalMin / 60;

	select @HrsAvl = HrsAvl,@FTEBilled = FTEBilled from TBL_Hours_Availability where MonthId=1 and [Year]=@Year
	and ClientID= @ClientId and Active=1

	Update #tempTask 
	Set 
	Jan =  ROUND(((@FTEReq2 / @HrsAvl) / @FTEBilled),2) * 100
	Where Task_Type = 'FTE Utilization'

	Set @TotalMin = (
	select sum(Process_Min) as TotalMin from tbl_PRS_Details where Month(Processed_date)=2
	and YEAR(Processed_date)= @Year and Client_ID=@ClientId)

	Set @FTEReq2 = @TotalMin / 60;

	select @HrsAvl = HrsAvl,@FTEBilled = FTEBilled from TBL_Hours_Availability where MonthId=2 and [Year]=@Year
	and ClientID= @ClientId and Active=1

	Update #tempTask 
	Set 
	Feb =  ROUND(((@FTEReq2 / @HrsAvl) / @FTEBilled),2) * 100
	Where Task_Type = 'FTE Utilization'

	Set @TotalMin = (
	select sum(Process_Min) as TotalMin from tbl_PRS_Details where Month(Processed_date)=3
	and YEAR(Processed_date)= @Year and Client_ID=@ClientId)

	Set @FTEReq2 = @TotalMin / 60;

	select @HrsAvl = HrsAvl,@FTEBilled = FTEBilled from TBL_Hours_Availability where MonthId=3 and [Year]=@Year
	and ClientID= @ClientId and Active=1

	Update #tempTask 
	Set 
	Mar =  ROUND(((@FTEReq2 / @HrsAvl) / @FTEBilled),2) * 100
	Where Task_Type = 'FTE Utilization'
	
	Set @TotalMin = (
	select sum(Process_Min) as TotalMin from tbl_PRS_Details where Month(Processed_date)=4
	and YEAR(Processed_date)= @Year and Client_ID=@ClientId)

	Set @FTEReq2 = @TotalMin / 60;

	select @HrsAvl = HrsAvl,@FTEBilled = FTEBilled from TBL_Hours_Availability where MonthId=4 and [Year]=@Year
	and ClientID= @ClientId and Active=1

	Update #tempTask 
	Set 
	Apr =  ROUND(((@FTEReq2 / @HrsAvl) / @FTEBilled),2) * 100
	Where Task_Type = 'FTE Utilization'

	Set @TotalMin = (
	select sum(Process_Min) as TotalMin from tbl_PRS_Details where Month(Processed_date)=5
	and YEAR(Processed_date)= @Year and Client_ID=@ClientId)

	Set @FTEReq2 = @TotalMin / 60;

	select @HrsAvl = HrsAvl,@FTEBilled = FTEBilled from TBL_Hours_Availability where MonthId=5 and [Year]=@Year
	and ClientID= @ClientId and Active=1

	Update #tempTask 
	Set 
	May =  ROUND(((@FTEReq2 / @HrsAvl) / @FTEBilled),2) * 100
	Where Task_Type = 'FTE Utilization'

	Set @TotalMin = (
	select sum(Process_Min) as TotalMin from tbl_PRS_Details where Month(Processed_date)=6
	and YEAR(Processed_date)= @Year and Client_ID=@ClientId)

	Set @FTEReq2 = @TotalMin / 60;

	select @HrsAvl = HrsAvl,@FTEBilled = FTEBilled from TBL_Hours_Availability where MonthId=6 and [Year]=@Year
	and ClientID= @ClientId and Active=1

	Update #tempTask 
	Set 
	Jun =  ROUND(((@FTEReq2 / @HrsAvl) / @FTEBilled),2) * 100
	Where Task_Type = 'FTE Utilization'

	Set @TotalMin = (
	select sum(Process_Min) as TotalMin from tbl_PRS_Details where Month(Processed_date)=7
	and YEAR(Processed_date)= @Year and Client_ID=@ClientId)

	Set @FTEReq2 = @TotalMin / 60;

	select @HrsAvl = HrsAvl,@FTEBilled = FTEBilled from TBL_Hours_Availability where MonthId=7 and [Year]=@Year
	and ClientID= @ClientId and Active=1

	Update #tempTask 
	Set 
	Jul =  ROUND(((@FTEReq2 / @HrsAvl) / @FTEBilled),2) * 100
	Where Task_Type = 'FTE Utilization'

	Set @TotalMin = (
	select sum(Process_Min) as TotalMin from tbl_PRS_Details where Month(Processed_date)=8
	and YEAR(Processed_date)= @Year and Client_ID=@ClientId)

	Set @FTEReq2 = @TotalMin / 60;

	select @HrsAvl = HrsAvl,@FTEBilled = FTEBilled from TBL_Hours_Availability where MonthId=8 and [Year]=@Year
	and ClientID= @ClientId and Active=1

	Update #tempTask 
	Set 
	Aug =  ROUND(((@FTEReq2 / @HrsAvl) / @FTEBilled),2) * 100
	Where Task_Type = 'FTE Utilization'

	Set @TotalMin = (
	select sum(Process_Min) as TotalMin from tbl_PRS_Details where Month(Processed_date)=9
	and YEAR(Processed_date)= @Year and Client_ID=@ClientId)

	Set @FTEReq2 = @TotalMin / 60;

	select @HrsAvl = HrsAvl,@FTEBilled = FTEBilled from TBL_Hours_Availability where MonthId=9 and [Year]=@Year
	and ClientID= @ClientId and Active=1

	Update #tempTask 
	Set 
	Sep =  ROUND(((@FTEReq2 / @HrsAvl) / @FTEBilled),2) * 100
	Where Task_Type = 'FTE Utilization'

	Set @TotalMin = (
	select sum(Process_Min) as TotalMin from tbl_PRS_Details where Month(Processed_date)=10
	and YEAR(Processed_date)= @Year and Client_ID=@ClientId)

	Set @FTEReq2 = @TotalMin / 60;

	select @HrsAvl = HrsAvl,@FTEBilled = FTEBilled from TBL_Hours_Availability where MonthId=10 and [Year]=@Year
	and ClientID= @ClientId and Active=1

	Update #tempTask 
	Set 
	Oct =  ROUND(((@FTEReq2 / @HrsAvl) / @FTEBilled),2) * 100
	Where Task_Type = 'FTE Utilization'


	Set @TotalMin = (
	select sum(Process_Min) as TotalMin from tbl_PRS_Details where Month(Processed_date)=11
	and YEAR(Processed_date)= @Year and Client_ID=@ClientId)

	Set @FTEReq2 = @TotalMin / 60;

	select @HrsAvl = HrsAvl,@FTEBilled = FTEBilled from TBL_Hours_Availability where MonthId=11 and [Year]=@Year
	and ClientID= @ClientId and Active=1

	Update #tempTask 
	Set 
	Nov =  ROUND(((@FTEReq2 / @HrsAvl) / @FTEBilled),2) * 100
	Where Task_Type = 'FTE Utilization'

	Set @TotalMin = (
	select sum(Process_Min) as TotalMin from tbl_PRS_Details where Month(Processed_date)=12
	and YEAR(Processed_date)= @Year and Client_ID=@ClientId)

	Set @FTEReq2 = @TotalMin / 60;

	select @HrsAvl = HrsAvl,@FTEBilled = FTEBilled from TBL_Hours_Availability where MonthId=12 and [Year]=@Year
	and ClientID= @ClientId and Active=1

	Update #tempTask 
	Set 
	[Dec] =  ROUND(((@FTEReq2 / @HrsAvl) / @FTEBilled),2) * 100
	Where Task_Type = 'FTE Utilization'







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
	) / 12
	
	

    Select Task_Type,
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
	ROUND(ISNULL(YTD,0)  ,2) YTD    from #tempTask

END