CREATE   PROCEDURE [Conn].SP_InsertPasswordRetrievalLog_Dig
    @EmailID NVARCHAR(320),
    @GivenPassword NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    SET ANSI_WARNINGS ON;

    INSERT INTO [Conn].Tbl_Password_RetrievalLog
    (
        EmailID,
        GivenPassword
    )
    VALUES
    (
        @EmailID,
        @GivenPassword
    );
END;