
-- Task 8: When the Estimate Is Wrong
-- 8.1 Reproduce the Sort Spill Before the Fix

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT
    InvoiceNumber,
    StudentId,
    TotalAmount - PaidAmount AS Remaining
FROM finance.Invoices
WHERE PaidAmount < TotalAmount
ORDER BY Remaining DESC;

SET STATISTICS TIME OFF;
SET STATISTICS IO OFF;


-- 8.2 Add a Persisted Computed Column
-- Run this section only once.

ALTER TABLE finance.Invoices
ADD Remaining AS (TotalAmount - PaidAmount) PERSISTED;


-- 8.3 Test the Query After the Fix

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT
    InvoiceNumber,
    StudentId,
    Remaining
FROM finance.Invoices
WHERE Remaining > 0
ORDER BY Remaining DESC;

SET STATISTICS TIME OFF;
SET STATISTICS IO OFF;
