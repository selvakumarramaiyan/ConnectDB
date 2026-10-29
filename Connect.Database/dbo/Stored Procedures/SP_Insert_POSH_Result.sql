CREATE PROC [dbo].[SP_Insert_POSH_Result]
(
    @Action int,
    @UserId int,
    @EmpId nvarchar(50),
    @Empname nvarchar(500),
    @DepartmentId int,
    @DepartmentName nvarchar(500),
    @CourseId int,
    @CourseName nvarchar(500),
    @Mark real,
    @Total real,
    @Result nvarchar(20),
    @Reason nvarchar(300) = NULL,
    @Attempt int,
    @CreatedDate datetime,
    @Active int
)
AS
BEGIN

    IF (@Action = 1)
    BEGIN
        INSERT INTO TBL_POSH_Result_Details
        (
            UserId, EmpId, Empname, DepartmentId, DepartmentName,
            CourseId, CourseName, Mark, Total, Result,
            Attempt, CreatedDate, Active
        )
        VALUES
        (
            @UserId, @EmpId, @Empname, @DepartmentId, @DepartmentName,
            @CourseId, @CourseName, @Mark, @Total, @Result,
            @Attempt, @CreatedDate, @Active
        );
    END
    ELSE IF (@Action = 2)
    BEGIN
        INSERT INTO TBL_POSH_Result_Details
        (
            UserId, EmpId, Empname, DepartmentId, DepartmentName,
            CourseId, CourseName, Mark, Total, Result,
            Reason, Attempt, CreatedDate, Active
        )
        VALUES
        (
            @UserId, @EmpId, @Empname, @DepartmentId, @DepartmentName,
            @CourseId, @CourseName, @Mark, @Total, @Result,
            @Reason, @Attempt, @CreatedDate, @Active
        );
    END

END