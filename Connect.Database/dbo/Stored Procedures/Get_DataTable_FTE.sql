/*==========================================================================================       
Author:        CreateDate/MofidiedDate  Description    
Renish Vekariya   07-05-2023            Dashboard Solid details  
    
exec [Get_DataTable_FTE] '2023',12
============================================================================================*/  
CREATE PROCEDURE [dbo].[Get_DataTable_FTE]
	@Year nvarchar(50),
	@ClientId int = 0
AS
BEGIN
	SET NOCOUNT ON;

	CREATE table #tempTask(Task_Type nvarchar(50),Jan float,Feb float,Mar float,Apr float,
	May float,Jun float,Jul float,Aug float,Sep float,Oct float,Nov float,
	[Dec] float,YTD float)

	INSERT INTO #tempTask(Task_Type) values('Req FTE')
	Update #tempTask 
	Set 
	Jan = (select  sum(CAST(Process_Min as float)) / 60 from TBL_PRODUCTION 
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 1 and SubProcess!=0 and 
	YEAR(Processed_date) = @Year and TBL_PRODUCTION.Active=1
	and Client_ID=@ClientId) / 
	(select  HrsAvl from TBL_Hours_Availability 
	where MonthId = 1 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	Feb = (select  sum(CAST(Process_Min as float))/ 60 from TBL_PRODUCTION 
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 2 and SubProcess!=0 and 
	YEAR(Processed_date) = @Year and TBL_PRODUCTION.Active=1
	and Client_ID=@ClientId) / 
	(select  HrsAvl from TBL_Hours_Availability 
	where MonthId = 2 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	Mar = (select  sum(CAST(Process_Min as float))/ 60 from TBL_PRODUCTION 
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 3 and SubProcess!=0 and
	YEAR(Processed_date) = @Year and TBL_PRODUCTION.Active=1
	and Client_ID=@ClientId) / 
	(select  HrsAvl from TBL_Hours_Availability 
	where MonthId = 3 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	Apr = (select  sum(CAST(Process_Min as float))/ 60 from TBL_PRODUCTION 
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 4 and SubProcess!=0 and
	YEAR(Processed_date) = @Year and TBL_PRODUCTION.Active=1
	and Client_ID=@ClientId) / 
	(select  HrsAvl from TBL_Hours_Availability 
	where MonthId = 4 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	May = (select  sum(CAST(Process_Min as float))/ 60 from TBL_PRODUCTION 
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 5 and SubProcess!=0 and 
	YEAR(Processed_date) = @Year and TBL_PRODUCTION.Active=1
	and Client_ID=@ClientId) / 
	(select  HrsAvl from TBL_Hours_Availability 
	where MonthId = 5 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	Jun = (select  sum(CAST(Process_Min as float))/ 60 from TBL_PRODUCTION
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 6 and SubProcess!=0 and 
	YEAR(Processed_date) = @Year and TBL_PRODUCTION.Active=1
	and Client_ID=@ClientId) / 
	(select  HrsAvl from TBL_Hours_Availability 
	where MonthId = 6 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	Jul = (select  sum(CAST(Process_Min as float))/ 60 from TBL_PRODUCTION
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 7 and SubProcess!=0 and 
	YEAR(Processed_date) = @Year and TBL_PRODUCTION.Active=1
	and Client_ID=@ClientId) / 
	(select  HrsAvl from TBL_Hours_Availability 
	where MonthId = 7 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	Aug = (select  sum(CAST(Process_Min as float))/ 60 from TBL_PRODUCTION 
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 8 and SubProcess!=0 and 
	YEAR(Processed_date) = @Year and TBL_PRODUCTION.Active=1
	and Client_ID=@ClientId) / 
	(select  HrsAvl from TBL_Hours_Availability 
	where MonthId = 8 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	Sep = (select  sum(CAST(Process_Min as float))/ 60 from TBL_PRODUCTION 
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) =9 and SubProcess!=0 and 
	YEAR(Processed_date) = @Year and TBL_PRODUCTION.Active=1
	and Client_ID=@ClientId) / 
	(select  HrsAvl from TBL_Hours_Availability 
	where MonthId = 9 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	Oct = (select  sum(CAST(Process_Min as float))/ 60 from TBL_PRODUCTION 
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 10 and SubProcess!=0 and 
	YEAR(Processed_date) = @Year and TBL_PRODUCTION.Active=1
	and Client_ID=@ClientId) / 
	(select  HrsAvl from TBL_Hours_Availability 
	where MonthId = 10 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	Nov = (select  sum(CAST(Process_Min as float))/ 60 from TBL_PRODUCTION 
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 11 and SubProcess!=0 and 
	YEAR(Processed_date) = @Year and TBL_PRODUCTION.Active=1
	and Client_ID=@ClientId) / 
	(select  HrsAvl from TBL_Hours_Availability 
	where MonthId = 11 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId),
	[Dec] = (select  sum(CAST(Process_Min as float))/ 60 from TBL_PRODUCTION 
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 12  and SubProcess!=0 and 
	YEAR(Processed_date) = @Year and TBL_PRODUCTION.Active=1
	and Client_ID=@ClientId) / 
	(select  HrsAvl from TBL_Hours_Availability 
	where MonthId = 12 and 
	[Year] = @Year and Active=1
	and ClientID=@ClientId)
	Where Task_Type = 'Req FTE'


	INSERT INTO #tempTask(Task_Type) values('Billed FTE')
	Update #tempTask 
	Set 
	Jan = (select  sum(FTE)  from TBL_BILLING_MASTER 
	where BillMonth = 1 and 
	BillYear = @Year and Active=1
	and ClientID=@ClientId),
	Feb = (select  sum(FTE)  from TBL_BILLING_MASTER 
	where BillMonth = 2 and 
	BillYear = @Year and Active=1
	and ClientID=@ClientId),
	Mar = (select  sum(FTE)  from TBL_BILLING_MASTER 
	where BillMonth = 3 and 
	BillYear = @Year and Active=1
	and ClientID=@ClientId),
	Apr = (select  sum(FTE)  from TBL_BILLING_MASTER 
	where BillMonth = 4 and 
	BillYear = @Year and Active=1
	and ClientID=@ClientId),
	May = (select  sum(FTE)  from TBL_BILLING_MASTER 
	where BillMonth = 5 and 
	BillYear = @Year and Active=1
	and ClientID=@ClientId),
	Jun = (select  sum(FTE)  from TBL_BILLING_MASTER 
	where BillMonth = 6 and 
	BillYear = @Year and Active=1
	and ClientID=@ClientId),
	Jul = (select  sum(FTE)  from TBL_BILLING_MASTER 
	where BillMonth = 7 and 
	BillYear = @Year and Active=1
	and ClientID=@ClientId),
	Aug = (select  sum(FTE)  from TBL_BILLING_MASTER 
	where BillMonth = 8 and 
	BillYear = @Year and Active=1
	and ClientID=@ClientId),
	Sep = (select  sum(FTE)  from TBL_BILLING_MASTER 
	where BillMonth = 9 and 
	BillYear = @Year and Active=1
	and ClientID=@ClientId),
	Oct = (select  sum(FTE)  from TBL_BILLING_MASTER 
	where BillMonth = 10 and 
	BillYear = @Year and Active=1
	and ClientID=@ClientId),
	Nov = (select  sum(FTE)  from TBL_BILLING_MASTER 
	where BillMonth = 11 and 
	BillYear = @Year and Active=1
	and ClientID=@ClientId),
	[Dec] = (select  sum(FTE)  from TBL_BILLING_MASTER 
	where BillMonth = 12 and 
	BillYear = @Year and Active=1
	and ClientID=@ClientId)
	Where Task_Type = 'Billed FTE'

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
	
	

    Select Task_Type as 'FTE',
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