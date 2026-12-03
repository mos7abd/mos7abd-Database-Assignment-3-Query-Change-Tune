
-- Task 4
USE [LmsTrainingLab];
GO

-- Get the most recent term that has sections
DECLARE @Task4SourceTermId INT;
DECLARE @Task4SummerTermId INT;

SELECT TOP (1)
    @Task4SourceTermId = t.Id
FROM [delivery].[AcademicTerms] AS t
WHERE t.Id IN
(
    SELECT s.TermId
    FROM [delivery].[Sections] AS s
)
AND NOT
(
    t.AcademicYear = 2027
    AND t.TermCode = 'SUMMER'
)
ORDER BY t.StartDate DESC;

-- Get Summer 2027 term
SELECT
    @Task4SummerTermId = Id
FROM [delivery].[AcademicTerms]
WHERE AcademicYear = 2027
AND TermCode = 'SUMMER';

-- Copy all sections into Summer 2027
INSERT INTO [delivery].[Sections]
(
    CourseId,
    TermId,
    SectionCode,
    Capacity,
    Location,
    CreatedAtUtc,
    DeliveryMode,
    Status
)
SELECT
    CourseId,
    @Task4SummerTermId,
    SectionCode,
    Capacity,
    Location,
    SYSUTCDATETIME(),
    DeliveryMode,
    Status
FROM [delivery].[Sections]
WHERE TermId = @Task4SourceTermId;

-- Show the new sections
SELECT
    Id,
    CourseId,
    TermId,
    SectionCode,
    Capacity,
    Location,
    DeliveryMode,
    Status
FROM [delivery].[Sections]
WHERE TermId = @Task4SummerTermId
ORDER BY CourseId, SectionCode;
