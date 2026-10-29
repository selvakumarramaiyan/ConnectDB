/*==========================================================================================       
Author:        CreateDate/MofidiedDate  Description    
Renish Vekariya   07-05-2023            Dashboard Solid details  
    
exec [Get_DataTable_CostSavings] '2023',12 
============================================================================================*/ 
CREATE PROCEDURE [dbo].[Get_DataTable_CostSavings]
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

	INSERT INTO #tempTask(Task_Type) values('Paid')

	Update #tempTask 
	Set Jan = 
	(select  sum(Amount) from TBL_BILLING_MASTER 
	where BillMonth = 1 and 
	BillYear = @Year
	and ClientID=@ClientId),
	Feb = 
	(select  sum(Amount) from TBL_BILLING_MASTER 
	where BillMonth = 2 and 
	BillYear = @Year
	and ClientID=@ClientId),
	Mar = 
	(select  sum(Amount) from TBL_BILLING_MASTER 
	where BillMonth = 3 and 
	BillYear = @Year
	and ClientID=@ClientId),
	Apr= 
	(select  sum(Amount) from TBL_BILLING_MASTER 
	where BillMonth = 4 and 
	BillYear = @Year
	and ClientID=@ClientId),
	May = 
	(select  sum(Amount) from TBL_BILLING_MASTER 
	where BillMonth = 5 and 
	BillYear = @Year
	and ClientID=@ClientId),
	Jun = 
	(select  sum(Amount) from TBL_BILLING_MASTER 
	where BillMonth = 6 and 
	BillYear = @Year
	and ClientID=@ClientId),
	Jul = 
	(select  sum(Amount) from TBL_BILLING_MASTER 
	where BillMonth = 7 and 
	BillYear = @Year
	and ClientID=@ClientId),
	Aug = 
	(select  sum(Amount) from TBL_BILLING_MASTER 
	where BillMonth = 8 and 
	BillYear = @Year
	and ClientID=@ClientId),
	Sep = 
	(select  sum(Amount) from TBL_BILLING_MASTER 
	where BillMonth = 9 and 
	BillYear = @Year
	and ClientID=@ClientId),
	Oct= 
	(select  sum(Amount) from TBL_BILLING_MASTER 
	where BillMonth = 10 and 
	BillYear = @Year
	and ClientID=@ClientId),
	Nov= 
	(select  sum(Amount) from TBL_BILLING_MASTER 
	where BillMonth = 11 and 
	BillYear = @Year
	and ClientID=@ClientId),
	[Dec] = 
	(select  sum(Amount) from TBL_BILLING_MASTER 
	where BillMonth = 12 and 
	BillYear = @Year
	and ClientID=@ClientId)
	Where Task_Type = 'Paid'

   Declare @CostPerHour float = 0 ;
   Declare @WTaskType varchar(50)='';
   IF(@ClientId=29)
   BEGIN
		Set @WTaskType='Your Cost @30 Per Hour';
		Set @CostPerHour = 30;
   END
   ELSE
   BEGIN
		Set @WTaskType='Your Cost @25 Per Hour';
		Set @CostPerHour = 25;
   END
	
	INSERT INTO #tempTask(Task_Type) values(@WTaskType)

	Update #tempTask 
	Set 
	Jan = (select  ((sum(CAST(Process_Min as float)) / 60) * @CostPerHour) from TBL_PRODUCTION 
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 1 and 
	 YEAR(Processed_date) = @Year and TBL_PRODUCTION.Active=1 and SubProcess!=0 
	and Client_ID=@ClientId),
	Feb = (select  ((sum(CAST(Process_Min as float)) / 60) * @CostPerHour) from TBL_PRODUCTION
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 2 and 
	 YEAR(Processed_date) = @Year and TBL_PRODUCTION.Active=1 and SubProcess!=0 
	and Client_ID=@ClientId),
	Mar = (select  ((sum(CAST(Process_Min as float)) / 60) * @CostPerHour) from TBL_PRODUCTION 
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 3 and 
	 YEAR(Processed_date) = @Year and TBL_PRODUCTION.Active=1 and SubProcess!=0 
	and Client_ID=@ClientId),
	Apr = (select  ((sum(CAST(Process_Min as float)) / 60) * @CostPerHour) from TBL_PRODUCTION
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 4 and 
	 YEAR(Processed_date) = @Year and TBL_PRODUCTION.Active=1 and SubProcess!=0 
	and Client_ID=@ClientId),
	May = (select  ((sum(CAST(Process_Min as float)) / 60) * @CostPerHour) from TBL_PRODUCTION 
	where Month(Processed_date) = 5 and 
	 YEAR(Processed_date) = @Year and TBL_PRODUCTION.Active=1 and SubProcess!=0 
	and Client_ID=@ClientId),
	Jun = (select  ((sum(CAST(Process_Min as float)) / 60) * @CostPerHour) from TBL_PRODUCTION 
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 6 and  
	 YEAR(Processed_date) = @Year and TBL_PRODUCTION.Active=1 and SubProcess!=0 
	and Client_ID=@ClientId),
	Jul = (select  ((sum(CAST(Process_Min as float)) / 60) * @CostPerHour) from TBL_PRODUCTION 
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 7 and 
	 YEAR(Processed_date) = @Year and TBL_PRODUCTION.Active=1 and SubProcess!=0 
	and Client_ID=@ClientId),
	Aug = (select  ((sum(CAST(Process_Min as float)) / 60) * @CostPerHour) from TBL_PRODUCTION 
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 8 and 
	 YEAR(Processed_date) = @Year and TBL_PRODUCTION.Active=1 and SubProcess!=0 
	and Client_ID=@ClientId),
	Sep = (select  ((sum(CAST(Process_Min as float)) / 60) * @CostPerHour) from TBL_PRODUCTION 
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 9 and 
	 YEAR(Processed_date) = @Year and TBL_PRODUCTION.Active=1 and SubProcess!=0 
	and Client_ID=@ClientId),
	Oct = (select  ((sum(CAST(Process_Min as float)) / 60) * @CostPerHour) from TBL_PRODUCTION
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 10 and  
	 YEAR(Processed_date) = @Year and TBL_PRODUCTION.Active=1 and SubProcess!=0 
	and Client_ID=@ClientId),
	Nov = (select  ((sum(CAST(Process_Min as float)) / 60) * @CostPerHour) from TBL_PRODUCTION 
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 11 and 
	 YEAR(Processed_date) = @Year and TBL_PRODUCTION.Active=1 and SubProcess!=0 
	and Client_ID=@ClientId),
	[Dec] = (select  ((sum(CAST(Process_Min as float)) / 60) * @CostPerHour) from TBL_PRODUCTION 
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 12 and 
	 YEAR(Processed_date) = @Year and TBL_PRODUCTION.Active=1 and SubProcess!=0 
	and Client_ID=@ClientId)
	Where Task_Type = @WTaskType

	INSERT INTO #tempTask(Task_Type) values('Savings')

	Update #tempTask 
	Set 
	Jan = (select  Jan from #tempTask 
	Where Task_Type = @WTaskType)
	- (select  ISNULL(sum(Amount),0) from TBL_BILLING_MASTER 
	where BillMonth = 1 and 
	BillYear = @Year
	and ClientID=@ClientId),
	Feb = (select  Feb from #tempTask 
	Where Task_Type = @WTaskType)- (select  ISNULL(sum(Amount),0) from TBL_BILLING_MASTER 
	where BillMonth = 2 and 
	BillYear = @Year
	and ClientID=@ClientId),
	Mar = (select  Mar from #tempTask 
	Where Task_Type = @WTaskType)- (select  ISNULL(sum(Amount),0) from TBL_BILLING_MASTER 
	where BillMonth = 3 and 
	BillYear = @Year
	and ClientID=@ClientId),
	Apr = (select  Apr from #tempTask 
	Where Task_Type = @WTaskType)- (select  ISNULL(sum(Amount),0) from TBL_BILLING_MASTER 
	where BillMonth = 4 and 
	BillYear = @Year
	and ClientID=@ClientId),
	May = (select  May from #tempTask 
	Where Task_Type = @WTaskType)- (select  ISNULL(sum(Amount),0) from TBL_BILLING_MASTER 
	where BillMonth = 5 and 
	BillYear = @Year
	and ClientID=@ClientId),
	Jun = (select  Jun from #tempTask 
	Where Task_Type = @WTaskType)- (select  ISNULL(sum(Amount),0) from TBL_BILLING_MASTER 
	where BillMonth = 6 and 
	BillYear = @Year
	and ClientID=@ClientId),
	Jul = (select  Jul from #tempTask 
	Where Task_Type = @WTaskType)- (select  ISNULL(sum(Amount),0) from TBL_BILLING_MASTER 
	where BillMonth = 7 and 
	BillYear = @Year
	and ClientID=@ClientId),
	Aug =(select  Aug from #tempTask 
	Where Task_Type = @WTaskType)- (select  ISNULL(sum(Amount),0) from TBL_BILLING_MASTER 
	where BillMonth = 8 and 
	BillYear = @Year
	and ClientID=@ClientId),
	Sep = (select  Sep from #tempTask 
	Where Task_Type = @WTaskType)- (select  ISNULL(sum(Amount),0) from TBL_BILLING_MASTER 
	where BillMonth = 9 and 
	BillYear = @Year
	and ClientID=@ClientId),
	Oct = (select  Oct from #tempTask 
	Where Task_Type = @WTaskType)- (select  ISNULL(sum(Amount),0) from TBL_BILLING_MASTER 
	where BillMonth = 10 and 
	BillYear = @Year
	and ClientID=@ClientId),
	Nov = (select  Nov from #tempTask 
	Where Task_Type = @WTaskType)- (select  ISNULL(sum(Amount),0) from TBL_BILLING_MASTER 
	where BillMonth = 11 and 
	BillYear = @Year
	and ClientID=@ClientId),
	[Dec] = (select  [Dec] from #tempTask 
	Where Task_Type = @WTaskType)- (select  ISNULL(sum(Amount),0) from TBL_BILLING_MASTER 
	where BillMonth = 12 and 
	BillYear = @Year
	and ClientID=@ClientId)
	Where Task_Type = 'Savings'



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
	
	

    Select Task_Type as 'Cost',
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