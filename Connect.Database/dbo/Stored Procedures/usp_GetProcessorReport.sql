CREATE PROCEDURE dbo.usp_GetProcessorReport      
(      
    @FromDate DATE = NULL,      
    @ToDate DATE = NULL,      
    @ProcessedBy INT = NULL,      
    @PracticeArea INT = NULL,      
    @ReportingManager INT = NULL,      
    @Shift VARCHAR(50) = NULL,      
    @Month INT = NULL,      
    @Year INT = NULL      
)      
AS      
BEGIN      
    SET NOCOUNT ON;      
      
    ;WITH UserHierarchy AS  
    (  
        SELECT  
            U.User_ID,  
            U.Reporting_manager  
        FROM dbo.TBL_USERS_MASTERS U  
        WHERE U.User_ID = @ReportingManager  
          AND U.Active = 1  
          AND @ReportingManager IS NOT NULL  
  
        UNION ALL  
  
        SELECT  
            U.User_ID,  
            U.Reporting_manager  
        FROM dbo.TBL_USERS_MASTERS U  
        INNER JOIN UserHierarchy H  
            ON U.Reporting_manager = H.User_ID  
        WHERE U.Active = 1  
    ),  
    ProductionData AS      
    (      
        SELECT      
            P.Processed_By,      
      
            CAST(      
                DATEDIFF(DAY, U.DOJ, GETDATE()) / 365.25      
                AS DECIMAL(10,1)      
            ) AS Tenure,      
      
            U.ShiftType,      
      
            U.First_Name + ' ' + U.Last_Name AS Processor,     
       
            U.Username AS Employee_ID,     
    
            COUNT(*) AS TotalCount,      
      
            SUM(      
                CASE      
                    WHEN P.Client_ID <> 86      
                    THEN ISNULL(P.Process_Min_Decimal, 0)      
                    ELSE 0      
                END      
            ) AS TotalTime,      
      
            CAST(      
                SUM(      
                    CASE      
                        WHEN P.Client_ID = 86      
                        THEN ISNULL(P.Process_Min_Decimal, 0)      
                        ELSE 0      
                    END      
                ) / 60.0      
                AS DECIMAL(10,2)      
            ) AS TotalInternalTime,      
      
            H.Practice,      
      
            U.Reporting_manager,      
      
            L.First_Name + ' ' + L.Last_Name AS RP      
      
        FROM dbo.TBL_PRODUCTION P      
      
        INNER JOIN dbo.TBL_USERS_MASTERS U      
            ON U.User_ID = P.Processed_By      
      
        INNER JOIN dbo.TBL_PRACTICE_AREA_MASTER H      
            ON H.PrId = U.PA      
      
        INNER JOIN dbo.TBL_USERS_MASTERS L      
            ON L.User_ID = U.Reporting_manager      
      
        INNER JOIN dbo.TBL_CLIENT_COMPILED G      
            ON P.Process = G.CompiledID      
      
        WHERE      
            P.Active = 1      
      
            /* Production date filter */      
            AND      
            (      
                (      
                    @FromDate IS NOT NULL      
                    AND @ToDate IS NOT NULL      
                    AND P.Processed_date >= @FromDate      
                    AND P.Processed_date < DATEADD(DAY, 1, @ToDate)      
                )      
                OR      
                (      
                    @FromDate IS NOT NULL      
                    AND @ToDate IS NULL      
                    AND P.Processed_date >= @FromDate      
                    AND P.Processed_date < DATEADD(DAY, 1, @FromDate)      
                )      
                OR      
                (      
                    @FromDate IS NULL      
                    AND @ToDate IS NOT NULL      
                    AND P.Processed_date >= @ToDate      
                    AND P.Processed_date < DATEADD(DAY, 1, @ToDate)      
                )      
                OR      
                (      
                    @FromDate IS NULL      
                    AND @ToDate IS NULL      
                )      
            )      
      
            /* Production month/year filter */      
            AND      
            (      
                @Month IS NULL      
                OR MONTH(P.Processed_date) = @Month      
            )      
      
            AND      
            (      
    @Year IS NULL      
                OR YEAR(P.Processed_date) = @Year      
            )      
      
            /* Optional filters */      
            AND      
            (      
                @ProcessedBy IS NULL      
                OR P.Processed_By = @ProcessedBy      
            )      
      
            AND      
            (      
                @PracticeArea IS NULL      
                OR U.PA = @PracticeArea      
            )      
      
            AND      
            (      
                @ReportingManager IS NULL      
                OR EXISTS  
                (  
                    SELECT 1  
                    FROM UserHierarchy UH  
                    WHERE UH.User_ID = P.Processed_By  
                )  
            )      
      
            AND      
            (      
                @Shift IS NULL      
                OR P.Shift = @Shift      
            )      
      
        GROUP BY      
            P.Processed_By,      
            U.DOJ,      
            U.ShiftType,      
            U.First_Name,      
            U.Last_Name,     
            U.Username,    
            U.Reporting_manager,      
            H.Practice,      
            L.First_Name,      
            L.Last_Name      
    ),      
      
    QCAudit AS      
    (      
        SELECT      
            P.QC_CreatedBy AS Processed_By,      
      
            CAST(      
                DATEDIFF(DAY, U.DOJ, GETDATE()) / 365.25      
                AS DECIMAL(10,1)      
            ) AS Tenure,      
      
            U.ShiftType,      
      
            U.First_Name + ' ' + U.Last_Name AS Processor,      
         
            U.Username AS Employee_ID,    
    
            H.Practice,      
      
            U.Reporting_manager,      
      
            L.First_Name + ' ' + L.Last_Name AS RP,      
      
            CAST(      
                SUM(      
                    CASE      
                        WHEN TRY_CAST(P.QC_Time AS TIME) IS NOT NULL      
                        THEN DATEDIFF(      
                            SECOND,      
                            CAST('00:00:00' AS TIME),      
                            TRY_CAST(P.QC_Time AS TIME)      
                        )      
                        ELSE 0      
                    END      
                ) / 3600.0      
                AS DECIMAL(10,2)      
            ) AS TotalAuditTime      
      
        FROM dbo.TBL_PRODUCTION P      
      
        INNER JOIN dbo.TBL_USERS_MASTERS U      
            ON U.User_ID = P.QC_CreatedBy      
      
        INNER JOIN dbo.TBL_PRACTICE_AREA_MASTER H      
            ON H.PrId = U.PA      
      
        INNER JOIN dbo.TBL_USERS_MASTERS L      
            ON L.User_ID = U.Reporting_manager      
      
        WHERE      
            P.Active = 1      
      
            AND P.QC_CreatedBy IS NOT NULL      
      
            /*      
                Audit date filter:      
                use QC_Createddate instead of Processed_date      
            */      
            AND      
            (      
                (      
                    @FromDate IS NOT NULL      
                    AND @ToDate IS NOT NULL      
                    AND P.QC_Createddate >= @FromDate      
                    AND P.QC_Createddate < DATEADD(DAY, 1, @ToDate)      
                )      
                OR      
                (      
                    @FromDate IS NOT NULL      
                    AND @ToDate IS NULL      
                    AND P.QC_Createddate >= @FromDate      
                    AND P.QC_Createddate < DATEADD(DAY, 1, @FromDate)      
                )      
                OR      
                (      
                    @FromDate IS NULL      
                    AND @ToDate IS NOT NULL      
                    AND P.QC_Createddate >= @ToDate      
                    AND P.QC_Createddate < DATEADD(DAY, 1, @ToDate)      
                )      
                OR      
                (      
                    @FromDate IS NULL      
                    AND @ToDate IS NULL      
                )      
            )      
      
            /*      
                Audit month/year filter:      
                use QC_Createddate       
            */      
            AND      
            (      
                @Month IS NULL      
                OR MONTH(P.QC_Createddate) = @Month      
            )      
      
            AND      
            (      
                @Year IS NULL      
                OR YEAR(P.QC_Createddate) = @Year      
            )      
      
            /* Optional audit employee filters */      
            AND      
            (      
                @ProcessedBy IS NULL      
                OR P.QC_CreatedBy = @ProcessedBy      
            )      
      
            AND      
            (      
                @PracticeArea IS NULL      
                OR U.PA = @PracticeArea      
            )      
      
            AND      
            (      
                @ReportingManager IS NULL      
                OR EXISTS  
                (  
                    SELECT 1  
                    FROM UserHierarchy UH  
                    WHERE UH.User_ID = P.QC_CreatedBy  
                )  
            )      
      
            AND      
            (      
                @Shift IS NULL      
                OR U.ShiftType = @Shift      
            )      
      
        GROUP BY      
            P.QC_CreatedBy,      
            U.DOJ,      
            U.ShiftType,      
            U.First_Name,      
            U.Last_Name,     
            U.Username,    
            U.Reporting_manager,      
            H.Practice,      
            L.First_Name,      
            L.Last_Name      
    )      
      
    SELECT      
        ISNULL(P.Processed_By, Q.Processed_By) AS Processed_By,      
      
        ISNULL(P.Tenure, Q.Tenure) AS Tenure,      
      
        ISNULL(P.ShiftType, Q.ShiftType) AS ShiftType,      
      
        ISNULL(P.Processor, Q.Processor) AS Processor,      
        
        ISNULL(P.Employee_ID, Q.Employee_ID) AS Employee_ID,            
    
        ISNULL(P.TotalCount, 0) AS TotalCount,      
      
        ISNULL(P.TotalTime, 0) AS TotalTime,      
      
        ISNULL(P.TotalInternalTime, 0) AS TotalInternalTime,      
      
        ISNULL(Q.TotalAuditTime, 0) AS TotalAuditTime,      
      
        ISNULL(P.Practice, Q.Practice) AS Practice,      
      
        ISNULL(      
            P.Reporting_manager,      
            Q.Reporting_manager      
        ) AS Reporting_manager,      
      
        ISNULL(P.RP, Q.RP) AS RP      
      
    FROM ProductionData P      
      
    FULL OUTER JOIN QCAudit Q      
        ON Q.Processed_By = P.Processed_By      
      
    ORDER BY      
        ISNULL(P.Processor, Q.Processor);      
END;