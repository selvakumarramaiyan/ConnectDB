CREATE   PROCEDURE SP_LMS_GetPendingProcessUpdateCount  
(  
    @UserId INT  
)  
AS  
BEGIN  
    SET NOCOUNT ON;  
  
    SELECT COUNT(1) AS PendingCount  
    FROM TBL_LMS_ProcessUpdate_Acknowledgement A  
    INNER JOIN TBL_LMS_ProcessUpdates U  
        ON A.UpdateId = U.UpdateId  
    WHERE A.UserId = @UserId  
      AND A.IsAcknowledged = 0  
      AND U.Status = 'Sent'  
      AND U.Active = 1;  
END;