# Library Management System — SQL Server Final Project

## About
A management system for a municipal library (database: `LibraryDB`). It manages the book inventory, the library members, and the loans and returns of a small public library.

Built in T-SQL for Microsoft SQL Server. **Highlights:** transactional stored procedures with `TRY/CATCH` and rollback, an `INSTEAD OF` trigger, scalar functions, views, a filtered index, `CHECK` constraints, sample data, business queries and a test script covering 10 scenarios.

**Author:** Shlomzion Cohn
**SQL Server version:** Microsoft SQL Server 2019/2022 Developer Edition

## Database Structure
5 tables: `Authors`, `Categories`, `Books`, `Customers`, `Loans`.

| Component | Objects |
|---|---|
| Functions | `fn_DaysLate`, `fn_CustomerHasOpenLoans` |
| Views | `vw_LoanDetails`, `vw_LowStockBooks`, `vw_OverdueLoans` |
| Stored Procedures | `sp_AddCustomer`, `sp_AddBook`, `sp_CreateLoan`, `sp_ReturnBook`, `sp_DeleteCustomer` |
| Trigger | `trg_PreventDeleteCustomerWithOpenLoans` |
| Indexes | `IX_Loans_CustomerID_Open` (filtered), `IX_Loans_BookID` |

## Execution Order
Run the scripts in numerical order on a server that does not yet contain a database named `LibraryDB`. They can be run in SSMS, or with `sqlcmd` using the `-I -f 65001` flags (without `-I`, creating the filtered index fails):

| # | File | Contents |
|---|------|------|
| 1 | `01_createDatabase.sql` | Creates `LibraryDB` |
| 2 | `02_createTables.sql` | The 5 tables and the relationships between them |
| 3 | `03_constraints.sql` | `CHECK` constraints |
| 4 | `04_functions.sql` | 2 functions. Must run before the views and stored procedures, which depend on them |
| 5 | `05_views.sql` | 3 views |
| 6 | `06_storedProcedures.sql` | 5 stored procedures |
| 7 | `07_triggers.sql` | Trigger |
| 8 | `08_indexes.sql` | 2 indexes |
| 9 | `09_fillData.sql` | Sample data (fictitious) |
| 10 | `10_complexQueries.sql` | 10 business queries |
| 11 | `11_tests.sql` | Test script: 10 scenarios, including tests that are expected to raise errors |

## Demo: Creating a Loan
The core business process is `sp_CreateLoan`: inserting the loan and decrementing the inventory are performed in a single transaction.

**Success:**
```sql
EXEC dbo.sp_CreateLoan @BookID = 2, @CustomerID = 2, @LoanDays = 14;
SELECT AvailableCopies FROM dbo.Books WHERE BookID = 2; -- decreased by 1
```

**Blocked** (a book with no available copies):
```sql
EXEC dbo.sp_CreateLoan @BookID = 3, @CustomerID = 1, @LoanDays = 14;
-- Expected: Msg 50012, "אין עותק פנוי מהספר הזה כרגע" (no copy of this book is currently available)
```

## Known Limitations
There is no fines system, no support for multiple branches, and inventory is tracked by number of copies rather than by individual copy.
