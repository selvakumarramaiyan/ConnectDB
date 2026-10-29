CREATE PROCEDURE SP_LMS_GetProcessUpdateImages
(
    @UpdateId INT
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        ImageId,
        UpdateId,
        ImagePath,
        ImageName,
        DisplayOrder
    FROM TBL_LMS_ProcessUpdateImages
    WHERE UpdateId = @UpdateId
      AND Active = 1
    ORDER BY DisplayOrder, ImageId;
END;