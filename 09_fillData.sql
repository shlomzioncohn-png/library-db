USE LibraryDB;
GO

-- ==============================
-- Authors
-- ==============================
INSERT INTO dbo.Authors (FirstName, LastName) VALUES
(N'מנוחה', N'בקרמן'),
(N'מנוחה', N'פוקס'),
(N'טננולד', N'רותי'),
(N'חיים', N'אוחיון');
GO

-- ==============================
-- Categories
-- ==============================
INSERT INTO dbo.Categories (CategoryName) VALUES
(N'הלכה'),
(N'מחשבת ישראל'),
(N'סיפורי צדיקים'),
(N'ילדים ונוער'),
(N'פרשת שבוע');
GO

-- ==============================
-- Books
-- ==============================
INSERT INTO dbo.Books (Title, AuthorID, CategoryID, TotalCopies, AvailableCopies) VALUES
(N'בית מלא אושר', 1, 4, 3, 1),
(N'סיפורים לשולחן שבת', 2, 3, 2, 2),
(N'יומן של אמא', 3, 4, 2, 0),
(N'כשגדלתי הבנתי', 4, 2, 4, 4),
(N'ילדה קטנה בעולם גדול', 1, 4, 1, 0),
(N'פניני הפרשה לילדים', 2, 5, 3, 3),
(N'אור בבית', 4, 4, 2, 1);
GO

-- ==============================
-- Customers
-- ==============================
INSERT INTO dbo.Customers (FirstName, LastName, Phone, JoinDate) VALUES
(N'משה', N'פרידמן', '0501234567', '2023-01-10'),
(N'יעקב', N'רוזנברג', '0521112233', '2023-05-22'),
(N'שרה', N'גולדשטיין', NULL, '2024-02-15'),
(N'רבקה', N'וייס', '0533344556', '2024-06-01'),
(N'אברהם', N'שפירא', '0544455667', '2025-01-05');
GO

-- ==============================
-- Loans
-- ==============================

-- השאלה שהוחזרה בזמן
INSERT INTO dbo.Loans (BookID, CustomerID, LoanDate, DueDate, ReturnDate) VALUES
(1, 1, '2025-01-01', '2025-01-15', '2025-01-10');

-- השאלה שהוחזרה באיחור
INSERT INTO dbo.Loans (BookID, CustomerID, LoanDate, DueDate, ReturnDate) VALUES
(2, 2, '2025-02-01', '2025-02-10', '2025-02-20');

-- השאלה פתוחה, עדיין לא הוחזרה (תרחיש קצה: הספר "יומן של אמא" עם 0 עותקים פנויים)
INSERT INTO dbo.Loans (BookID, CustomerID, LoanDate, DueDate, ReturnDate) VALUES
(3, 3, '2025-07-01', '2025-07-20', NULL);

-- השאלה פתוחה ובאיחור נכון להיום
INSERT INTO dbo.Loans (BookID, CustomerID, LoanDate, DueDate, ReturnDate) VALUES
(5, 4, '2025-06-01', '2025-06-15', NULL);

-- השאלה נוספת פתוחה, ספר עם עותק פנוי אחד בלבד (אחרי ההשאלה הזו נשאר 0 פנויים)
INSERT INTO dbo.Loans (BookID, CustomerID, LoanDate, DueDate, ReturnDate) VALUES
(7, 5, '2025-07-15', '2025-07-29', NULL);

-- היסטוריית השאלות נוספת ללקוח ותיק, לצורך בדיקת "לקוח בעל היקף רכישות גבוה"
INSERT INTO dbo.Loans (BookID, CustomerID, LoanDate, DueDate, ReturnDate) VALUES
(4, 1, '2024-03-01', '2024-03-15', '2024-03-14'),
(6, 1, '2024-08-01', '2024-08-15', '2024-08-16'),
(1, 1, '2025-05-01', '2025-05-15', '2025-05-13');
GO