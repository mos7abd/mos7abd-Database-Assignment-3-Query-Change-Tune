
USE [LmsTrainingLab];
GO

-- Task 2

DECLARE @DepartmentId INT;
DECLARE @CreatedByUserId BIGINT;

-- 1. Add the new department.
INSERT INTO [academic].[Departments]
    (Code, Name, Description, IsActive, CreatedAtUtc, IsDeleted)
VALUES
    ('DSAI',
     N'Data Science & Artificial Intelligence',
     N'Department of Data Science and Artificial Intelligence',
     1, SYSUTCDATETIME(), 0);

SET @DepartmentId = SCOPE_IDENTITY();


-- 2. Add the new course.
INSERT INTO [academic].[Courses]
    (DepartmentId, Code, Title, Description,
     CreditHours, PassingScore, IsActive,
     CreatedAtUtc, Price)
VALUES
    (@DepartmentId,
     'DSAI-101',
     N'Introduction to Data Analysis',
     N'Introduction to the fundamentals of data analysis',
     3, 60, 1,
     SYSUTCDATETIME(), 0);


-- 3. Add Summer 2027 term.
INSERT INTO [delivery].[AcademicTerms]
    (AcademicYear, TermCode, Name,
     StartDate, EndDate,
     RegistrationStartDate, RegistrationEndDate, Status)
VALUES
    (2027, 'SUMMER', N'Summer 2027',
     '2027-06-15', '2027-08-31',
     '2027-05-01', '2027-06-10', 1);


-- 4. Add Teaching Assistant role.
INSERT INTO [identity].[Roles]
    (Code, Name, Description, IsSystem, IsDeleted)
VALUES
    ('TEACHING_ASSISTANT',
     N'Teaching Assistant',
     N'Assists instructors with teaching activities',
     0, 0);


-- 5. Get an existing active user to create the announcement.
SELECT TOP (1) @CreatedByUserId = Id
FROM [identity].[Users]
WHERE IsDeleted = 0
  AND Status = 1
ORDER BY Id;


-- 6. Add a global announcement for all students.
INSERT INTO [communication].[Announcements]
    (SectionId, Title, Body,
     PublishedAtUtc, ExpiresAtUtc,
     CreatedByUserId, CreatedAtUtc, UpdatedAtUtc, Status)
VALUES
    (NULL,
     N'Summer 2027 Registration Opens May 1',
     N'Registration for Summer 2027 opens on May 1, 2027, and closes on June 10, 2027. Classes start on June 15, 2027.',
     SYSUTCDATETIME(),
     NULL,
     @CreatedByUserId,
     SYSUTCDATETIME(),
     SYSUTCDATETIME(),
     2);


-- 7. Display the inserted records.
SELECT *
FROM [academic].[Departments]
WHERE Code = 'DSAI';

SELECT *
FROM [academic].[Courses]
WHERE Code = 'DSAI-101';

SELECT *
FROM [delivery].[AcademicTerms]
WHERE AcademicYear = 2027
  AND TermCode = 'SUMMER';

SELECT *
FROM [identity].[Roles]
WHERE Code = 'TEACHING_ASSISTANT';

SELECT *
FROM [communication].[Announcements]
WHERE Title = N'Summer 2027 Registration Opens May 1';
GO
