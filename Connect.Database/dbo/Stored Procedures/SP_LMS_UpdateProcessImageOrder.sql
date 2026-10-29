CREATE PROCEDURE SP_LMS_UpdateProcessImageOrder
(
    @ImageId INT,
    @DisplayOrder INT
)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE TBL_LMS_ProcessUpdateImages
    SET DisplayOrder = @DisplayOrder
    WHERE ImageId = @ImageId
      AND Active = 1;
END;