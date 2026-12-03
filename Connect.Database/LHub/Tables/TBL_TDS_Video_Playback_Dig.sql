
/*
    Created By   : Vasudevan M
    Created Date : 2026-11-24
    Table        : LHub.TBL_TDS_Video_Playback_Dig

    Description  :
        Maintains authenticated employee playback sessions,
        validated video progress, heartbeat timestamps
        and completion status for CONNECT Learn Hub.
*/

CREATE TABLE LHub.TBL_TDS_Video_Playback_Dig
(
    PlaybackId UNIQUEIDENTIFIER NOT NULL,

    UserId INT NOT NULL,

    VId INT NOT NULL,

    DurationSeconds FLOAT NOT NULL,

    LastPosition FLOAT NOT NULL
        CONSTRAINT DF_TDS_Playback_LastPosition_Dig
        DEFAULT (0),

    MaxValidatedPosition FLOAT NOT NULL
        CONSTRAINT DF_TDS_Playback_MaxPosition_Dig
        DEFAULT (0),

    LastHeartbeatUtc DATETIME2(3) NOT NULL,

    IsValid BIT NOT NULL
        CONSTRAINT DF_TDS_Playback_IsValid_Dig
        DEFAULT (1),

    IsCompleted BIT NOT NULL
        CONSTRAINT DF_TDS_Playback_IsCompleted_Dig
        DEFAULT (0),

    CreatedOnUtc DATETIME2(3) NOT NULL
        CONSTRAINT DF_TDS_Playback_CreatedOn_Dig
        DEFAULT (SYSUTCDATETIME()),

    CONSTRAINT PK_TDS_Video_Playback_Dig
        PRIMARY KEY (PlaybackId),

    CONSTRAINT CK_TDS_Playback_Duration_Dig
        CHECK (DurationSeconds > 0)
);
GO

CREATE INDEX IX_TDS_Playback_UserVideo_Dig
ON LHub.TBL_TDS_Video_Playback_Dig
(
    UserId,
    VId,
    CreatedOnUtc DESC
);
GO
