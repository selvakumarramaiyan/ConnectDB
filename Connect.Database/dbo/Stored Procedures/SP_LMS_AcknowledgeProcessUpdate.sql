CREATE   PROCEDURE SP_LMS_AcknowledgeProcessUpdate  
(  
    @UpdateId INT,  
    @UserId INT  
)  
AS  
BEGIN  
    SET NOCOUNT ON;  
  
    UPDATE TBL_LMS_ProcessUpdate_Acknowledgement  
    SET  
        IsAcknowledged = 1,  
        AcknowledgedDate = GETDATE()  
    WHERE UpdateId = @UpdateId  
      AND UserId = @UserId  
      AND IsAcknowledged = 0;  
END;