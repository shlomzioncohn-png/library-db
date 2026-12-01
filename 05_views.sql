USE LibraryDB;
GO

-- ============================================================
-- View 1: ריכוז מידע – פרטי השאלה מלאים
-- ============================================================
-- מי משתמש: הספרנית, בממשק היומיומי לניהול השאלות.
-- איזה צורך פותר: מציג בכל שורה את כל הפרטים הרלוונטיים להשאלה
--   (ספר, סופר, לקוח, סטטוס) בלי לכתוב JOIN מחדש בכל פעם.
-- למה View ולא שאילתה חד-פעמית: הרכיב הזה נדרש שוב ושוב בכל מסך
--   שמציג רשימת השאלות, ולכן ריכוז הלוגיקה במקום אחד מונע כפילות
--   קוד ותקלות אם ה-JOIN ישתנה בעתיד.
-- ============================================================
CREATE VIEW dbo.vw_LoanDetails
AS
SELECT
    L.LoanID,
    B.Title            AS BookTitle,
    A.FirstName + ' ' + A.LastName   AS AuthorName,
    C.FirstName + ' ' + C.LastName   AS CustomerName,
    L.LoanDate,
    L.DueDate,
    L.ReturnDate,
    CASE
        WHEN L.ReturnDate IS NULL THEN N'פתוחה'
        ELSE N'הוחזרה'
    END AS LoanStatus
FROM dbo.Loans AS L
JOIN dbo.Books AS B      ON L.BookID = B.BookID
JOIN dbo.Authors AS A    ON B.AuthorID = A.AuthorID
JOIN dbo.Customers AS C  ON L.CustomerID = C.CustomerID;
GO


-- ============================================================
-- View 2: ניהולי – ספרים במלאי נמוך
-- מי משתמש: אחראי הרכש בספרייה.
-- איזה צורך פותר: מזהה מיידית ספרים שאין מהם אף עותק פנוי, לצורך
--   החלטה על רכישת עותקים נוספים.
-- למה View ולא שאילתה חד-פעמית: זהו דוח שנבדק באופן קבוע (למשל
--   פעם בשבוע), ולכן שווה לשמור אותו כאובייקט קבוע ומתועד.

-- ============================================================
CREATE VIEW dbo.vw_LowStockBooks
AS
SELECT
    B.BookID,
    B.Title,
    A.FirstName + ' ' + A.LastName AS AuthorName,
    B.TotalCopies,
    B.AvailableCopies
FROM dbo.Books AS B
JOIN dbo.Authors AS A ON B.AuthorID = A.AuthorID
WHERE B.AvailableCopies = 0;
GO


-- ============================================================
-- View 3: ניהולי – השאלות באיחור
-- מי משתמש: הספרנית, לצורך שליחת תזכורות/קנסות ללקוחות.
-- איזה צורך פותר: מרכז את כל ההשאלות הפתוחות שכבר עברו את תאריך
--   ההחזרה, יחד עם מספר ימי האיחור המחושב.
-- למה View ולא שאילתה חד-פעמית: משלב קריאה לפונקציה (fn_DaysLate)
--   עם סינון -- ריכוז זה במקום אחד מונע טעות אם מישהו ישכח את
--   תנאי הסינון בשאילתה עתידית.
-- ============================================================
CREATE VIEW dbo.vw_OverdueLoans
AS
SELECT
    L.LoanID,
    B.Title            AS BookTitle,
    C.FirstName + ' ' + C.LastName AS CustomerName,
    L.LoanDate,
    L.DueDate,
    dbo.fn_DaysLate(L.DueDate, L.ReturnDate) AS DaysLate
FROM dbo.Loans AS L
JOIN dbo.Books AS B     ON L.BookID = B.BookID
JOIN dbo.Customers AS C ON L.CustomerID = C.CustomerID
WHERE L.ReturnDate IS NULL
  AND dbo.fn_DaysLate(L.DueDate, L.ReturnDate) > 0;
GO


