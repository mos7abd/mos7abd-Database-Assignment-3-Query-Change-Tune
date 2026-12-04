GO

-- Task 3.1
-- Create an independent sequence for invoice numbers.

CREATE SEQUENCE [finance].[InvoiceNumberSequence]
    AS INT
    START WITH 1
    INCREMENT BY 1;
GO


-- Task 3.2
-- Create a new unpaid invoice for an existing student.

DECLARE @StudentId BIGINT;
DECLARE @TermId INT;
DECLARE @NextNumber INT;
DECLARE @InvoiceNumber VARCHAR(30);
DECLARE @IssuedAtUtc DATETIME2(0);

SELECT TOP (1) @StudentId = [Id]
FROM [identity].[StudentProfiles]
ORDER BY [Id];

SELECT TOP (1) @TermId = [Id]
FROM [delivery].[AcademicTerms]
ORDER BY [StartDate] DESC;

SET @NextNumber = NEXT VALUE FOR [finance].[InvoiceNumberSequence];

SET @InvoiceNumber =
    'LAB-INV-2026-' +
    RIGHT('000000' + CAST(@NextNumber AS VARCHAR(6)), 6);

SET @IssuedAtUtc = SYSUTCDATETIME();

INSERT INTO [finance].[Invoices]
(
    [InvoiceNumber],
    [StudentId],
    [TermId],
    [CurrencyCode],
    [IssuedAtUtc],
    [DueAtUtc],
    [TotalAmount],
    [PaidAmount],
    [CreatedAtUtc],
    [Status]
)
VALUES
(
    @InvoiceNumber,
    @StudentId,
    @TermId,
    'EGP',
    @IssuedAtUtc,
    DATEADD(DAY, 30, @IssuedAtUtc),
    4500.00,
    0.00,
    @IssuedAtUtc,
    1
);

SELECT *
FROM [finance].[Invoices]
WHERE [InvoiceNumber] = @InvoiceNumber;


-- Task 3.3
-- Show that sequence numbers are not rolled back.

BEGIN TRANSACTION;

DECLARE @CancelledNumber INT;

SET @CancelledNumber =
    NEXT VALUE FOR [finance].[InvoiceNumberSequence];

SELECT
    'LAB-INV-2026-' +
    RIGHT('000000' + CAST(@CancelledNumber AS VARCHAR(6)), 6)
    AS CancelledInvoiceNumber;

ROLLBACK TRANSACTION;

DECLARE @NextSequenceNumber INT;

SET @NextSequenceNumber =
    NEXT VALUE FOR [finance].[InvoiceNumberSequence];

SELECT
    'LAB-INV-2026-' +
    RIGHT('000000' + CAST(@NextSequenceNumber AS VARCHAR(6)), 6)
    AS NextInvoiceNumber;
