CREATE TABLE [dbo].[TBL_Dashboard_Emp_Req_Process] (
    [Uid]           INT            IDENTITY (1, 1) NOT NULL,
    [EmpReqProcess] NVARCHAR (500) NULL,
    [ProcessId]     INT            NULL,
    [Jan]           REAL           NULL,
    [Feb]           REAL           NULL,
    [Mar]           REAL           NULL,
    [Apr]           REAL           NULL,
    [May]           REAL           NULL,
    [Jun]           REAL           NULL,
    [Jul]           REAL           NULL,
    [Aug]           REAL           NULL,
    [Sep]           REAL           NULL,
    [Oct]           REAL           NULL,
    [Nov]           REAL           NULL,
    [Dec]           REAL           NULL,
    [Total]         REAL           NULL,
    [Year]          INT            NULL,
    [ClientID]      INT            NULL,
    [Active]        INT            NULL,
    CONSTRAINT [PK_TBL_Dashboard_Emp_Req_Process] PRIMARY KEY CLUSTERED ([Uid] ASC)
);

