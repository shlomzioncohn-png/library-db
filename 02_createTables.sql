USE LibraryDB;
GO

CREATE TABLE dbo.Authors
(
    AuthorID    INT IDENTITY(1,1) PRIMARY KEY,
    FirstName   NVARCHAR(50) NOT NULL,
    LastName    NVARCHAR(50) NOT NULL
);
GO

CREATE TABLE dbo.Categories
(
    CategoryID    INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName  NVARCHAR(50) NOT NULL UNIQUE
);
GO

CREATE TABLE dbo.Books
(
    BookID           INT IDENTITY(1,1) PRIMARY KEY,
    Title            NVARCHAR(200) NOT NULL,
    AuthorID         INT NOT NULL,
    CategoryID       INT NULL,
    TotalCopies      INT NOT NULL,
    AvailableCopies  INT NOT NULL,
    CONSTRAINT FK_Books_Authors FOREIGN KEY (AuthorID)
        REFERENCES dbo.Authors (AuthorID),
    CONSTRAINT FK_Books_Categories FOREIGN KEY (CategoryID)
        REFERENCES dbo.Categories (CategoryID)
);
GO

CREATE TABLE dbo.Customers
(
    CustomerID   INT IDENTITY(1,1) PRIMARY KEY,
    FirstName    NVARCHAR(50) NOT NULL,
    LastName     NVARCHAR(50) NOT NULL,
    Phone        NVARCHAR(15) NULL,
    JoinDate     DATE NOT NULL DEFAULT (GETDATE())
);
GO

CREATE TABLE dbo.Loans
(
    LoanID       INT IDENTITY(1,1) PRIMARY KEY,
    BookID       INT NOT NULL,
    CustomerID   INT NOT NULL,
    LoanDate     DATE NOT NULL DEFAULT (GETDATE()),
    DueDate      DATE NOT NULL,
    ReturnDate   DATE NULL,
    CONSTRAINT FK_Loans_Books FOREIGN KEY (BookID)
        REFERENCES dbo.Books (BookID),
    CONSTRAINT FK_Loans_Customers FOREIGN KEY (CustomerID)
        REFERENCES dbo.Customers (CustomerID)
);
GO