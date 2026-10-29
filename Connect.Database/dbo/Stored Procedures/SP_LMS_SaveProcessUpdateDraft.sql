CREATE PROCEDURE SP_LMS_SaveProcessUpdateDraft
(
    @UpdateId INT = NULL,

    @Content NVARCHAR(MAX) = NULL,
    @ProcessName NVARCHAR(500) = NULL,
    @EffectiveDate DATE = NULL,

    @EmailSubject NVARCHAR(500),
    @EmailContent NVARCHAR(MAX),

    @CreatedById INT,
    @CreatedByName NVARCHAR(500)
)
AS
BEGIN
    SET NOCOUNT ON;

    IF ISNULL(@UpdateId, 0) = 0
    BEGIN
        INSERT INTO TBL_LMS_ProcessUpdates
        (
            Content,
            ProcessName,
            EffectiveDate,
            EmailSubject,
            EmailContent,
            [Status],
            CreatedById,
            CreatedByName,
            CreatedDate,
            Active
        )
        VALUES
        (
            @Content,
            @ProcessName,
            @EffectiveDate,
            @EmailSubject,
            @EmailContent,
            'Draft',
            @CreatedById,
            @CreatedByName,
            GETDATE(),
            1
        );

        SELECT CAST(SCOPE_IDENTITY() AS INT) AS UpdateId;
    END
    ELSE
    BEGIN
        UPDATE TBL_LMS_ProcessUpdates
        SET
            Content = @Content,
            ProcessName = @ProcessName,
            EffectiveDate = @EffectiveDate,
            EmailSubject = @EmailSubject,
            EmailContent = @EmailContent
        WHERE UpdateId = @UpdateId
        AND [Status] = 'Draft';

        SELECT @UpdateId AS UpdateId;
    END
END;