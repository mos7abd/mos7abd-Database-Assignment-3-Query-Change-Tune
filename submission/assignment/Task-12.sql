-- Task 12: The Auditors Are Coming
-- 12.1 Update DSAI Pass Marks and Record the Changes

DECLARE @DepartmentId INT;

SELECT @DepartmentId = Id
FROM [academic].[Departments]
WHERE Code = 'DSAI';


DECLARE @Changes TABLE
(
    CourseId INT,
    CourseCode VARCHAR(30),
    OldPassingScore DECIMAL(5,2),
    NewPassingScore DECIMAL(5,2)
);


BEGIN TRANSACTION;

UPDATE [academic].[Courses]
SET [PassingScore] = 70
OUTPUT
    INSERTED.Id,
    INSERTED.Code,
    DELETED.PassingScore,
    INSERTED.PassingScore
INTO @Changes
WHERE [DepartmentId] = @DepartmentId
  AND [PassingScore] <> 70;


INSERT INTO [operations].[AuditLogs]
(
    [OccurredAtUtc],
    [ActorUserId],
    [ActionCode],
    [EntitySchema],
    [EntityName],
    [EntityKey],
    [OldValuesJson],
    [NewValuesJson]
)
SELECT
    SYSUTCDATETIME(),
    TRY_CONVERT(BIGINT, SESSION_CONTEXT(N'UserId')),
    'COURSE_PASS_MARK_CHANGED',
    'academic',
    'Courses',
    CONVERT(NVARCHAR(200), CourseId),
    (
        SELECT
            CourseId,
            CourseCode,
            OldPassingScore
        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
    ),
    (
        SELECT
            CourseId,
            CourseCode,
            NewPassingScore,
            ORIGINAL_LOGIN() AS ChangedBy
        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
    )
FROM @Changes;

COMMIT TRANSACTION;


-- Verify the recorded changes
SELECT TOP (20)
    [Id],
    [OccurredAtUtc],
    [ActorUserId],
    [ActionCode],
    [EntityKey],
    [OldValuesJson],
    [NewValuesJson]
FROM [operations].[AuditLogs]
WHERE [ActionCode] = 'COURSE_PASS_MARK_CHANGED'
  AND [EntityName] = 'Courses'
ORDER BY [Id] DESC;

-- 12.2 Create Announcements Archive Table
CREATE TABLE [communication].[AnnouncementsArchive]
(
    [Id] BIGINT NOT NULL,
    [SectionId] BIGINT NULL,
    [Title] NVARCHAR(200) NOT NULL,
    [Body] NVARCHAR(MAX) NOT NULL,
    [PublishedAtUtc] DATETIME2(0) NULL,
    [ExpiresAtUtc] DATETIME2(0) NULL,
    [CreatedByUserId] BIGINT NOT NULL,
    [CreatedAtUtc] DATETIME2(0) NOT NULL,
    [UpdatedAtUtc] DATETIME2(0) NOT NULL,
    [Status] TINYINT NOT NULL,
    [ArchivedAtUtc] DATETIME2(0) NOT NULL
        DEFAULT SYSUTCDATETIME(),

    CONSTRAINT [PK_AnnouncementsArchive]
        PRIMARY KEY CLUSTERED ([Id])
);

-- 12.2 Preview Announcements Expired More Than 6 Months Ago

SELECT
    [Id],
    [Title],
    [ExpiresAtUtc],
    [Status]
FROM [communication].[Announcements]
WHERE [ExpiresAtUtc] < DATEADD(MONTH, -6, SYSUTCDATETIME())
ORDER BY [ExpiresAtUtc];

-- 12.2 Archive and Delete Announcements Expired More Than 6 Months Ago
DELETE FROM [communication].[Announcements]
OUTPUT
    DELETED.[Id],
    DELETED.[SectionId],
    DELETED.[Title],
    DELETED.[Body],
    DELETED.[PublishedAtUtc],
    DELETED.[ExpiresAtUtc],
    DELETED.[CreatedByUserId],
    DELETED.[CreatedAtUtc],
    DELETED.[UpdatedAtUtc],
    DELETED.[Status],
    SYSUTCDATETIME()
INTO [communication].[AnnouncementsArchive]
(
    [Id],
    [SectionId],
    [Title],
    [Body],
    [PublishedAtUtc],
    [ExpiresAtUtc],
    [CreatedByUserId],
    [CreatedAtUtc],
    [UpdatedAtUtc],
    [Status],
    [ArchivedAtUtc]
)
WHERE [ExpiresAtUtc] < DATEADD(MONTH, -6, SYSUTCDATETIME());


-- 12.2 Verify Archived and Deleted Announcements
SELECT
    COUNT(*) AS ArchivedAnnouncements
FROM [communication].[AnnouncementsArchive];


SELECT
    COUNT(*) AS RemainingExpiredAnnouncements
FROM [communication].[Announcements]
WHERE [ExpiresAtUtc] < DATEADD(MONTH, -6, SYSUTCDATETIME());