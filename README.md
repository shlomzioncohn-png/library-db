# Library Management Database — SQL Server

A relational database for a small public library: book inventory, members, and loans/returns.
Built in T-SQL for Microsoft SQL Server 2019/2022 as a final project.

**Highlights:** transactional stored procedures with `TRY/CATCH` and rollback, an `INSTEAD OF`
trigger, scalar functions, views, a filtered index, `CHECK` constraints, sample data, business
queries and a test script covering 10 scenarios.

---

# מערכת ניהול ספרייה — פרויקט גמר SQL Server

## על המערכת
מערכת ניהול ספרייה עירונית (מסד הנתונים: `LibraryDB`). המערכת מנהלת את מלאי הספרים, את המנויים ואת ההשאלות וההחזרות של ספרייה ציבורית קטנה.

**מגישה:** שלומציון כהן
**גרסת SQL Server:** Microsoft SQL Server 2019/2022 Developer Edition

## מבנה המסד
5 טבלאות: `Authors`, `Categories`, `Books`, `Customers`, `Loans`.

| רכיב | מה יש |
|---|---|
| Functions | `fn_DaysLate`, `fn_CustomerHasOpenLoans` |
| Views | `vw_LoanDetails`, `vw_LowStockBooks`, `vw_OverdueLoans` |
| Stored Procedures | `sp_AddCustomer`, `sp_AddBook`, `sp_CreateLoan`, `sp_ReturnBook`, `sp_DeleteCustomer` |
| Trigger | `trg_PreventDeleteCustomerWithOpenLoans` |
| Indexes | `IX_Loans_CustomerID_Open` (Filtered), `IX_Loans_BookID` |

## סדר הרצת הקבצים
מריצים על שרת שאין בו עדיין מסד בשם `LibraryDB`, לפי סדר המספרים. אפשר להריץ ב-SSMS, או ב-`sqlcmd` עם הדגלים `-I -f 65001` (בלי `-I` האינדקס המסונן נכשל):

| # | קובץ | תוכן |
|---|------|------|
| 1 | `01_createDatabase.sql` | יצירת `LibraryDB` |
| 2 | `02_createTables.sql` | 5 הטבלאות והקשרים ביניהן |
| 3 | `03_constraints.sql` | אילוצי CHECK |
| 4 | `04_functions.sql` | 2 פונקציות. חייבות לרוץ לפני ה-Views והפרוצדורות, כי אלה משתמשים בהן |
| 5 | `05_views.sql` | 3 Views |
| 6 | `06_storedProcedures.sql` | 5 פרוצדורות |
| 7 | `07_triggers.sql` | Trigger |
| 8 | `08_indexes.sql` | 2 אינדקסים |
| 9 | `09_fillData.sql` | נתוני דוגמה (פיקטיביים) |
| 10 | `10_complexQueries.sql` | 10 שאילתות עסקיות |
| 11 | `11_tests.sql` | תסריט בדיקות: 10 תרחישים, כולל בדיקות שמצפות לשגיאה |

## הדגמה: יצירת השאלה
התהליך המרכזי הוא `sp_CreateLoan`: הוספת השאלה והפחתת המלאי מתבצעות בטרנזקציה אחת.

**הצלחה:**
```sql
EXEC dbo.sp_CreateLoan @BookID = 2, @CustomerID = 2, @LoanDays = 14;
SELECT AvailableCopies FROM dbo.Books WHERE BookID = 2; -- ירד ב-1
```

**חסימה** (ספר שאין ממנו עותקים פנויים):
```sql
EXEC dbo.sp_CreateLoan @BookID = 3, @CustomerID = 1, @LoanDays = 14;
-- צפוי: Msg 50012, "אין עותק פנוי מהספר הזה כרגע"
```

## מגבלות ידועות
אין מערכת קנסות, אין תמיכה בכמה סניפים, והמלאי נספר לפי כמות עותקים ולא לפי עותק בודד.
