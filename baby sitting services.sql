/* =========================================================
   BABY_SITTING_SERVICES DATABASE
   Platform: SQL Server (SSMS)
   Purpose : Connects young working / traveling mothers who
             have little or no family support with vetted
             babysitters, and tracks bookings, payments,
             and reviews.
   ========================================================= */

-- 1. CREATE THE DATABASE
IF DB_ID('baby_sitting_services') IS NULL
BEGIN
    CREATE DATABASE baby_sitting_services;
END
GO

USE baby_sitting_services;
GO

/* =========================================================
   2. CLIENTS  (the mothers using the service)
   ========================================================= */
CREATE TABLE Clients (
    ClientID            INT IDENTITY(1,1) PRIMARY KEY,
    FirstName           NVARCHAR(50)  NOT NULL,
    LastName            NVARCHAR(50)  NOT NULL,
    Email               NVARCHAR(100) NOT NULL UNIQUE,
    Phone               NVARCHAR(20)  NOT NULL,
    City                NVARCHAR(50),
    IsTravelingFrequently BIT NOT NULL DEFAULT 0,   -- flags mothers who travel often for work
    HasLocalSupport     BIT NOT NULL DEFAULT 0,      -- flags whether they have family/friend support nearby
    EmergencyContactName  NVARCHAR(100),
    EmergencyContactPhone NVARCHAR(20),
    RegistrationDate    DATETIME NOT NULL DEFAULT GETDATE()
);
GO

/* =========================================================
   3. CHILDREN  (linked to a client/mother)
   ========================================================= */
CREATE TABLE Children (
    ChildID         INT IDENTITY(1,1) PRIMARY KEY,
    ClientID        INT NOT NULL,
    FirstName       NVARCHAR(50) NOT NULL,
    DateOfBirth     DATE NOT NULL,
    SpecialNeedsNotes NVARCHAR(500),   -- allergies, medical needs, routines, etc.
    CONSTRAINT FK_Children_Clients FOREIGN KEY (ClientID)
        REFERENCES Clients(ClientID) ON DELETE CASCADE
);
GO

/* =========================================================
   4. SITTERS  (babysitters offering the service)
   ========================================================= */
CREATE TABLE Sitters (
    SitterID            INT IDENTITY(1,1) PRIMARY KEY,
    FirstName           NVARCHAR(50)  NOT NULL,
    LastName            NVARCHAR(50)  NOT NULL,
    Email               NVARCHAR(100) NOT NULL UNIQUE,
    Phone               NVARCHAR(20)  NOT NULL,
    HourlyRate          DECIMAL(6,2)  NOT NULL,
    YearsExperience     INT NOT NULL DEFAULT 0,
    BackgroundCheckStatus NVARCHAR(20) NOT NULL DEFAULT 'Pending'
        CHECK (BackgroundCheckStatus IN ('Pending','Cleared','Failed')),
    OffersOvernightCare BIT NOT NULL DEFAULT 0,     -- important for traveling mothers
    OffersEmergencyCare BIT NOT NULL DEFAULT 0,     -- short-notice bookings
    DateJoined          DATETIME NOT NULL DEFAULT GETDATE()
);
GO

/* =========================================================
   5. SITTER AVAILABILITY
   ========================================================= */
CREATE TABLE SitterAvailability (
    AvailabilityID  INT IDENTITY(1,1) PRIMARY KEY,
    SitterID        INT NOT NULL,
    DayOfWeek       NVARCHAR(10) NOT NULL
        CHECK (DayOfWeek IN ('Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday')),
    StartTime       TIME NOT NULL,
    EndTime         TIME NOT NULL,
    CONSTRAINT FK_Availability_Sitters FOREIGN KEY (SitterID)
        REFERENCES Sitters(SitterID) ON DELETE CASCADE
);
GO

/* =========================================================
   6. BOOKINGS
   ========================================================= */
CREATE TABLE Bookings (
    BookingID       INT IDENTITY(1,1) PRIMARY KEY,
    ClientID        INT NOT NULL,
    SitterID        INT NOT NULL,
    ChildID         INT NOT NULL,
    BookingDate     DATE NOT NULL,
    StartTime       TIME NOT NULL,
    EndTime         TIME NOT NULL,
    IsOvernight     BIT NOT NULL DEFAULT 0,
    Status          NVARCHAR(20) NOT NULL DEFAULT 'Requested'
        CHECK (Status IN ('Requested','Confirmed','Completed','Cancelled')),
    TotalCost       DECIMAL(8,2),
    CreatedAt       DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_Bookings_Clients  FOREIGN KEY (ClientID)  REFERENCES Clients(ClientID),
    CONSTRAINT FK_Bookings_Sitters  FOREIGN KEY (SitterID)  REFERENCES Sitters(SitterID),
    CONSTRAINT FK_Bookings_Children FOREIGN KEY (ChildID)   REFERENCES Children(ChildID)
);
GO

/* =========================================================
   7. PAYMENTS
   ========================================================= */
CREATE TABLE Payments (
    PaymentID       INT IDENTITY(1,1) PRIMARY KEY,
    BookingID       INT NOT NULL,
    Amount          DECIMAL(8,2) NOT NULL,
    PaymentDate     DATETIME NOT NULL DEFAULT GETDATE(),
    PaymentMethod   NVARCHAR(20) NOT NULL
        CHECK (PaymentMethod IN ('Card','EFT','Cash','Mobile Wallet')),
    PaymentStatus   NVARCHAR(20) NOT NULL DEFAULT 'Pending'
        CHECK (PaymentStatus IN ('Pending','Paid','Refunded','Failed')),
    CONSTRAINT FK_Payments_Bookings FOREIGN KEY (BookingID)
        REFERENCES Bookings(BookingID) ON DELETE CASCADE
);
GO

/* =========================================================
   8. REVIEWS
   ========================================================= */
CREATE TABLE Reviews (
    ReviewID        INT IDENTITY(1,1) PRIMARY KEY,
    BookingID       INT NOT NULL UNIQUE,
    Rating          INT NOT NULL CHECK (Rating BETWEEN 1 AND 5),
    Comment         NVARCHAR(500),
    ReviewDate      DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_Reviews_Bookings FOREIGN KEY (BookingID)
        REFERENCES Bookings(BookingID) ON DELETE CASCADE
);
GO

/* =========================================================
   9. SAMPLE DATA (a few rows to practice queries on)
   ========================================================= */
INSERT INTO Clients (FirstName, LastName, Email, Phone, City, IsTravelingFrequently, HasLocalSupport, EmergencyContactName, EmergencyContactPhone)
VALUES
('Naledi', 'Mthembu', 'naledi.m@example.com', '0731234567', 'East London', 1, 0, 'Thandiwe Mthembu', '0739876543'),
('Amahle', 'Dlamini', 'amahle.d@example.com', '0721112222', 'Gqeberha', 1, 0, 'Sipho Dlamini', '0723334444'),
('Lerato', 'Nkosi', 'lerato.n@example.com', '0745556666', 'Mthatha', 0, 1, 'Palesa Nkosi', '0747778888');
GO

INSERT INTO Children (ClientID, FirstName, DateOfBirth, SpecialNeedsNotes)
VALUES
(1, 'Buhle', '2022-03-14', NULL),
(2, 'Sam', '2021-11-02', 'Mild nut allergy'),
(3, 'Zola', '2023-06-20', NULL);
GO

INSERT INTO Sitters (FirstName, LastName, Email, Phone, HourlyRate, YearsExperience, BackgroundCheckStatus, OffersOvernightCare, OffersEmergencyCare)
VALUES
('Zanele', 'Khumalo', 'zanele.k@example.com', '0761234567', 85.00, 4, 'Cleared', 1, 1),
('Thabo', 'Mokoena', 'thabo.m@example.com', '0762345678', 70.00, 2, 'Cleared', 0, 1),
('Nomvula', 'Sithole', 'nomvula.s@example.com', '0763456789', 95.00, 6, 'Cleared', 1, 0);
GO

INSERT INTO SitterAvailability (SitterID, DayOfWeek, StartTime, EndTime)
VALUES
(1, 'Monday', '07:00', '19:00'),
(1, 'Tuesday', '07:00', '19:00'),
(2, 'Friday', '18:00', '23:59'),
(3, 'Saturday', '08:00', '20:00');
GO

INSERT INTO Bookings (ClientID, SitterID, ChildID, BookingDate, StartTime, EndTime, IsOvernight, Status, TotalCost)
VALUES
(1, 1, 1, '2026-09-02', '08:00', '18:00', 0, 'Confirmed', 850.00),
(2, 3, 2, '2026-09-05', '20:00', '07:00', 1, 'Requested', 1140.00);
GO

INSERT INTO Payments (BookingID, Amount, PaymentMethod, PaymentStatus)
VALUES
(1, 850.00, 'Card', 'Paid');
GO

INSERT INTO Reviews (BookingID, Rating, Comment)
VALUES
(1, 5, 'Zanele was fantastic with Buhle, very reassuring while I was traveling for work.');
GO

SELECT *
FROM dbo.Clients


/* =========================================================
   10. A FEW STARTER QUERIES TO PRACTICE ON
   ========================================================= */

-- All bookings with client, child, and sitter names (multi-table JOIN)
-- SELECT b.BookingID, c.FirstName + ' ' + c.LastName AS Mother,
--        ch.FirstName AS Child, s.FirstName + ' ' + s.LastName AS Sitter,
--        b.BookingDate, b.Status
-- FROM Bookings b
-- JOIN Clients c  ON b.ClientID = c.ClientID
-- JOIN Children ch ON b.ChildID = ch.ChildID
-- JOIN Sitters s  ON b.SitterID = s.SitterID;

-- Sitters who offer overnight care and have cleared background checks
-- SELECT * FROM Sitters WHERE OffersOvernightCare = 1 AND BackgroundCheckStatus = 'Cleared';

-- Clients with no local support who travel frequently (core target market)
-- SELECT * FROM Clients WHERE IsTravelingFrequently = 1 AND HasLocalSupport = 0;