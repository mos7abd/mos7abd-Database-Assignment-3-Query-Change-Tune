-- Task 7: Make It Faster
-- 7.0 Create Production Indexes (Run Once)

CREATE INDEX IX_Users_Email
ON [identity].Users (Email)
INCLUDE (FirstName, LastName);

CREATE INDEX IX_Users_LastName
ON [identity].Users (LastName)
INCLUDE (FirstName, Email);

CREATE INDEX IX_Users_CreatedAtUtc
ON [identity].Users (CreatedAtUtc)
INCLUDE (Email);

CREATE INDEX IX_Payments_PaidAtUtc
ON finance.Payments (PaidAtUtc)
INCLUDE (InvoiceId, Amount);

CREATE INDEX IX_Invoices_Number
ON finance.Invoices (InvoiceNumber);

-- 7.1 Optimize March 2026 Users Query (Before Optimization)
SELECT Id, Email
FROM [identity].Users
WHERE YEAR(CreatedAtUtc) = 2026
AND MONTH(CreatedAtUtc) = 3;

-- 7.1 Optimize March 2026 Users Query (After Optimization)
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT Id, Email
FROM [identity].Users
WHERE CreatedAtUtc >= '20260301'
AND CreatedAtUtc < '20260401';

SET STATISTICS TIME OFF;
SET STATISTICS IO OFF;


-- 7.2 Measure Original Query (Before Optimization)

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT Id, InvoiceId, Amount
FROM finance.Payments
WHERE DATEDIFF(DAY, PaidAtUtc, SYSUTCDATETIME()) <= 30;

SET STATISTICS TIME OFF;
SET STATISTICS IO OFF;

-- 7.2 Optimize Payments Last 30 Days Query (After Optimization)

DECLARE @StartDate DATETIME2 = DATEADD(DAY, -30, SYSUTCDATETIME());

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT Id, InvoiceId, Amount
FROM finance.Payments
WHERE PaidAtUtc >= @StartDate;

SET STATISTICS TIME OFF;
SET STATISTICS IO OFF;

-- 7.3 Measure Original Query (Before Optimization)
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE LEFT(LastName, 3) = N'Abd';

SET STATISTICS TIME OFF;
SET STATISTICS IO OFF;

-- 7.3 Optimize Last Names Starting With Abd (After Optimization)
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE LastName LIKE N'Abd%';

SET STATISTICS TIME OFF;
SET STATISTICS IO OFF;

-- 7.4 Measure Original Query (Before Optimization)
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT *
FROM operations.AuditLogs
WHERE Id + 1 = 50001;

SET STATISTICS TIME OFF;
SET STATISTICS IO OFF;

-- 7.4 Measure Optimized Query (After Optimization)
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT *
FROM operations.AuditLogs
WHERE Id = 50000;

SET STATISTICS TIME OFF;
SET STATISTICS IO OFF;

-- 7.5 Measure Original Query (Before Optimization)
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT Id, TotalAmount, PaidAmount
FROM finance.Invoices
WHERE InvoiceNumber = N'LAB-INV-2026-000001';

SET STATISTICS TIME OFF;
SET STATISTICS IO OFF;

-- 7.5 Measure Optimized Query (After Optimization)
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT Id, TotalAmount, PaidAmount
FROM finance.Invoices
WHERE InvoiceNumber = 'LAB-INV-2026-000001';

SET STATISTICS TIME OFF;
SET STATISTICS IO OFF;

-- 7.6 Measure Original Query (Before Optimization)
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

DECLARE @Email NVARCHAR(320) = N'sara.wilson50512@proton.me';

SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE UPPER(Email) = UPPER(@Email);

SET STATISTICS TIME OFF;
SET STATISTICS IO OFF;

-- 7.6 Measure Optimized Query (After Optimization)
GO
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

DECLARE @Email NVARCHAR(320) = N'sara.wilson50512@proton.me';

SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE Email = @Email;

SET STATISTICS TIME OFF;
SET STATISTICS IO OFF;


-- 7.7 Measure Original Query (Before Optimization)
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

DECLARE @LastName NVARCHAR(100) = N'Hassan';

SELECT Id, FirstName, Email
FROM [identity].Users
WHERE (@LastName IS NULL OR LastName = @LastName);

SET STATISTICS TIME OFF;
SET STATISTICS IO OFF;

GO
-- 7.7 Measure Optimized Query (After Optimization)

SET STATISTICS IO ON;
SET STATISTICS TIME ON;
DECLARE @LastName NVARCHAR(100) = N'Hassan';

SELECT Id, FirstName, Email
FROM [identity].Users
WHERE (@LastName IS NULL OR LastName = @LastName)
OPTION (RECOMPILE);

SET STATISTICS TIME OFF;
SET STATISTICS IO OFF;


-- Task 7: Make It Faster
-- 7.8 Original Query (Before Optimization)

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT Id, PhoneNumber
FROM [identity].Users
WHERE LEFT(PhoneNumber, 13) = N'+201000804867';

SET STATISTICS TIME OFF;
SET STATISTICS IO OFF;

-- 7.8 Optimized Query (After Optimization)

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT Id, PhoneNumber
FROM [identity].Users
WHERE PhoneNumber LIKE N'+201000804867%';

SET STATISTICS TIME OFF;
SET STATISTICS IO OFF;