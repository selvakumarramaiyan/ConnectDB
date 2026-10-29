CREATE   PROCEDURE SP_LMS_GetProcessUpdates_Employee    
(    
    @UserId INT    
)    
AS    
BEGIN    
    SET NOCOUNT ON;    
    
    SELECT    
        U.UpdateId,    
        U.ProcessName,    
        U.EffectiveDate,    
    
        U.Content,    
        U.ImagePath,    
        U.ImageName,    
    
        U.SentDate,    
        A.IsAcknowledged,    
        A.AcknowledgedDate    
    FROM TBL_LMS_ProcessUpdates U    
    INNER JOIN TBL_LMS_ProcessUpdate_Acknowledgement A    
        ON U.UpdateId = A.UpdateId    
    WHERE A.UserId = @UserId    
      AND U.[Status] = 'Sent'    
      AND U.Active = 1    
    ORDER BY    
        A.IsAcknowledged ASC,    
        U.SentDate DESC;    
END;