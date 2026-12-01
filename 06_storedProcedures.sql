USE LibraryDB;
GO

CREATE PROCEDURE dbo.sp_AddCustomer
    @FirstName  NVARCHAR(50),
    @LastName   NVARCHAR(50),
    @Phone      NVARCHAR(15) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @FirstName IS NULL OR LTRIM(RTRIM(@FirstName)) = ''
    BEGIN
        THROW 50001, N'שם פרטי הוא שדה חובה.', 1;
        RETURN;
    END

    IF @LastName IS NULL OR LTRIM(RTRIM(@LastName)) = ''
    BEGIN
        THROW 50002, N'שם משפחה הוא שדה חובה.', 1;
        RETURN;
    END

    INSERT INTO dbo.Customers (FirstName, LastName, Phone, JoinDate)
    VALUES (@FirstName, @LastName, @Phone, CAST(GETDATE() AS DATE));

    SELECT SCOPE_IDENTITY() AS NewCustomerID;
END;
GO

CREATE PROCEDURE dbo.sp_AddBook
    @Title            NVARCHAR(200),
    @AuthorID         INT,
    @CategoryID       INT = NULL,
    @TotalCopies      INT
AS
BEGIN
    SET NOCOUNT ON;

    IF @Title IS NULL OR LTRIM(RTRIM(@Title)) = ''
    BEGIN
        THROW 50003, N'שם הספר הוא שדה חובה.', 1;
        RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM dbo.Authors WHERE AuthorID = @AuthorID)
    BEGIN
        THROW 50004, N'הסופר שצוין אינו קיים במערכת.', 1;
        RETURN;
    END

    IF @TotalCopies IS NULL OR @TotalCopies <= 0
    BEGIN
        THROW 50005, N'כמות העותקים חייבת להיות גדולה מאפס.', 1;
        RETURN;
    END

    INSERT INTO dbo.Books (Title, AuthorID, CategoryID, TotalCopies, AvailableCopies)
    VALUES (@Title, @AuthorID, @CategoryID, @TotalCopies, @TotalCopies);

    SELECT SCOPE_IDENTITY() AS NewBookID;
END;
GO

-- ============================================================
-- הטרנזקציה המרכזית של המערכת: sp_CreateLoan
-- ============================================================
-- פעולות בתוך הטרנזקציה: (1) הוספת שורה חדשה ל-Loans,
--   (2) הפחתת AvailableCopies ב-Books ב-1.
-- מה עלול להשתבש: הפחתת המלאי עלולה להיכשל (למשל בשל בעיית
--   רשת/נעילה) אחרי שההשאלה כבר נוצרה -- מצב שהיה משאיר מלאי לא
--   מעודכן מול השאלה שכבר קיימת.
-- איך ה-Rollback שומר עקביות: אם אחת משתי הפעולות נכשלת, ה-CATCH
--   מבצע ROLLBACK לשתיהן יחד, כך שאף פעם לא נשארת השאלה בלי הפחתת
--   מלאי תואמת, או להפך. אותו עיקרון חוזר ב-sp_ReturnBook (עדכון
--   ReturnDate + הוספת עותק חזרה למלאי).
CREATE PROCEDURE dbo.sp_CreateLoan
    @BookID       INT,
    @CustomerID   INT,
    @LoanDays     INT = 14
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Customers WHERE CustomerID = @CustomerID)
    BEGIN
        THROW 50010, N'הלקוח אינו קיים במערכת.', 1;
        RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM dbo.Books WHERE BookID = @BookID)
    BEGIN
        THROW 50011, N'הספר אינו קיים במערכת.', 1;
        RETURN;
    END

    IF (SELECT AvailableCopies FROM dbo.Books WHERE BookID = @BookID) <= 0
    BEGIN
        THROW 50012, N'אין עותק פנוי מהספר הזה כרגע.', 1;
        RETURN;
    END

    BEGIN TRY
        BEGIN TRANSACTION;

        UPDATE dbo.Books
        SET AvailableCopies = AvailableCopies - 1
        WHERE BookID = @BookID
          AND AvailableCopies > 0;

        IF @@ROWCOUNT = 0
            THROW 50012, N'אין עותק פנוי מהספר הזה כרגע.', 1;

        INSERT INTO dbo.Loans (BookID, CustomerID, LoanDate, DueDate, ReturnDate)
        VALUES (@BookID, @CustomerID, CAST(GETDATE() AS DATE),
                 DATEADD(DAY, @LoanDays, CAST(GETDATE() AS DATE)), NULL);

        DECLARE @NewLoanID INT = SCOPE_IDENTITY();

        COMMIT TRANSACTION;

        SELECT @NewLoanID AS NewLoanID;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH
END;
GO

CREATE PROCEDURE dbo.sp_ReturnBook
    @LoanID   INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Loans WHERE LoanID = @LoanID)
    BEGIN
        THROW 50020, N'ההשאלה המבוקשת אינה קיימת.', 1;
        RETURN;
    END

    IF EXISTS (SELECT 1 FROM dbo.Loans WHERE LoanID = @LoanID AND ReturnDate IS NOT NULL)
    BEGIN
        THROW 50021, N'הספר כבר הוחזר בעבר.', 1;
        RETURN;
    END

    DECLARE @BookID INT;
    SELECT @BookID = BookID FROM dbo.Loans WHERE LoanID = @LoanID;

    BEGIN TRY
        BEGIN TRANSACTION;

        UPDATE dbo.Loans
        SET ReturnDate = CAST(GETDATE() AS DATE)
        WHERE LoanID = @LoanID;

        UPDATE dbo.Books
        SET AvailableCopies = AvailableCopies + 1
        WHERE BookID = @BookID;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH
END;
GO


CREATE PROCEDURE dbo.sp_DeleteCustomer
    @CustomerID   INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Customers WHERE CustomerID = @CustomerID)
    BEGIN
        THROW 50030, N'הלקוח אינו קיים במערכת.', 1;
        RETURN;
    END

    IF dbo.fn_CustomerHasOpenLoans(@CustomerID) = 1
    BEGIN
        THROW 50031, N'לא ניתן למחוק לקוח עם השאלות פתוחות.', 1;
        RETURN;
    END

    DELETE FROM dbo.Customers
    WHERE CustomerID = @CustomerID;
END;
GO