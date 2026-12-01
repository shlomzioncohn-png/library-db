USE LibraryDB;
GO

-- כלל עסקי: כמות העותקים הכוללת של ספר חייבת להיות חיובית.
-- האכיפה נעשית ברמת בסיס הנתונים ולא רק באפליקציה, כדי למנוע
-- הזנת נתון שגוי 
-- ,ללא האילוץ: אפשר היה להזין ספר עם 0 או מספר שלילי של עותקים
-- מה שהיה שובר את כל הלוגיקה של השאלות והחזרות
ALTER TABLE dbo.Books
    ADD CONSTRAINT CK_Books_TotalCopies_Positive
    CHECK (TotalCopies > 0);
GO

-- כלל עסקי: כמות העותקים הפנויים לא יכולה להיות שלילית
-- וגם לא יכולה לעלות על סך כל העותקים שקיימים
-- ללא האילוץ: טעות בעדכון (למשל בפרוצדורת השאלה/החזרה) הייתה עלולה
-- להשאיר את הטבלה במצב לא הגיוני, כמו יותר עותקים פנויים ממה שיש בכלל
ALTER TABLE dbo.Books
    ADD CONSTRAINT CK_Books_AvailableCopies_Range
    CHECK (AvailableCopies >= 0 AND AvailableCopies <= TotalCopies);
GO

-- כלל עסקי: תאריך ההחזרה הצפוי חייב להיות אחרי תאריך תחילת ההשאלה.
-- ללא האילוץ: אפשר היה בטעות להזין תאריך יעד שקודם לתאריך ההשאלה עצמה
-- מה שלא הגיוני מבחינה עסקית ועלול לבלבל בדוחות איחורים
ALTER TABLE dbo.Loans
    ADD CONSTRAINT CK_Loans_DueDate_After_LoanDate
    CHECK (DueDate > LoanDate);
GO