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