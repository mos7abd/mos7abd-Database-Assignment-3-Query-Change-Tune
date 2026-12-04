
-- Task 1.1
-- Create a temporary working list for overdue invoices.

DECLARE @AsOfUtc DATETIME2(0) = SYSUTCDATETIME();

-- Drop the previous temporary table if the script is executed again.
DROP TABLE IF EXISTS #FinanceMeetingList;

SELECT
    i.Id AS InvoiceId,
    i.InvoiceNumber,

    (
        SELECT CONCAT(u.FirstName, N' ', u.LastName)
        FROM [identity].[Users] AS u
        WHERE u.Id = (
            SELECT sp.UserId
            FROM [identity].[StudentProfiles] AS sp
            WHERE sp.Id = i.StudentId
        )
    ) AS StudentName,

    i.TotalAmount,
    i.PaidAmount,

    i.TotalAmount - i.PaidAmount AS RemainingAmount,

    DATEDIFF(DAY, i.DueAtUtc, @AsOfUtc) AS DaysLate,

    -- Task 1.2
    CASE
        WHEN i.DueAtUtc < DATEADD(MONTH, -2, @AsOfUtc)
             OR i.TotalAmount - i.PaidAmount > 10000
            THEN N'Urgent'

        WHEN i.DueAtUtc < DATEADD(MONTH, -1, @AsOfUtc)
            THEN N'Medium'

        ELSE N'Low'
    END AS Priority

INTO #FinanceMeetingList

FROM finance.Invoices AS i

WHERE
    i.DueAtUtc < @AsOfUtc
    AND i.PaidAmount < i.TotalAmount;


-- Task 1.3
-- Display urgent invoices first, then the largest remaining amounts.

SELECT
    InvoiceId,
    InvoiceNumber,
    StudentName,
    TotalAmount,
    PaidAmount,
    RemainingAmount,
    DaysLate,
    Priority
FROM #FinanceMeetingList
ORDER BY
    CASE Priority
        WHEN N'Urgent' THEN 1
        WHEN N'Medium' THEN 2
        WHEN N'Low' THEN 3
    END,
    RemainingAmount DESC,
    InvoiceId;
