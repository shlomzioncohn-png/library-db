USE LibraryDB;
GO

-- ============================================================
-- שאילתה 1: הספרים הכי מושאלים (JOIN + GROUP BY + ORDER BY)
-- ============================================================
-- שאלה עסקית: אילו ספרים הכי פופולריים?
-- מי ישתמש: אחראי הרכש בספרייה.
-- איך מסייע: מכוון רכישת עותקים נוספים לספרים מבוקשים.
-- למה מבנה זה: JOIN נדרש כדי להציג שם ספר וסופר קריאים, ולא רק ID.
SELECT TOP 5
    B.Title,
    A.FirstName + ' ' + A.LastName AS AuthorName,
    COUNT(L.LoanID) AS TimesLoaned
FROM dbo.Loans AS L
JOIN dbo.Books AS B   ON L.BookID = B.BookID
JOIN dbo.Authors AS A ON B.AuthorID = A.AuthorID
GROUP BY B.Title, A.FirstName, A.LastName
ORDER BY TimesLoaned DESC;
GO


-- ============================================================
-- שאילתה 2: לקוחות פעילים במיוחד (GROUP BY + HAVING)
-- ============================================================
-- שאלה עסקית: אילו לקוחות שאלו לפחות 3 ספרים בסך הכול?
-- מי ישתמש: צוות שירות לקוחות, לצורך מועדון לקוחות/הטבות.
-- איך מסייע: מזהה לקוחות נאמנים שראוי לתת להם עדיפות/הטבה.
-- למה מבנה זה: HAVING נחוץ כי הסינון הוא על תוצאה מצטברת (COUNT),
--   ולא על עמודה בודדת -- WHERE לא יכול לסנן אחרי GROUP BY.
SELECT
    C.CustomerID,
    C.FirstName + ' ' + C.LastName AS CustomerName,
    COUNT(L.LoanID) AS TotalLoans
FROM dbo.Customers AS C
JOIN dbo.Loans AS L ON C.CustomerID = L.CustomerID
GROUP BY C.CustomerID, C.FirstName, C.LastName
HAVING COUNT(L.LoanID) >= 3
ORDER BY TotalLoans DESC;
GO


-- ============================================================
-- שאילתה 3: ספרים שמעולם לא הושאלו (Subquery - NOT EXISTS)
-- ============================================================
-- שאלה עסקית: אילו ספרים יושבים במדף בלי ביקוש בכלל?
-- מי ישתמש: מנהל הספרייה, לצורך שיקול על הסרה/קידום.
-- איך מסייע: חושף "מלאי מת" שתופס מקום/תקציב בלי שימוש.
-- למה מבנה זה: NOT EXISTS מתאים כי אין צורך להחזיר שום עמודה
--   מטבלת Loans -- רק לבדוק העדר קשר, לכן עדיף על JOIN חיצוני.
SELECT B.BookID, B.Title
FROM dbo.Books AS B
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.Loans AS L WHERE L.BookID = B.BookID
);
GO


-- ============================================================
-- שאילתה 4: לקוחות שנרשמו אך מעולם לא שאלו ספר
-- ============================================================
-- שאלה עסקית: אילו מנויים לא פעילים בפועל?
-- מי ישתמש: צוות שיווק, לצורך פנייה יזומה ("תזכורת" למנוי).
-- איך מסייע: מאפשר קמפיין ממוקד ללקוחות רדומים.
-- למה מבנה זה: אותו היגיון כמו שאילתה 3 -- בדיקת קיום בלבד.
SELECT C.CustomerID, C.FirstName + ' ' + C.LastName AS CustomerName
FROM dbo.Customers AS C
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.Loans AS L WHERE L.CustomerID = C.CustomerID
);
GO


-- ============================================================
-- שאילתה 5: השאלות באיחור, ממוינות לפי חומרה (CTE)
-- ============================================================
-- שאלה עסקית: אילו השאלות פתוחות באיחור כרגע, ובכמה ימים?
-- מי ישתמש: צוות הספרייה, לצורך שליחת תזכורות/קנסות.
-- איך מסייע: מתעדף פנייה ללקוחות עם האיחור הגדול ביותר.
-- למה מבנה זה: CTE משמש לחשב DaysLate פעם אחת עבור השאלות
--   הפתוחות בלבד, ואז לסנן ולמיין על הבסיס הזה בבירור -- קריא
--   יותר מלשבץ את הפונקציה בתוך WHERE החיצוני.
WITH OpenLoans AS (
    SELECT
        L.LoanID, L.BookID, L.CustomerID, L.DueDate,
        dbo.fn_DaysLate(L.DueDate, L.ReturnDate) AS DaysLate
    FROM dbo.Loans AS L
    WHERE L.ReturnDate IS NULL
)
SELECT
    OL.LoanID, B.Title,
    C.FirstName + ' ' + C.LastName AS CustomerName,
    OL.DueDate, OL.DaysLate
FROM OpenLoans AS OL
JOIN dbo.Books AS B     ON OL.BookID = B.BookID
JOIN dbo.Customers AS C ON OL.CustomerID = C.CustomerID
WHERE OL.DaysLate > 0
ORDER BY OL.DaysLate DESC;
GO


-- ============================================================
-- שאילתה 6: דירוג הספרים המושאלים ביותר בכל קטגוריה (Window Function)
-- ============================================================
-- שאלה עסקית: מהו הספר המוביל בכל קטגוריה מבחינת ביקוש?
-- מי ישתמש: אחראי רכש, לתכנון תקציב לפי קטגוריה.
-- איך מסייע: מאפשר להשוות ביקוש *בתוך* כל קטגוריה בנפרד, ולא רק
--   דירוג גלובלי שבו קטגוריה גדולה תשתלט על התוצאה.
-- למה מבנה זה: RANK() OVER (PARTITION BY...) מדרג בתוך כל קטגוריה
--   בנפרד בלי לפצל את השאילתה לכמה שאילתות נפרדות לכל קטגוריה.
WITH BookLoanCounts AS (
    SELECT B.BookID, B.Title, B.CategoryID, COUNT(L.LoanID) AS LoanCount
    FROM dbo.Books AS B
    LEFT JOIN dbo.Loans AS L ON B.BookID = L.BookID
    GROUP BY B.BookID, B.Title, B.CategoryID
)
SELECT
    Title, CategoryID, LoanCount,
    RANK() OVER (PARTITION BY CategoryID ORDER BY LoanCount DESC) AS RankInCategory
FROM BookLoanCounts
ORDER BY CategoryID, RankInCategory;
GO


-- ============================================================
-- שאילתה 7: סיווג לקוחות לפי וותק (CASE)
-- ============================================================
-- שאלה עסקית: אילו לקוחות ותיקים, קבועים, וחדשים?
-- מי ישתמש: צוות שיווק, לפילוח לקוחות בקמפיינים.
-- איך מסייע: מייצר קטגוריה ניתנת לניתוח מיידית בלי חישוב חוזר
--   בכל דוח שמתייחס לוותק לקוח.
-- למה מבנה זה: CASE הוא הכלי הטבעי לתרגם ערך רציף (מספר שנים)
--   לקטגוריה עסקית קריאה.
SELECT
    CustomerID,
    FirstName + ' ' + LastName AS CustomerName,
    JoinDate,
    CASE
        WHEN DATEDIFF(YEAR, JoinDate, GETDATE()) >= 2 THEN N'לקוח ותיק'
        WHEN DATEDIFF(YEAR, JoinDate, GETDATE()) >= 1 THEN N'לקוח קבוע'
        ELSE N'לקוח חדש'
    END AS CustomerTier
FROM dbo.Customers;
GO


-- ============================================================
-- שאילתה 8: השאלות שנפתחו בשנה הנוכחית (פונקציות תאריך)
-- ============================================================
-- שאלה עסקית: מה נפח ההשאלות השנה עד כה?
-- מי ישתמש: הנהלת הספרייה, לדוח פעילות שנתי.
-- איך מסייע: מספק תמונת מצב עדכנית בלי לכלול היסטוריה לא רלוונטית.
-- למה מבנה זה: YEAR() על LoanDate הכרחי כדי לבודד שנה מתוך תאריך
--   מלא, במקום להשוות טווחי תאריכים ידנית.
SELECT LoanID, BookID, CustomerID, LoanDate
FROM dbo.Loans
WHERE YEAR(LoanDate) = YEAR(GETDATE());
GO


-- ============================================================
-- שאילתה 9: אחוז ההשאלות מכלל ההשאלות, לפי קטגוריה (SUM() OVER())
-- ============================================================
-- שאלה עסקית: איזה נתח מסך ההשאלות שייך לכל קטגוריה?
-- מי ישתמש: הנהלה, לתכנון תקציב רכש לפי פופולריות קטגוריה.
-- איך מסייע: מציג יחס יחסי בלי לחשב את הסכום הכולל בשאילתה נפרדת.
-- למה מבנה זה: SUM(COUNT(...)) OVER() מחשב את סך כל ההשאלות פעם
--   אחת "לצד" כל שורה מקובצת, במקום Subquery נוסף לחישוב הסכום.
SELECT
    Cat.CategoryName,
    COUNT(L.LoanID) AS LoansInCategory,
    CAST(COUNT(L.LoanID) AS DECIMAL(5,2)) * 100.0
        / SUM(COUNT(L.LoanID)) OVER () AS PctOfTotalLoans
FROM dbo.Categories AS Cat
JOIN dbo.Books AS B ON Cat.CategoryID = B.CategoryID
JOIN dbo.Loans AS L ON B.BookID = L.BookID
GROUP BY Cat.CategoryName;
GO


-- ============================================================
-- שאילתה 10: קטגוריות עם מלאי זמין נמוך בממוצע (GROUP BY + HAVING)
-- ============================================================
-- שאלה עסקית: באילו קטגוריות המלאי הפנוי הממוצע נמוך מדי?
-- מי ישתמש: אחראי רכש, לתעדוף הזמנות עותקים חדשים.
-- איך מסייע: מכוון משאבי רכש לקטגוריה שבה חוסר זמינות חוזר על עצמו,
--   ולא רק לספר בודד.
-- למה מבנה זה: HAVING על AVG מסנן ברמת הקבוצה (הקטגוריה), משהו
--   ש-WHERE לא יכול לעשות כי הוא פועל לפני החישוב המצטבר.
SELECT
    Cat.CategoryName,
    AVG(CAST(B.AvailableCopies AS DECIMAL(5,2))) AS AvgAvailable
FROM dbo.Categories AS Cat
JOIN dbo.Books AS B ON Cat.CategoryID = B.CategoryID
GROUP BY Cat.CategoryName
HAVING AVG(CAST(B.AvailableCopies AS DECIMAL(5,2))) < 1;
GO