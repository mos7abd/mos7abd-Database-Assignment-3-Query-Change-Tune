-- Task 5: Management Reports
-- 5.1 Course Catalog
SELECT
    Code AS [Course Code],
    Title AS [Course Title],
    CreditHours AS [Credit Hours]
FROM [academic].[Courses]
ORDER BY
    CreditHours DESC,
    Title ASC;


-- 5.2 Random Students
SELECT TOP (5)
    Id AS [Student ID],
    StudentNumber AS [Student Number]
FROM [identity].[StudentProfiles]
ORDER BY NEWID();


-- 5.3 Find Emails With Leading or Trailing Spaces
SELECT
    Id AS [User ID],
    Email AS [Email Address]
FROM [identity].[Users]
WHERE DATALENGTH(Email) <> DATALENGTH(LTRIM(RTRIM(Email)));


-- 5.4 Find Emails That Are Not Lowercase
SELECT
    Id AS [User ID],
    Email AS [Email Address]
FROM [identity].[Users]
WHERE Email COLLATE Latin1_General_100_BIN2
    <> LOWER(Email) COLLATE Latin1_General_100_BIN2;


    -- 5.5 Find Invalid Emails
SELECT
    Id AS [User ID],
    Email AS [Email Address]
FROM [identity].[Users]
WHERE
    CHARINDEX('@', Email) = 0
    OR CHARINDEX('@', Email) = 1
    OR CHARINDEX('.', Email, CHARINDEX('@', Email) + 1) = 0;


    -- 5.6 List Email Providers
SELECT DISTINCT
    SUBSTRING(
        Email,
        CHARINDEX('@', Email) + 1,
        LEN(Email)
    ) AS [Email Provider]
FROM [identity].[Users]
WHERE CHARINDEX('@', Email) > 0
ORDER BY [Email Provider] ASC;

-- 5.7 Users Ordered by Last Login
SELECT
    Id AS [User ID],
    FirstName AS [First Name],
    LastName AS [Last Name],
    Email AS [Email Address],
    LastLoginAtUtc AS [Last Login]
FROM [identity].[Users]
ORDER BY
    CASE WHEN LastLoginAtUtc IS NULL THEN 1 ELSE 0 END,
    LastLoginAtUtc DESC;



    -- 5.8 Payments Received During October 2026
SELECT
    Id AS [Payment ID],
    InvoiceId AS [Invoice ID],
    Amount AS [Payment Amount],
    PaidAtUtc AS [Payment Date]
FROM [finance].[Payments]
WHERE
    PaidAtUtc >= '2026-10-01'
    AND PaidAtUtc < '2026-11-01'
ORDER BY PaidAtUtc ASC;


-- 5.9 Payments Between Midnight and 5 AM Cairo Time
SELECT
    Id AS [Payment ID],
    InvoiceId AS [Invoice ID],
    Amount AS [Payment Amount],
    PaidAtUtc AT TIME ZONE 'UTC'
        AT TIME ZONE 'Egypt Standard Time' AS [Payment Time Cairo]
FROM [finance].[Payments]
WHERE
    PaidAtUtc IS NOT NULL
    AND CAST(
        PaidAtUtc AT TIME ZONE 'UTC'
            AT TIME ZONE 'Egypt Standard Time'
        AS time
    ) >= '00:00:00'
    AND CAST(
        PaidAtUtc AT TIME ZONE 'UTC'
            AT TIME ZONE 'Egypt Standard Time'
        AS time
    ) < '05:00:00'
ORDER BY PaidAtUtc ASC;


-- 5.10 Attendance Sessions Held on Friday
SET DATEFIRST 7;

SELECT
    Id AS [Session ID],
    SectionId AS [Section ID],
    SessionDate AS [Session Date],
    StartsAtUtc AS [Start Time],
    EndsAtUtc AS [End Time]
FROM [attendance].[AttendanceSessions]
WHERE DATEPART(WEEKDAY, SessionDate) = 6
ORDER BY SessionDate ASC;



-- 5.11 Egyptian Mobile Numbers Only
SELECT
    Id AS [User ID],
    FirstName AS [First Name],
    LastName AS [Last Name],
    PhoneNumber AS [Phone Number]
FROM [identity].[Users]
WHERE
    REPLACE(REPLACE(REPLACE(REPLACE(PhoneNumber, ' ', ''), '-', ''), '(', ''), ')', '')
    LIKE '010%'
    OR REPLACE(REPLACE(REPLACE(REPLACE(PhoneNumber, ' ', ''), '-', ''), '(', ''), ')', '')
    LIKE '011%'
    OR REPLACE(REPLACE(REPLACE(REPLACE(PhoneNumber, ' ', ''), '-', ''), '(', ''), ')', '')
    LIKE '012%'
    OR REPLACE(REPLACE(REPLACE(REPLACE(PhoneNumber, ' ', ''), '-', ''), '(', ''), ')', '')
    LIKE '015%'
    OR REPLACE(REPLACE(REPLACE(REPLACE(PhoneNumber, ' ', ''), '-', ''), '(', ''), ')', '')
    LIKE '+2010%'
    OR REPLACE(REPLACE(REPLACE(REPLACE(PhoneNumber, ' ', ''), '-', ''), '(', ''), ')', '')
    LIKE '+2011%'
    OR REPLACE(REPLACE(REPLACE(REPLACE(PhoneNumber, ' ', ''), '-', ''), '(', ''), ')', '')
    LIKE '+2012%'
    OR REPLACE(REPLACE(REPLACE(REPLACE(PhoneNumber, ' ', ''), '-', ''), '(', ''), ')', '')
    LIKE '+2015%';


    -- 5.12 Mask Phone Numbers
SELECT
    Id AS [User ID],
    PhoneNumber AS [Original Phone Number],
    CASE
        WHEN PhoneNumber IS NULL THEN NULL
        WHEN LEN(PhoneNumber) <= 5 THEN PhoneNumber
        ELSE
            LEFT(PhoneNumber, 3)
            + REPLICATE('*', LEN(PhoneNumber) - 5)
            + RIGHT(PhoneNumber, 2)
    END AS [Masked Phone Number]
FROM [identity].[Users];


-- 5.13 Extract Invoice Running Number
SELECT
    Id AS [Invoice ID],
    InvoiceNumber AS [Invoice Number],
    TRY_CONVERT(
        BIGINT,
        RIGHT(
            InvoiceNumber,
            CHARINDEX('-', REVERSE(InvoiceNumber)) - 1
        )
    ) AS [Running Number]
FROM [finance].[Invoices]
ORDER BY [Running Number] ASC;


-- 5.14 Format Lesson Length
SELECT
    Id AS [Lesson ID],
    Title AS [Lesson Title],
    CASE
        WHEN EstimatedMinutes IS NULL THEN 'Not set'
        ELSE CONCAT(
            EstimatedMinutes / 60,
            ' h ',
            EstimatedMinutes % 60,
            ' min'
        )
    END AS [Lesson Length]
FROM [content].[Lessons];


-- 5.15 Find Announcements Mentioning Percentages
SELECT
    Id AS [Announcement ID],
    Title AS [Announcement Title],
    Body AS [Announcement Content]
FROM [communication].[Announcements]
WHERE
    CHARINDEX('%', Title) > 0
    OR CHARINDEX('%', Body) > 0;


    -- 5.16 Top 5 Largest Invoices
SELECT TOP (5) WITH TIES
    Id AS [Invoice ID],
    InvoiceNumber AS [Invoice Number],
    TotalAmount AS [Total Amount]
FROM [finance].[Invoices]
ORDER BY TotalAmount DESC;


-- 5.17 Top 10% of Payments
SELECT TOP (10) PERCENT
    Id AS [Payment ID],
    InvoiceId AS [Invoice ID],
    Amount AS [Payment Amount],
    PaidAtUtc AS [Payment Date]
FROM [finance].[Payments]
ORDER BY Amount DESC;


-- 5.18 Sections Outside Hall A
SELECT
    Id AS [Section ID],
    CourseId AS [Course ID],
    TermId AS [Term ID],
    SectionCode AS [Section Code],
    Capacity AS [Capacity],
    Location AS [Location],
    DeliveryMode AS [Delivery Mode],
    Status AS [Status]
FROM [delivery].[Sections]
WHERE
    Location <> 'Hall A'
    OR Location IS NULL
ORDER BY Id ASC;


-- 5.19 Outstanding Invoices Report
SELECT
    Id AS [Invoice ID],
    InvoiceNumber AS [Invoice Number],
    TotalAmount AS [Total Amount],
    ISNULL(PaidAmount, 0) AS [Paid Amount],
    TotalAmount - ISNULL(PaidAmount, 0) AS [Amount Owed],

    CASE
        WHEN ISNULL(PaidAmount, 0) > 0 THEN 'Partially Paid'
        ELSE 'Not Paid'
    END AS [Payment Status],

    CASE
        WHEN DueAtUtc < SYSUTCDATETIME() THEN 'Overdue'
        ELSE 'Not Overdue'
    END AS [Overdue Status],

    CAST(
        ISNULL(PaidAmount, 0) * 100.0
        / NULLIF(TotalAmount, 0)
        AS DECIMAL(5, 1)
    ) AS [Percentage Paid]

FROM [finance].[Invoices]
WHERE
    TotalAmount > ISNULL(PaidAmount, 0)
ORDER BY [Amount Owed] DESC;


-- 5.20 Users Pagination - Page 3
SELECT
    Id AS [User ID],
    FirstName AS [First Name],
    LastName AS [Last Name],
    Email AS [Email Address],
    CreatedAtUtc AS [Created Date]
FROM [identity].[Users]
ORDER BY
    CreatedAtUtc DESC,
    Id DESC
OFFSET 40 ROWS
FETCH NEXT 20 ROWS ONLY;


-- 5.21 Keyset Pagination for Audit Logs
DECLARE @LastSeenId BIGINT = 1000;

SELECT TOP (50)
    Id AS [Audit Log ID],
    OccurredAtUtc AS [Occurred At],
    ActorUserId AS [Actor User ID],
    ActionCode AS [Action Code],
    EntitySchema AS [Entity Schema],
    EntityName AS [Entity Name],
    EntityKey AS [Entity Key],
    CorrelationId AS [Correlation ID]
FROM [operations].[AuditLogs]
WHERE Id > @LastSeenId
ORDER BY Id ASC;


-- 5.22 Correct the Latest 10 Payments Query
SELECT TOP (10)
    Id AS [Payment ID],
    InvoiceId AS [Invoice ID],
    Amount AS [Payment Amount],
    PaidAtUtc AS [Payment Date]
FROM [finance].[Payments]
WHERE PaidAtUtc IS NOT NULL
ORDER BY
    PaidAtUtc DESC,
    Id DESC;


-- 5.23 Longest Published Lesson Titles
SELECT TOP (10)
    UPPER(LTRIM(RTRIM(Title))) AS [Lesson Title],
    LEN(UPPER(LTRIM(RTRIM(Title)))) AS [Title Length],

    CASE
        WHEN MAX(EstimatedMinutes) IS NULL THEN 'Not set'
        WHEN MAX(EstimatedMinutes) <= 15 THEN 'Quick'
        WHEN MAX(EstimatedMinutes) <= 45 THEN 'Standard'
        ELSE 'Long'
    END AS [Lesson Duration]

FROM [content].[Lessons]
WHERE
    IsPublished = 1
    AND LEN(LTRIM(RTRIM(Title))) > 40
GROUP BY
    UPPER(LTRIM(RTRIM(Title)))
ORDER BY
    LEN(UPPER(LTRIM(RTRIM(Title)))) DESC;


-- 5.24 Overdue Invoices Summary
SELECT TOP (12)
    CONVERT(CHAR(7), DueAtUtc, 120) AS [Due Month],
    CurrencyCode AS [Currency],

    CASE
        WHEN ISNULL(PaidAmount, 0) > 0 THEN 'Partially Paid'
        ELSE 'Not Paid'
    END AS [Payment State],

    COUNT(*) AS [Number of Invoices],

    SUM(TotalAmount - ISNULL(PaidAmount, 0)) AS [Total Amount Owed]

FROM [finance].[Invoices]

WHERE
    DueAtUtc < SYSUTCDATETIME()
    AND TotalAmount > ISNULL(PaidAmount, 0)

GROUP BY
    CONVERT(CHAR(7), DueAtUtc, 120),
    CurrencyCode,
    CASE
        WHEN ISNULL(PaidAmount, 0) > 0 THEN 'Partially Paid'
        ELSE 'Not Paid'
    END

ORDER BY
    [Due Month] DESC,
    [Currency] ASC,
    [Payment State] ASC;