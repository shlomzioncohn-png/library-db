USE LibraryDB;
GO

CREATE TRIGGER trg_PreventDeleteCustomerWithOpenLoans
ON dbo.Customers
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM deleted AS D
        JOIN dbo.Loans AS L ON D.CustomerID = L.CustomerID
        WHERE L.ReturnDate IS NULL
    )
    BEGIN
        THROW 50040, N'לא ניתן למחוק לקוח אחד או יותר עם השאלות פתוחות.', 1;
        RETURN;
    END

    DELETE FROM dbo.Customers
    WHERE CustomerID IN (SELECT CustomerID FROM deleted);
END;
GO
