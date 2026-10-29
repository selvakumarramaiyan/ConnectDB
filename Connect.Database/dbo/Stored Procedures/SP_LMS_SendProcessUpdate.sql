CREATE   PROCEDURE SP_LMS_SendProcessUpdate  
(  
    @UpdateId INT,  
    @SentById INT,  
    @SentByName NVARCHAR(300)  
)  
AS  
BEGIN  
    SET NOCOUNT ON;  
  
    UPDATE TBL_LMS_ProcessUpdates  
    SET  
        [Status] = 'Sent',  
        SentById = @SentById,  
        SentByName = @SentByName,  
        SentDate = GETDATE()  
    WHERE UpdateId = @UpdateId  
      AND Active = 1;  
  
    INSERT INTO TBL_LMS_ProcessUpdate_Acknowledgement  
    (  
        UpdateId,  
        UserId,  
        EmpId,  
        EmployeeName,  
        IsAcknowledged  
    )  
    SELECT  
        @UpdateId,  
        U.[USER_ID],  
        U.Username,  
        LTRIM(RTRIM(ISNULL(U.First_Name, '') + ' ' + ISNULL(U.Last_Name, ''))),  
        0  
    FROM TBL_USERS_MASTERS U  
    WHERE U.Active = 1  
      AND ISNULL(U.Email, '') <> ''  
      AND NOT EXISTS  
      (  
          SELECT 1  
          FROM TBL_LMS_ProcessUpdate_Acknowledgement A  
          WHERE A.UpdateId = @UpdateId  
            AND A.UserId = U.[USER_ID]  
      );  
END;