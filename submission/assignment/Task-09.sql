-- Task 9: One of Each
-- 9.1 Get Distinct Values from a Non-Indexed Column

SELECT DISTINCT
    CurrencyCode
FROM finance.Invoices;

-- 9.2 Get Distinct Values from a Unique Column

SELECT DISTINCT
    Id
FROM finance.Invoices;