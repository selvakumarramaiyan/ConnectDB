CREATE PROCEDURE SP_Insert_Attendance_History        
    @Name nvarchar(500),        
    @EmailID nvarchar(300),        
    @UserID int,        
    @EmployeeID nvarchar(50),        
    @Date nvarchar(60),        
    @ClockIn nvarchar(60),        
    @ClockOut nvarchar(60),        
    @ComputerName nvarchar(200),        
    @Location nvarchar(300),        
    @Department nvarchar(300),        
    @TotalTime nvarchar(60),        
    @OfficeTime nvarchar(60),        
    @ActiveTime nvarchar(60),        
    @Productive nvarchar(60),        
    @Unproductive nvarchar(60),        
    @Neutral nvarchar(60),        
    @IdleTime nvarchar(60),        
    @OfflineTime nvarchar(60),        
    @Productivity decimal(5, 2),        
    @TotalTimeMinutes decimal(10, 2),        
    @TotalTimeHours decimal(12, 10),        
    @OfficeTimeMinutes decimal(10, 2),        
    @OfficeTimeHours decimal(12, 10),        
    @ActiveTimeMinutes decimal(10, 2),        
    @ProductiveMinutes decimal(10, 2),        
    @UnproductiveMinutes decimal(10, 2),        
    @NeutralMinutes decimal(10, 2),        
    @IdleTimeMinutes decimal(10, 2),        
    @OfflineTimeMinutes decimal(10, 2),        
    @Active int,    
    @PA int,    
 @Practice_Area varchar(100),  
 @DOJ Date,
  @ShiftType varchar(50)
AS        
BEGIN        
    INSERT INTO TBL_Attendance_History (        
        Name, EmailID, UserID, EmployeeID, Date, ClockIn, ClockOut,        
        ComputerName, Location, Department, TotalTime, OfficeTime,        
        ActiveTime, Productive, Unproductive, Neutral, IdleTime,        
        OfflineTime, Productivity, TotalTimeMinutes, TotalTimeHours,        
        OfficeTimeMinutes, OfficeTimeHours, ActiveTimeMinutes,        
        ProductiveMinutes, UnproductiveMinutes, NeutralMinutes,        
        IdleTimeMinutes, OfflineTimeMinutes, Active, PA, Practice_Area, DOJ, ShiftType         
    )        
    VALUES (        
        @Name, @EmailID, @UserID, @EmployeeID, @Date, @ClockIn, @ClockOut,        
        @ComputerName, @Location, @Department, @TotalTime, @OfficeTime,        
        @ActiveTime, @Productive, @Unproductive, @Neutral, @IdleTime,        
        @OfflineTime, @Productivity, @TotalTimeMinutes, @TotalTimeHours,        
        @OfficeTimeMinutes, @OfficeTimeHours, @ActiveTimeMinutes,        
        @ProductiveMinutes, @UnproductiveMinutes, @NeutralMinutes,        
        @IdleTimeMinutes, @OfflineTimeMinutes, @Active, @PA, @Practice_Area, @DOJ, @ShiftType         
    )        
END;