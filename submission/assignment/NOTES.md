## Task 6 – Reading the Plan

### Expected Execution Plan

Before running the query, I expect SQL Server to use the following operators:

1. **Scan or Seek:** To read the required invoice records.
2. **Filter:** To apply the conditions for unpaid and overdue invoices.
3. **Join:** To match invoices with their student profiles using StudentId.
4. **Sort:** To sort the remaining amounts in descending order.
5. **Top:** To return only the first 15 rows.

I expect the execution plan to include these operations, although SQL Server may choose different operators depending on the available indexes, statistics, and estimated costs.

### Actual Execution Plan

To be completed after running the query and inspecting the actual execution plan.


## Task 6 – Reading the Plan

### 1. Expected Execution Plan

Before running the query, I expected SQL Server to use:

1. **Clustered Index Scan or Index Seek:** To read the required invoice records.
2. **Filter:** To apply the unpaid and overdue conditions.
3. **Nested Loops or another Join operator:** To match invoices with student profiles.
4. **Compute Scalar:** To calculate the remaining amount.
5. **Sort:** To order invoices by remaining amount in descending order.
6. **Top:** To return only the first 15 rows.

I expected these operations, but the actual plan could differ depending on indexes, statistics, estimated costs, and the TOP row goal.

### 2. Actual Execution Plan

The actual plan used the following operators:

| Node | Operator | Purpose |
|---|---|---|
| 7 | Clustered Index Scan | Reads and filters invoice records using PK_Invoices |
| 6 | Compute Scalar | Calculates TotalAmount - PaidAmount as Remaining |
| 5 | Sort | Sorts Remaining in descending order |
| 8 | Clustered Index Seek | Finds the matching student using PK_StudentProfiles |
| 3 | Nested Loops (Inner Join) | Joins invoice records with student profiles |
| 2 | Gather Streams | Collects results from parallel workers |
| 1 | Top | Returns the first 15 rows |
| 0 | Compute Scalar | Calculates the Urgency value |

The actual execution tree sorts the invoice rows before the Nested Loops join. The student lookup is performed through the inner side of Nested Loops.

### 3. Estimated Rows vs. Actual Rows

For the Invoices Clustered Index Scan:

| Property | Value |
|---|---:|
| Table Cardinality | 700,001 |
| Estimated Rows to be Read | 700,001 |
| Actual Rows Read | 700,001 |
| Estimated Rows after filtering | 205,416 |
| Actual Rows after filtering | 401,643 |

The actual number of rows was approximately 1.96 times the estimated number. SQL Server underestimated the rows passing the predicates.

The query uses a comparison between two columns (`PaidAmount < TotalAmount`), as well as a date condition. The available statistics did not produce an accurate estimate for the combined predicates.

The TOP row goal also affected the estimates shown in the upper operators. For example, the Gather Streams operator estimated 15 rows, while its `EstimateRowsWithoutRowGoal` was 205,416.

### 4. STATISTICS IO

| Table | Scan Count | Logical Reads | Physical Reads | Read-Ahead Reads |
|---|---:|---:|---:|---:|
| StudentProfiles | 0 | 405 | 52 | 0 |
| Worktable | 0 | 0 | 0 | 783 |
| Invoices | 11 | 11,007 | 3 | 10,462 |

Invoices required 11,007 logical reads. The high read-ahead value is consistent with scanning a large table.

StudentProfiles required 405 logical reads. The plan used Clustered Index Seek to find matching student records.

The Worktable read-ahead value is an internal worktable activity and should not be treated as a direct measurement of the Sort spill.

### 5. STATISTICS TIME

The execution messages reported:

- CPU Time: 1,544 ms
- Elapsed Time: 788 ms

The actual execution plan reported:

- CPU Time: 2,090 ms
- Elapsed Time: 627 ms

These values are reported separately because they may represent different measurement scopes or executions. They should not be combined into one measurement.

CPU time can exceed elapsed time when multiple workers execute in parallel.

### 6. Sort Spill to TempDB

The Sort operator reported a spill to TempDB:

| Property | Value |
|---|---:|
| Spill Level | 1 |
| Spilled Thread Count | 9 |
| Granted Memory | 32,760 KB |
| Used Memory | 32,760 KB |
| Writes to TempDB | 2,415 |
| Reads from TempDB | 2,415 |

The Sort used all its granted memory and spilled data to TempDB. This added extra read and write work during sorting.

### 7. Parallelism

The query used a Degree of Parallelism of 10.

Gather Streams collected the results from the parallel workers. The plan also reported parallelism-related waits, including CXSYNC_PORT and CXPACKET.

Parallel execution helped distribute the work, but it also introduced coordination overhead.

### 8. Wait Statistics

The main waits reported by the plan were:

| Wait Type | Wait Time (ms) | Count |
|---|---:|---:|
| LATCH_EX | 3,399 | 172 |
| CXSYNC_PORT | 820 | 11 |
| CXPACKET | 123 | 11 |
| LATCH_SH | 104 | 8 |
| PAGEIOLATCH_SH | 75 | 87 |
| MEMORY_ALLOCATION_EXT | 37 | 10,490 |
| EXECSYNC | 29 | 10 |
| SOS_SCHEDULER_YIELD | 25 | 344 |
| RESERVED_MEMORY_ALLOCATION_EXT | 20 | 4,605 |
| IO_COMPLETION | 15 | 21 |

LATCH_EX was the largest reported wait. These waits provide clues about resource and parallelism coordination, but they do not prove a single root cause by themselves.

### 9. Missing Index Suggestion

The execution plan suggested a possible index on `finance.Invoices`:

- Inequality key: `DueAtUtc`
- Included columns: `InvoiceNumber`, `StudentId`, `TotalAmount`, `PaidAmount`
- Missing Index Impact: 65.455

This is an optimizer recommendation, not a guaranteed performance improvement. I did not create this index during Task 6 because index testing and tuning are covered in Task 7.

### 10. Where My Expectations Were Wrong

- I expected a separate Filter operator, but the predicates were applied inside the Clustered Index Scan.
- I expected SQL Server might use an Index Seek for invoices, but it scanned the clustered index.
- I expected the join and sort order could be different; the actual plan sorted invoice rows before performing the Nested Loops join.
- I expected the estimate to be closer to the actual number of qualifying invoices, but the actual rows were approximately 1.96 times higher.
- I did not expect the Sort to spill to TempDB.

### 11. Conclusion

The query returned 15 rows, but SQL Server read all 700,001 invoice rows to evaluate the filtering conditions. The actual number of qualifying invoice rows was 401,643.

The main observations were the large Clustered Index Scan, the estimation difference, the Sort spill to TempDB, and the use of parallel execution with a Degree of Parallelism of 10.

The missing index suggestion will be considered during Task 7 rather than being created during this analysis.


## Task 7 – Make It Faster

### 7.1 – Filter by Date Range

**Problem:** Using `YEAR()` and `MONTH()` on `CreatedAtUtc` prevents an efficient index range search.

**Optimization:** Replace the functions with a date range.

- Original: 6,928 rows, Index Scan, 4,623 logical reads, CPU 172 ms, elapsed 294 ms.
- Optimized: 6,928 rows, Index Seek, 77 logical reads, CPU 0 ms, elapsed 58 ms.
- Logical reads decreased by approximately **98.33%**.
- Both queries returned the same rows.

### 7.2 – Filter Recent Payments

**Problem:** `DATEDIFF()` is applied to `PaidAtUtc`.

**Optimization:** Calculate the start date once and compare the column directly against it.

- Original: 13,916 rows, Index Scan, 1,871 logical reads.
- Optimized: 13,916 rows, Index Seek, 68 logical reads, CPU 31 ms, elapsed 77 ms.
- Logical reads decreased by approximately **96.36%**.
- Both queries returned the same rows.

### 7.3 – Search by Last Name Prefix

**Problem:** `LEFT(LastName, 3)` applies a function to the indexed column.

**Optimization:** Use `LIKE N'Abd%'`.

- Original: 14,780 rows, Index Scan, 5,684 logical reads, CPU 62 ms, elapsed 157 ms.
- Optimized: 14,780 rows, Index Seek, 204 logical reads, CPU 0 ms, elapsed 168 ms.
- Logical reads decreased by approximately **96.41%**.
- Both queries returned the same rows. Elapsed time did not improve in this measurement, despite the substantial reduction in logical reads.

### 7.4 – Remove Arithmetic from the Column

**Problem:** `Id + 1 = 50001` performs arithmetic on the column.

**Optimization:** Move the calculation to the constant side: `Id = 50000`.

- Original: 1 row, Index Scan, 128,554 logical reads, 7 physical reads, CPU 5,141 ms, elapsed 2,887 ms.
- Optimized: 1 row, Clustered Index Seek, 4 logical reads, 0 physical reads, CPU 0 ms, elapsed 1 ms.
- Logical reads decreased by approximately **99.997%**.
- Both queries returned the same row.

### 7.5 – Avoid Implicit Conversion

**Problem:** The `InvoiceNumber` column is `varchar(30)`, but the original Unicode string literal caused an implicit conversion on the column.

**Optimization:** Use a non-Unicode string literal.

- Original: 1 row, Index Scan, 3,428 logical reads, 1 physical read, CPU 311 ms, elapsed 142 ms.
- Optimized: 1 row, Index Seek, 6 logical reads, 0 physical reads, CPU 0 ms, elapsed 16 ms.
- Logical reads decreased by approximately **99.82%**.
- Both queries returned the same row.

### 7.6 – Login Screen Email Search

**Problem:** The original query used `UPPER()` on both the email column and parameter.

**Optimization:** Remove `UPPER()` because the database collation is `SQL_Latin1_General_CP1_CI_AS`, which is case-insensitive.

- With the actual email value, both versions returned 1 row.
- Both execution plans used Index Seek.
- Both versions used 3 logical reads.
- No measurable logical-read improvement was demonstrated.

**Conclusion:** Removing `UPPER()` is appropriate because the collation already performs case-insensitive comparisons. However, the measured execution plan and logical reads did not show a performance improvement for this test.

### 7.7 – Optional Last Name Search

**Problem:** The optional condition `(@LastName IS NULL OR LastName = @LastName)` can lead to a plan that is not optimal for the supplied parameter value.

**Optimization:** Add `OPTION (RECOMPILE)` so SQL Server can compile the query using the current parameter value.

- Original: 14,782 rows, Index Scan, 5,684 logical reads, CPU 93 ms, elapsed 237 ms.
- Optimized: 14,782 rows, Index Seek, 189 logical reads, CPU 16 ms, elapsed 71 ms.
- Logical reads decreased by approximately **96.67%**.
- Both queries returned the same rows.

### 7.8 – Function on Phone Number

**Problem:** `LEFT(PhoneNumber, 13)` applies a function to the column and prevents an efficient index search.

**Optimization:** Use a prefix search with `LIKE`.

- Original: 1 row, Clustered Index Scan, 15,400 logical reads, 1 physical read, CPU 250 ms, elapsed 209 ms.
- Optimized: 1 row, Index Seek, 3 logical reads, 1 physical read, CPU 0 ms, elapsed 1 ms.
- Logical reads decreased by approximately **99.98%**.
- Both queries returned the same row.

### Task 7 Conclusion

The tests demonstrated that applying functions or arithmetic to indexed columns, and using mismatched data types, can prevent efficient index access. Rewriting predicates as searchable conditions can allow SQL Server to use Index Seek operations and significantly reduce logical reads.

The results also show that execution time can vary between runs due to caching and other runtime conditions. Therefore, logical reads and execution plans were considered alongside CPU and elapsed time when evaluating the changes.


## Task 8 — When the Estimate Is Wrong

### Problem

The original query sorted invoices using the calculated expression:

`TotalAmount - PaidAmount`

SQL Server underestimated the number of rows returned by the filter.

- Estimated Rows: 210,000
- Actual Rows: 419,153
- Sort Spill Level: 1
- Spilled Threads: 10
- Pages Written to TempDB: 2,442
- Pages Read from TempDB: 2,442
- Granted Memory: 34,240 KB
- Used Memory: 34,240 KB

### Why It Happened

The filter compared two columns: `PaidAmount < TotalAmount`.

Statistics on the individual columns did not provide an accurate estimate of the relationship between these values. SQL Server therefore estimated far fewer qualifying rows than the query actually returned.

The Sort operator needed more memory than was available in the memory grant, so it spilled data to TempDB.

A TempDB spill adds extra disk I/O because SQL Server has to write and read intermediate sort data. This makes the query slower.

### Fix

Added a persisted computed column:

`Remaining AS (TotalAmount - PaidAmount) PERSISTED`

Then rewrote the filter to use:

`WHERE Remaining > 0`

This allowed SQL Server to use statistics on the computed column to produce a much more accurate cardinality estimate.

### Results After the Fix

- Estimated Rows: 417,826
- Actual Rows: 419,153
- Estimation difference: 1,327 rows (approximately 0.32%)
- Sort Spill Warning: Gone

The execution plan after the change no longer showed a Sort Spill warning.

### Conclusion

The original problem was a significant cardinality estimation error. Using a persisted computed column gave SQL Server a much more accurate estimate and eliminated the observed Sort Spill.



## Task 9 — One of Each

### 9.1 DISTINCT on a Non-Indexed Column

Used `CurrencyCode` from `finance.Invoices`, which has no index.

Query:

```sql
SELECT DISTINCT CurrencyCode
FROM finance.Invoices;
```

The table contains 700,001 rows. The query returned one distinct value:

- EGP

### Actual Execution Plan

The execution plan used:

1. Clustered Index Scan:
   Read the rows from the Invoices clustered index.

2. Hash Match (Partial Aggregate):
   Used hash-based aggregation to eliminate duplicates partially across parallel workers.

3. Gather Streams:
   Collected the results from the parallel workers.

4. Sort (Distinct Sort):
   Performed the final distinct operation using sorting.

### Alternative: Stream Aggregate

Stream Aggregate is another operator SQL Server can use to remove duplicates.

It processes ordered input and compares each value with the previous value. When the value changes, it outputs the new value and skips repeated values.

For this operator to work efficiently, the input must already be ordered by the distinct column. An index ordered by CurrencyCode could provide that ordering.

The current clustered index is on Id, so it does not provide the required ordering for CurrencyCode.

### 9.2 DISTINCT on a Unique Column

Used `Id`, which is the clustered primary key and is already unique.

Query:

```sql
SELECT DISTINCT Id
FROM finance.Invoices;
```

### Actual Execution Plan

The execution plan showed an Index Scan on the clustered primary key.

SQL Server did not need a separate operator to remove duplicates because the primary key guarantees that every Id value is unique.

### Conclusion

DISTINCT on a non-indexed column required duplicate elimination using Hash Match and Distinct Sort.

DISTINCT on the unique primary key required only an Index Scan because duplicate values cannot exist in that column.

## Task 10 — The CTO's Question

### Numeric IDs vs GUIDs

**Numeric IDs** are usually the better choice when an application uses a central database to generate IDs. They are smaller, easier to read, require less storage, and generally make indexes more efficient.

However, generating numeric IDs across multiple independent systems requires coordination to avoid conflicts.

**GUIDs** are useful when multiple applications or services need to generate IDs independently, even without connecting to the same database. They make it easier to merge data from different systems because the chance of generating the same ID is extremely low.

The trade-off is that GUIDs are larger, harder to read, and can make indexes less efficient, especially when random GUIDs are used as clustered keys.

### Conclusion

Use numeric IDs for most applications with a central database because they are compact and efficient.

Use GUIDs when independent ID generation, distributed systems, or combining data from multiple sources is important.

The choice depends on the application's architecture and performance requirements.