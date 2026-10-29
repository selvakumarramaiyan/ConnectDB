CREATE PROCEDURE SP_LMS_AddProcessUpdateImage
(
    @UpdateId INT,
    @ImagePath NVARCHAR(1000),
    @ImageName NVARCHAR(500),
    @DisplayOrder INT = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO TBL_LMS_ProcessUpdateImages
    (
        UpdateId,
        ImagePath,
        ImageName,
        DisplayOrder,
        CreatedDate,
        Active
    )
    VALUES
    (
        @UpdateId,
        @ImagePath,
        @ImageName,
        @DisplayOrder,
        GETDATE(),
        1
    );

    SELECT CAST(SCOPE_IDENTITY() AS INT) AS ImageId;
END;