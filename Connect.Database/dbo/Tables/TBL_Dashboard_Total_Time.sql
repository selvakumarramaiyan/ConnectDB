CREATE TABLE [dbo].[TBL_Dashboard_Total_Time] (
    [Uid]              INT            IDENTITY (1, 1) NOT NULL,
    [TotalProcessTime] NVARCHAR (500) NULL,
    [ProcessId]        INT            NULL,
    [Jan]              INT            NULL,
    [Feb]              INT            NULL,
    [Mar]              INT            NULL,
    [Apr]              INT            NULL,
    [May]              INT            NULL,
    [Jun]              INT            NULL,
    [Jul]              INT            NULL,
    [Aug]              INT            NULL,
    [Sep]              INT            NULL,
    [Oct]              INT            NULL,
    [Nov]              INT            NULL,
    [Dec]              INT            NULL,
    [Total]            INT            NULL,
    [Year]             INT            NULL,
    [ClientID]         INT            NULL,
    [Active]           INT            NULL,
    CONSTRAINT [PK_TBL_Dashboard_Total_Time] PRIMARY KEY CLUSTERED ([Uid] ASC)
);

