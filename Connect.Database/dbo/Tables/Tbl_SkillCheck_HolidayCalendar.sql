CREATE TABLE [dbo].[Tbl_SkillCheck_HolidayCalendar] (
    [HolidayDate] DATE           NOT NULL,
    [HolidayName] NVARCHAR (250) NOT NULL,
    [Active]      BIT            CONSTRAINT [DF_SkillCheck_Holiday_Active] DEFAULT ((1)) NOT NULL,
    [CreatedDate] DATETIME2 (0)  CONSTRAINT [DF_SkillCheck_Holiday_Created] DEFAULT (sysdatetime()) NOT NULL,
    CONSTRAINT [PK_SkillCheck_Holiday] PRIMARY KEY CLUSTERED ([HolidayDate] ASC)
);

