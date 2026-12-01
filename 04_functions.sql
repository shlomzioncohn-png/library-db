USE LibraryDB;
GO

-- ============================================================
-- Function 1: חישוב מספר ימי איחור בהשאלה
-- איפה נעשה שימוש: ב-View‏ vw_OverdueLoans, לחישוב ימי האיחור לכל
--   שורה בתוצאה.
-- למה Function ולא שכפול חישוב: הנוסחה (הפרש בין תאריך יעד לתאריך
--   אפקטיבי) עלולה להישכר בעתיד אם תיבדק גם בדוח קנסות -- ריכוז
--   הלוגיקה במקום אחד מונע חוסר עקביות בין שני מקומות בקוד.
-- שיקול Scalar מול Inline TVF: זוהי Scalar Function שמופעלת בתוך
--   View שמריץ JOIN -- כלומר עלולה לרוץ פעם אחת לכל שורה. בפרויקט
--   הזה נפח הנתונים קטן ולכן זה מקובל, אך בטבלת Loans גדולה מאוד
--   כדאי היה לשקול המרה ל-Inline Table-Valued Function לביצועים
--   טובים יותר.
-- ============================================================
CREATE FUNCTION dbo.fn_DaysLate
(
    @DueDate     DATE,
    @ReturnDate  DATE
)
RETURNS INT
AS
BEGIN
    DECLARE @EffectiveDate DATE;
    DECLARE @DaysLate INT;

    SET @EffectiveDate = ISNULL(@ReturnDate, CAST(GETDATE() AS DATE));

    SET @DaysLate = DATEDIFF(DAY, @DueDate, @EffectiveDate);

    IF @DaysLate < 0
        SET @DaysLate = 0;

    RETURN @DaysLate;
END;
GO


-- ============================================================
-- Function 2: בדיקה האם ללקוח יש השאלות פתוחות
-- איפה נעשה שימוש: ב-Trigger‏ (בעקיפין, דרך אותה לוגיקה) וב-
--   sp_DeleteCustomer, לפני מחיקת לקוח.
-- למה Function ולא שכפול חישוב: אותה בדיקה ("האם ללקוח יש השאלה
--   פתוחה") נדרשת בשני מקומות שונים בקוד -- הפרוצדורה והטריגר --
--   ולכן מיקוד הלוגיקה בפונקציה אחת מבטיח שאם הכלל העסקי ישתנה,
--   הוא יתעדכן במקום אחד בלבד.
-- ============================================================
CREATE FUNCTION dbo.fn_CustomerHasOpenLoans
(
    @CustomerID INT
)
RETURNS BIT
AS
BEGIN
    DECLARE @HasOpenLoans BIT;

    IF EXISTS (
        SELECT 1
        FROM dbo.Loans
        WHERE CustomerID = @CustomerID
          AND ReturnDate IS NULL
    )
        SET @HasOpenLoans = 1;
    ELSE
        SET @HasOpenLoans = 0;

    RETURN @HasOpenLoans;
END;
GO