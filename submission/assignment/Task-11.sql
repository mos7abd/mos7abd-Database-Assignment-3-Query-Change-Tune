-- Task 11: End of Semester Changes
-- 11.1 Raise the Pass Mark of All DSAI Courses to 65

DECLARE @DepartmentId INT;

SELECT @DepartmentId = Id
FROM [academic].[Departments]
WHERE Code = 'DSAI';

UPDATE [academic].[Courses]
SET PassingScore = 65
WHERE DepartmentId = @DepartmentId;

-- Verify the updated courses
SELECT
    Id,
    Code,
    Title,
    PassingScore
FROM [academic].[Courses]
WHERE DepartmentId = @DepartmentId;


-- 11.2 Assign Letter Grades to Finished Enrollments
UPDATE [delivery].[Enrollments]
SET [FinalGrade] =
    CASE
        WHEN [FinalScore] >= 90 THEN 'A'
        WHEN [FinalScore] >= 80 THEN 'B'
        WHEN [FinalScore] >= 70 THEN 'C'
        WHEN [FinalScore] >= 60 THEN 'D'
        ELSE 'F'
    END
WHERE [CompletedAtUtc] IS NOT NULL
  AND [FinalScore] IS NOT NULL;


-- Verify the assigned letter grades
SELECT
    [Id],
    [CompletedAtUtc],
    [FinalScore],
    [FinalGrade]
FROM [delivery].[Enrollments]
WHERE [CompletedAtUtc] IS NOT NULL
  AND [FinalScore] IS NOT NULL
ORDER BY [FinalScore] DESC;


-- 11.3 Remove the Teaching Assistant Role
UPDATE [identity].[Roles]
SET [IsDeleted] = 1
WHERE [Code] = 'TEACHING_ASSISTANT'
  AND [Name] = N'Teaching Assistant'
  AND [IsDeleted] = 0;


-- Verify the role is marked as deleted
SELECT
    [Id],
    [Code],
    [Name],
    [IsSystem],
    [IsDeleted]
FROM [identity].[Roles]
WHERE [Code] = 'TEACHING_ASSISTANT';


-- 11.4 Create Payment Staging Table, Load 3 Payments, and Empty It
-- Create the staging table
CREATE TABLE [finance].[PaymentStaging]
(
    [StagingId] BIGINT IDENTITY(1,1) PRIMARY KEY,
    [InvoiceId] BIGINT NOT NULL,
    [PaymentMethodId] TINYINT NOT NULL,
    [Amount] DECIMAL(12,2) NOT NULL,
    [CurrencyCode] CHAR(3) NOT NULL,
    [ExternalReference] NVARCHAR(200) NULL,
    [PaidAtUtc] DATETIME2(0) NULL,
    [CreatedByUserId] BIGINT NOT NULL,
    [CreatedAtUtc] DATETIME2(0) NOT NULL,
    [Kind] TINYINT NOT NULL,
    [Status] TINYINT NOT NULL
);


-- Load 3 sample payments
INSERT INTO [finance].[PaymentStaging]
(
    [InvoiceId],
    [PaymentMethodId],
    [Amount],
    [CurrencyCode],
    [ExternalReference],
    [PaidAtUtc],
    [CreatedByUserId],
    [CreatedAtUtc],
    [Kind],
    [Status]
)
VALUES
(1, 1, 1000.00, 'EGP', N'FILE-PAY-001', '2026-12-04 10:00:00', 1, '2026-12-04 10:05:00', 1, 1),
(2, 1, 1500.00, 'EGP', N'FILE-PAY-002', '2026-12-04 10:10:00', 1, '2026-12-04 10:15:00', 1, 1),
(3, 1, 750.00,  'EGP', N'FILE-PAY-003', '2026-12-04 10:20:00', 1, '2026-12-04 10:25:00', 1, 1);


-- Display the loaded payments
SELECT *
FROM [finance].[PaymentStaging];


-- Empty the staging table using TRUNCATE
TRUNCATE TABLE [finance].[PaymentStaging];


-- Verify that the staging table is empty
SELECT COUNT(*) AS RemainingRows
FROM [finance].[PaymentStaging];


-- 11.5 Safely Remove the Payment Staging Table

    DROP TABLE [finance].[PaymentStaging];

-- Verify that the staging table no longer exists
SELECT OBJECT_ID(N'finance.PaymentStaging', N'U') AS TableObjectId;