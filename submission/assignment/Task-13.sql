-- Task 13: The Nightly Website Sync
-- Step 1: Create the Website Course Catalog

-- I reviewed the database schema and the tables related to courses,
-- but I could not identify an existing table responsible for the
-- public website's course catalog.
--
-- The [academic].[Courses] table contains the original course data,
-- so I need a separate table to represent the website's catalog
-- and synchronize it with the source courses.
--
-- This table will store the course information displayed on the website.
-- IsVisible will be used to hide inactive courses without deleting them.


    CREATE SCHEMA website
   Go

CREATE TABLE [website].[CourseCatalog]
(
    [CourseId] INT NOT NULL PRIMARY KEY,
    [CourseCode] VARCHAR(30) NOT NULL,
    [CourseTitle] NVARCHAR(200) NOT NULL,
    [CreditHours] DECIMAL(4,2) NOT NULL,
    [IsVisible] BIT NOT NULL DEFAULT 1
);

-- Step 2: Synchronize Active Courses with the Website Catalog
GO
MERGE [website].[CourseCatalog] AS Target
USING
(
    SELECT
        [Id],
        [Code],
        [Title],
        [CreditHours]
    FROM [academic].[Courses]
    WHERE [IsActive] = 1
) AS Source
ON Target.[CourseId] = Source.[Id]

WHEN MATCHED
    AND
    (
        Target.[CourseCode] <> Source.[Code]
        OR Target.[CourseTitle] <> Source.[Title]
        OR Target.[CreditHours] <> Source.[CreditHours]
        OR Target.[IsVisible] = 0
    )
THEN
    UPDATE SET
        Target.[CourseCode] = Source.[Code],
        Target.[CourseTitle] = Source.[Title],
        Target.[CreditHours] = Source.[CreditHours],
        Target.[IsVisible] = 1

WHEN NOT MATCHED BY TARGET
THEN
    INSERT
    (
        [CourseId],
        [CourseCode],
        [CourseTitle],
        [CreditHours],
        [IsVisible]
    )
    VALUES
    (
        Source.[Id],
        Source.[Code],
        Source.[Title],
        Source.[CreditHours],
        1
    )

WHEN NOT MATCHED BY SOURCE
    AND Target.[IsVisible] = 1
THEN
    UPDATE SET
        Target.[IsVisible] = 0

OUTPUT
    $action AS [Action],
    INSERTED.[CourseId],
    INSERTED.[CourseCode],
    INSERTED.[CourseTitle],
    INSERTED.[CreditHours],
    INSERTED.[IsVisible];


-- Step 3: Prepare the Synchronization Test
-- Rename one course and deactivate another course

UPDATE [academic].[Courses]
SET
    [Title] = CASE
        WHEN [Id] = 207 THEN N'Introduction to Data Analysis - Updated'
        ELSE [Title]
    END,
    [IsActive] = CASE
        WHEN [Id] = 206 THEN 0
        ELSE [IsActive]
    END
WHERE [Id] IN (206, 207);


-- Verify the source changes

SELECT
    [Id],
    [Code],
    [Title],
    [IsActive]
FROM [academic].[Courses]
WHERE [Id] IN (206, 207);

-- Step 4: Run the Previous Synchronization Statement Again
-- Re-execute Step 2 (MERGE statement) after renaming and deactivating courses.
-- Expected changes:
-- 1. Update the title of course 207.
-- 2. Hide course 206 by setting IsVisible to 0.



-- Step 5: Run the Synchronization a Third Time
-- No rows should be changed because the website catalog is already synchronized.