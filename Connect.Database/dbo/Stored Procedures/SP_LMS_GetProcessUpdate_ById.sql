CREATE   PROCEDURE SP_LMS_GetProcessUpdate_ById    
(    
    @UpdateId INT    
)    
AS    
BEGIN    
    SET NOCOUNT ON;    
    
    SELECT    
        UpdateId,    
        Content,    
        ProcessName,    
        EffectiveDate,    
    
        EmailSubject,    
        EmailContent,    
    
        ImagePath,    
        ImageName,    
    
        [Status],    
        CreatedById,    
        CreatedByName,    
        CreatedDate,    
        SentById,    
        SentByName,    
        SentDate,    
        Active    
    FROM TBL_LMS_ProcessUpdates    
    WHERE UpdateId = @UpdateId    
      AND Active = 1;    
END;