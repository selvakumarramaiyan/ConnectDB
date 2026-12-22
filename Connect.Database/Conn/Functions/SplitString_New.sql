CREATE FUNCTION [Conn].[SplitString_New]
(
    @Input NVARCHAR(MAX),
    @Delimiter CHAR(1)
)
RETURNS @Output TABLE (Value INT)
AS
BEGIN
    DECLARE @Start INT = 1, @End INT;

    IF @Input IS NULL OR LTRIM(RTRIM(@Input)) = ''
        RETURN;

    SET @End = CHARINDEX(@Delimiter, @Input);

    WHILE @End > 0
    BEGIN
        INSERT INTO @Output(Value)
        SELECT TRY_CAST(LTRIM(RTRIM(SUBSTRING(@Input, @Start, @End - @Start))) AS INT)
        WHERE LTRIM(RTRIM(SUBSTRING(@Input, @Start, @End - @Start))) <> '';

        SET @Start = @End + 1;
        SET @End = CHARINDEX(@Delimiter, @Input, @Start);
    END

    INSERT INTO @Output(Value)
    SELECT TRY_CAST(LTRIM(RTRIM(SUBSTRING(@Input, @Start, LEN(@Input) - @Start + 1))) AS INT)
    WHERE LTRIM(RTRIM(SUBSTRING(@Input, @Start, LEN(@Input) - @Start + 1))) <> '';

    RETURN;
END