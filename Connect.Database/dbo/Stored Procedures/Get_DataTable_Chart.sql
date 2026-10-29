/*==========================================================================================       
Author:        CreateDate/MofidiedDate  Description    
Renish Vekariya   07-05-2023            Dashboard Solid details  
    
exec [Get_DataTable_Chart] '2023',12
============================================================================================*/  
CREATE PROCEDURE [dbo].[Get_DataTable_Chart]
	@Year nvarchar(50),
	@ClientId int = 0
AS
BEGIN
	SET NOCOUNT ON;

	CREATE table #tempTask(Task_Type nvarchar(50),Jan float,Feb float,Mar float,Apr float,
	May float,Jun float,Jul float,Aug float,Sep float,Oct float,Nov float,
	[Dec] float,YTD float)

	INSERT INTO #tempTask(Task_Type) values('Hours')
	Update #tempTask 
	Set Jan = 
	(select  sum(CAST(Process_Min as float))  / 60 from TBL_PRODUCTION 
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 1 and 
	YEAR(Processed_date) = @Year
	and Client_ID=@ClientId and SubProcess!=0 and TBL_PRODUCTION.Active=1),
	Feb = 
	(select  sum(CAST(Process_Min as float))  / 60 from TBL_PRODUCTION 
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 2 and 
	YEAR(Processed_date) = @Year
	and Client_ID=@ClientId and SubProcess!=0 and TBL_PRODUCTION.Active=1),
	Mar = 
	(select  sum(CAST(Process_Min as float))  / 60 from TBL_PRODUCTION 
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 3 and 
	YEAR(Processed_date) = @Year
	and Client_ID=@ClientId and SubProcess!=0 and TBL_PRODUCTION.Active=1),
	Apr= 
	(select  sum(CAST(Process_Min as float))  / 60 from TBL_PRODUCTION 
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 4 and 
	YEAR(Processed_date) = @Year
	and Client_ID=@ClientId and SubProcess!=0 and TBL_PRODUCTION.Active=1),
	May = 
	(select  sum(CAST(Process_Min as float))  / 60 from TBL_PRODUCTION
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 5 and 
	YEAR(Processed_date) = @Year
	and Client_ID=@ClientId and SubProcess!=0 and TBL_PRODUCTION.Active=1),
	Jun = 
	(select  sum(CAST(Process_Min as float))  / 60 from TBL_PRODUCTION
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 6 and 
	YEAR(Processed_date) = @Year
	and Client_ID=@ClientId and SubProcess!=0 and TBL_PRODUCTION.Active=1),
	Jul = 
	(select  sum(CAST(Process_Min as float))  / 60 from TBL_PRODUCTION 
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 7 and 
	YEAR(Processed_date) = @Year
	and Client_ID=@ClientId and SubProcess!=0 and TBL_PRODUCTION.Active=1),
	Aug = 
	(select  sum(CAST(Process_Min as float))  / 60 from TBL_PRODUCTION
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 8 and 
	YEAR(Processed_date) = @Year
	and Client_ID=@ClientId and SubProcess!=0 and TBL_PRODUCTION.Active=1),
	Sep = 
	(select  sum(CAST(Process_Min as float))  / 60 from TBL_PRODUCTION 
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 9 and 
	YEAR(Processed_date) = @Year
	and Client_ID=@ClientId and SubProcess!=0 and TBL_PRODUCTION.Active=1),
	Oct= 
	(select  sum(CAST(Process_Min as float))  / 60 from TBL_PRODUCTION 
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 10 and 
	YEAR(Processed_date) = @Year
	and Client_ID=@ClientId and SubProcess!=0 and TBL_PRODUCTION.Active=1),
	Nov= 
	(select  sum(CAST(Process_Min as float))  / 60 from TBL_PRODUCTION 
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 11 and 
	YEAR(Processed_date) = @Year
	and Client_ID=@ClientId and SubProcess!=0 and TBL_PRODUCTION.Active=1),
	[Dec] = 
	(select  sum(CAST(Process_Min as float))  / 60 from TBL_PRODUCTION 
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 12 and 
	YEAR(Processed_date) = @Year
	and Client_ID=@ClientId and SubProcess!=0 and TBL_PRODUCTION.Active=1)
	Where Task_Type = 'Hours'


	INSERT INTO #tempTask(Task_Type) values('Units')
	Update #tempTask 
	Set Jan = 
	(select  COUNT(ProductionID) from TBL_PRODUCTION 
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 1 and 
	YEAR(Processed_date) = @Year
	and Client_ID=@ClientId and SubProcess!=0 and TBL_PRODUCTION.Active=1),
	Feb = 
	(select  COUNT(ProductionID) from TBL_PRODUCTION 
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 2 and 
	YEAR(Processed_date) = @Year
	and Client_ID=@ClientId and SubProcess!=0 and TBL_PRODUCTION.Active=1),
	Mar = 
	(select  COUNT(ProductionID) from TBL_PRODUCTION 
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 3 and 
	YEAR(Processed_date) = @Year
	and Client_ID=@ClientId and SubProcess!=0 and TBL_PRODUCTION.Active=1),
	Apr= 
	(select  COUNT(ProductionID) from TBL_PRODUCTION 
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 4 and 
	YEAR(Processed_date) = @Year
	and Client_ID=@ClientId and SubProcess!=0 and TBL_PRODUCTION.Active=1),
	May = 
	(select  COUNT(ProductionID) from TBL_PRODUCTION
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 5 and 
	YEAR(Processed_date) = @Year
	and Client_ID=@ClientId and SubProcess!=0 and TBL_PRODUCTION.Active=1),
	Jun = 
	(select  COUNT(ProductionID) from TBL_PRODUCTION
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 6 and 
	YEAR(Processed_date) = @Year
	and Client_ID=@ClientId and SubProcess!=0 and TBL_PRODUCTION.Active=1),
	Jul = 
	(select  COUNT(ProductionID) from TBL_PRODUCTION 
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 7 and 
	YEAR(Processed_date) = @Year
	and Client_ID=@ClientId and SubProcess!=0 and TBL_PRODUCTION.Active=1),
	Aug = 
	(select  COUNT(ProductionID) from TBL_PRODUCTION
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 8 and 
	YEAR(Processed_date) = @Year
	and Client_ID=@ClientId and SubProcess!=0 and TBL_PRODUCTION.Active=1),
	Sep = 
	(select  COUNT(ProductionID) from TBL_PRODUCTION 
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 9 and 
	YEAR(Processed_date) = @Year
	and Client_ID=@ClientId and SubProcess!=0 and TBL_PRODUCTION.Active=1),
	Oct= 
	(select  COUNT(ProductionID) from TBL_PRODUCTION 
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 10 and 
	YEAR(Processed_date) = @Year
	and Client_ID=@ClientId and SubProcess!=0 and TBL_PRODUCTION.Active=1),
	Nov= 
	(select  COUNT(ProductionID) from TBL_PRODUCTION 
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 11 and 
	YEAR(Processed_date) = @Year
	and Client_ID=@ClientId and SubProcess!=0 and TBL_PRODUCTION.Active=1),
	[Dec] = 
	(select  COUNT(ProductionID) from TBL_PRODUCTION 
	INNER JOIN TBL_CLIENT_COMPILED ON TBL_CLIENT_COMPILED.CompiledID = TBL_PRODUCTION.Process 
and TBL_CLIENT_COMPILED.ClientID =@ClientId and IsGoverance=0 and TBL_CLIENT_COMPILED.Active=1 and PSID!=''
	where Month(Processed_date) = 12 and 
	YEAR(Processed_date) = @Year
	and Client_ID=@ClientId and SubProcess!=0 and TBL_PRODUCTION.Active=1)
	Where Task_Type = 'Units'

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
	
	

    Select Task_Type as 'UTILIZATION',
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