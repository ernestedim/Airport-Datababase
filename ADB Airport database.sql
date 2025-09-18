-- Create the AdbAirport Database
CREATE DATABASE AdbAirport;
GO

-- Use the newly created database
USE AdbAirport;
GO


















-- Creating the Employee Table with self-referencing SupervisorID
CREATE TABLE Employee (
    EmployeeID INT IDENTITY(1,1) PRIMARY KEY,
    SupervisorID INT NULL,
    Username NVARCHAR(50) UNIQUE NOT NULL,
    PasswordHash NVARCHAR(255) NOT NULL,
    Role NVARCHAR(20) NOT NULL CHECK (Role IN ('Ticketing Staff', 'Supervisor')),
    Email NVARCHAR(100) UNIQUE NOT NULL,
    Name NVARCHAR(100) NOT NULL,
    LastPasswordChange DATETIME NOT NULL,
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedAt DATETIME NOT NULL,  
    CONSTRAINT FK_Employee_Supervisor FOREIGN KEY (SupervisorID) REFERENCES Employee(EmployeeID) ON DELETE NO ACTION,
    CONSTRAINT FK_Supervisor_Exists FOREIGN KEY (SupervisorID) REFERENCES Employee(EmployeeID) ON DELETE NO ACTION -- Ensuring SupervisorID is valid if not NULL
);
GO









-- Creating the Passenger Table
CREATE TABLE Passenger (
    PassengerID INT IDENTITY(1,1) PRIMARY KEY,
    PNR NVARCHAR(10) UNIQUE NOT NULL,
    FirstName NVARCHAR(50) NOT NULL,
    LastName NVARCHAR(50) NOT NULL,
    Email NVARCHAR(100) UNIQUE NOT NULL,
    DoB DATE NOT NULL,
    MealPreference NVARCHAR(15) NULL CHECK (MealPreference IN ('Vegetarian', 'Non-Vegetarian')), -- Meal Preference should not be empty
    EmergencyContactName NVARCHAR(100) NULL,
    EmergencyContactPhone NVARCHAR(20) NULL,
    EmergencyContactRelationship NVARCHAR(50) NULL,
    CreatedAt DATETIME NOT NULL
);
GO





-- Creating the Flights Table
CREATE TABLE Flights (
    FlightID INT IDENTITY(1,1) PRIMARY KEY,
    FlightNumber NVARCHAR(10) NOT NULL,
    DepartureTime DATETIME NOT NULL,
    ArrivalTime DATETIME NOT NULL,
    Duration AS DATEDIFF(MINUTE, DepartureTime, ArrivalTime) PERSISTED,
    Origin NVARCHAR(50) NOT NULL,
    Destination NVARCHAR(50) NOT NULL,
    AircraftModel NVARCHAR(50) NOT NULL,
    AircraftCapacity INT NOT NULL CHECK (AircraftCapacity > 0),
    AirlineName NVARCHAR(100) NOT NULL,
    CONSTRAINT CHK_Flight_Origin_Destination CHECK (Origin <> Destination)
);
GO





-- Creating the Reservations Table
CREATE TABLE Reservations (
    ReservationID INT IDENTITY(1,1) PRIMARY KEY,
    PassengerID INT NOT NULL FOREIGN KEY REFERENCES Passenger(PassengerID) ON DELETE CASCADE,
    FlightID INT NOT NULL FOREIGN KEY REFERENCES Flights(FlightID) ON DELETE CASCADE,
    PNR NVARCHAR(10) UNIQUE NOT NULL,
    Status NVARCHAR(15) NOT NULL CHECK (Status IN ('Confirmed', 'Pending', 'Cancelled')),
    ReservationDate DATETIME NOT NULL CHECK (ReservationDate >= GETDATE()), -- Ensures future reservations
    SeatNumber NVARCHAR(5) NULL
);
GO





-- Creating the Tickets Table
CREATE TABLE Tickets (
    TicketID INT IDENTITY(1,1) PRIMARY KEY,
    ReservationID INT NOT NULL FOREIGN KEY REFERENCES Reservations(ReservationID) ON DELETE CASCADE,
    IssuingEmployeeID INT NULL FOREIGN KEY REFERENCES Employee(EmployeeID) ON DELETE SET NULL,
    IssueDate DATE NOT NULL, 
    IssueTime TIME NOT NULL, 
    Class NVARCHAR(15) NOT NULL CHECK (Class IN ('Economy', 'Business', 'First-Class')),
    BaseFare DECIMAL(10,2) NOT NULL CHECK (BaseFare > 0),
    TotalFare DECIMAL(10,2) NOT NULL,
    SeatNumber NVARCHAR(5) NOT NULL,
    EBoardingNumber NVARCHAR(15) UNIQUE NOT NULL,
	CONSTRAINT CHK_TotalFare CHECK (TotalFare >= BaseFare)  -- Table-level constraint
);
GO




-- Creating the Baggage Table
CREATE TABLE Baggage (
    BaggageID INT IDENTITY(1,1) PRIMARY KEY,
    TicketID INT NOT NULL FOREIGN KEY REFERENCES Tickets(TicketID) ON DELETE CASCADE,
    Weight DECIMAL(5,2) NOT NULL CHECK (Weight > 0),
    Status NVARCHAR(20) NOT NULL CHECK (Status IN ('Checked-In', 'Loaded')),
    Fee DECIMAL(10,2) NOT NULL CHECK (Fee >= 0)
);
GO







-- Creating the AdditionalServices Table
CREATE TABLE AdditionalServices (
    ServiceID INT IDENTITY(1,1) PRIMARY KEY,
    TicketID INT NOT NULL FOREIGN KEY REFERENCES Tickets(TicketID) ON DELETE CASCADE,
    ServiceType NVARCHAR(50) NOT NULL CHECK (ServiceType IN ('Extra Baggage', 'Upgraded Meal', 'Preferred Seat')),
    Quantity INT NOT NULL CHECK (Quantity >= 0),
    ServiceFee DECIMAL(10,2) NOT NULL CHECK (ServiceFee >= 0)
);
GO







-- Creating the AuthenticationLog Table
CREATE TABLE AuthenticationLog (
    AuthID INT IDENTITY(1,1) PRIMARY KEY,
    EmployeeID INT NOT NULL FOREIGN KEY REFERENCES Employee(EmployeeID) ON DELETE CASCADE,
    LoginTimestamp DATETIME NOT NULL,
    LogoutTimestamp DATETIME,
    Status NVARCHAR(50) NOT NULL CHECK (Status IN ('Success', 'Failed')),
    ActionType NVARCHAR(50) NOT NULL,
    IPAddress NVARCHAR(15) NOT NULL,
    SupervisorIntervention BIT NOT NULL,
    SessionID NVARCHAR(50) NOT NULL
);
GO



INSERT INTO Employee (SupervisorID, Username, PasswordHash, Role, Email, Name, LastPasswordChange, IsActive, CreatedAt)
VALUES
    (NULL, 'mjordan', 'hashed_pw_1', 'Supervisor', 'mjordan@adbairport.com', 'Michael Jordan', '2025-03-01', 1, '2025-03-01'),
    (1, 'bwilliams', 'hashed_pw_2', 'Supervisor', 'bwilliams@adbairport.com', 'Bruce Williams', '2025-03-02', 1, '2025-03-02'),
    (1, 'sjones', 'hashed_pw_3', 'Supervisor', 'sjones@adbairport.com', 'Sandra Jones', '2025-03-03', 1, '2025-03-03'),
    (2, 'eedim', 'hashed_pw_4', 'Ticketing Staff', 'ernestedim@adbairport.com', 'Ernest Edim', '2025-03-04', 1, '2025-03-04'),
    (2, 'lwilson', 'hashed_pw_5', 'Ticketing Staff', 'lwilson@adbairport.com', 'Laura Wilson', '2025-03-05', 1, '2025-03-05'),
    (3, 'ckent', 'hashed_pw_6', 'Ticketing Staff', 'ckent@adbairport.com', 'Clark Kent', '2025-03-06', 1, '2025-03-06'),
    (3, 'pwayne', 'hashed_pw_7', 'Ticketing Staff', 'pwayne@adbairport.com', 'Paul Wayne', '2025-03-07', 1, '2025-03-07'),
    (2, 'rparker', 'hashed_pw_8', 'Ticketing Staff', 'rparker@adbairport.com', 'Richard Parker', '2025-03-08', 1, '2025-03-08'),
    (3, 'aevans', 'hashed_pw_9', 'Ticketing Staff', 'aevans@adbairport.com', 'Alice Evans', '2025-03-09', 1, '2025-03-09'),
    (3, 'mmurphy', 'hashed_pw_10', 'Ticketing Staff', 'mmurphy@adbairport.com', 'Michael Murphy', '2025-03-10', 1, '2025-03-10');







SELECT * FROM Employee;















INSERT INTO Passenger (PNR, FirstName, LastName, Email, DoB, MealPreference, EmergencyContactName, EmergencyContactPhone, EmergencyContactRelationship, CreatedAt)
VALUES
    ('PNR001', 'Alice', 'Brown', 'alice.brown@email.com', '1980-05-10', 'Vegetarian', 'Bob Brown', '123-456-7890', 'Spouse', '2025-03-01'),
    ('PNR002', 'John', 'Doe', 'john.doe@email.com', '1995-08-20', 'Non-Vegetarian', 'Jane Doe', '987-654-3210', 'Sister', '2025-03-02'),
    ('PNR003', 'Emma', 'Wilson', 'emma.wilson@email.com', '2000-12-15', 'Vegetarian', 'Peter Wilson', '456-789-1230', 'Parent', '2025-03-03'),
    ('PNR004', 'David', 'Clark', 'david.clark@email.com', '1982-09-05', 'Non-Vegetarian', 'Sarah Clark', '654-321-9870', 'Wife', '2025-03-04'),
    ('PNR005', 'Sophia', 'Evans', 'sophia.evans@email.com', '1998-07-25', 'Vegetarian', 'Thomas Evans', '321-654-0987', 'Brother', '2025-03-05'),
    ('PNR006', 'Robert', 'Jones', 'robert.jones@email.com', '1979-02-28', 'Non-Vegetarian', 'Laura Jones', '567-890-1234', 'Mother', '2025-03-06'),
    ('PNR007', 'Linda', 'Taylor', 'linda.taylor@email.com', '1990-06-30', 'Vegetarian', 'Samuel Taylor', '678-901-2345', 'Husband', '2025-03-07'),
    ('PNR008', 'Michael', 'Davis', 'michael.davis@email.com', '1985-11-11', 'Non-Vegetarian', 'Jessica Davis', '789-012-3456', 'Sister', '2025-03-08'),
    ('PNR009', 'Angela', 'Smith', 'angela.smith@email.com', '1975-04-20', 'Vegetarian', 'William Smith', '890-123-4567', 'Father', '2025-03-09'),
    ('PNR010', 'Kevin', 'Miller', 'kevin.miller@email.com', '1993-10-10', 'Non-Vegetarian', 'Emily Miller', '901-234-5678', 'Wife', '2025-03-10');






SELECT * FROM Passenger;















INSERT INTO Flights (FlightNumber, DepartureTime, ArrivalTime, Origin, Destination, AircraftModel, AircraftCapacity, AirlineName)
VALUES
    ('ADB101', '2025-11-01 08:00:00', '2025-11-01 10:30:00', 'New York', 'Los Angeles', 'Boeing 737', 180, 'Air ADB'),
    ('ADB102', '2025-06-01 23:30:00', '2025-06-02 14:45:00', 'Chicago', 'Miami', 'Airbus A320', 160, 'Air ADB'),
    ('ADB103', '2025-11-03 06:00:00', '2025-11-03 09:15:00', 'Houston', 'Seattle', 'Boeing 757', 200, 'Air ADB'),
    ('ADB104', '2025-04-01 23:30:00', '2025-04-02 12:00:00', 'San Francisco', 'Dallas', 'Boeing 737', 180, 'Air ADB'),
    ('ADB105', '2025-11-05 14:45:00', '2025-11-05 17:30:00', 'Boston', 'Denver', 'Airbus A321', 190, 'Air ADB'),
    ('ADB106', '2025-11-06 11:15:00', '2025-11-06 13:50:00', 'Orlando', 'Las Vegas', 'Boeing 737', 180, 'Air ADB'),
    ('ADB107', '2025-11-07 07:45:00', '2025-11-07 10:00:00', 'Los Angeles', 'Chicago', 'Boeing 757', 200, 'Air ADB'),
    ('ADB108', '2025-11-08 15:30:00', '2025-11-08 18:10:00', 'Miami', 'New York', 'Airbus A320', 160, 'Air ADB'),
    ('ADB109', '2025-11-09 17:00:00', '2025-11-09 20:15:00', 'Seattle', 'Houston', 'Boeing 757', 200, 'Air ADB'),
    ('ADB110', '2025-11-10 10:30:00', '2025-11-10 13:45:00', 'Dallas', 'San Francisco', 'Boeing 737', 180, 'Air ADB');













SELECT * FROM Flights;











INSERT INTO Reservations (PassengerID, FlightID, PNR, Status, ReservationDate, SeatNumber)
VALUES
    (1, 1, 'PNR001', 'Confirmed', '2025-11-01 07:00:00', '12A'),
    (2, 2, 'PNR002', 'Confirmed', '2025-11-02 11:00:00', '15B'),
    (3, 3, 'PNR003', 'Pending', '2025-11-03 05:30:00', '22C'),
    (4, 4, 'PNR004', 'Confirmed', '2025-04-01 23:30:00', '10D'),
    (5, 5, 'PNR005', 'Cancelled', '2025-11-05 13:30:00', '8E'),
    (6, 6, 'PNR006', 'Pending', '2025-11-06 10:45:00', '6F'),
    (7, 7, 'PNR007', 'Pending', '2025-11-07 06:45:00', '14A'),
    (8, 8, 'PNR008', 'Confirmed', '2025-11-08 14:30:00', '19B'),
    (9, 9, 'PNR009', 'Pending', '2025-11-09 16:30:00', '23C'),
    (10, 10, 'PNR010', 'Pending', '2025-11-10 09:00:00', '5D');


SELECT * FROM Reservations;
















INSERT INTO Tickets (ReservationID, IssuingEmployeeID, IssueDate, IssueTime, Class, BaseFare, TotalFare, SeatNumber, EBoardingNumber)
VALUES
    (1, 1, '2025-03-30', '08:30:00', 'Economy', 200.00, 220.00, '12A', 'EBD001'),
    (2, 2, '2025-03-31', '11:45:00', 'Business', 400.00, 450.00, '15B', 'EBD002'),
    (3, 3, '2025-03-01', '06:00:00', 'First-Class', 1000.00, 1050.00, '22C', 'EBD003'),
    (4, 1, '2025-03-02', '09:15:00', 'Business', 180.00, 200.00, '10D', 'EBD004'),
    (5, 2, '2025-03-03', '13:00:00', 'Economy', 150.00, 170.00, '8E', 'EBD005'),
    (6, 3, '2025-03-04', '10:30:00', 'Business', 500.00, 550.00, '6F', 'EBD006'),
    (7, 1, '2025-03-05', '07:00:00', 'Economy', 220.00, 240.00, '14A', 'EBD007'),
    (8, 2, '2025-03-06', '15:45:00', 'Business', 450.00, 480.00, '19B', 'EBD008'),
    (9, 3, '2025-03-07', '17:15:00', 'Economy', 210.00, 230.00, '23C', 'EBD009'),
    (10, NULL, '2025-03-08', '09:45:00', 'First-Class', 1100.00, 1150.00, '5D', 'EBD010');




SELECT * FROM Tickets;















INSERT INTO Baggage (TicketID, Weight, Status, Fee)
VALUES
    (1, 23.50, 'Checked-In', 30.00),
    (2, 18.00, 'Loaded', 25.00),
    (3, 25.00, 'Checked-In', 35.00),
    (4, 20.75, 'Loaded', 28.00),
    (5, 22.30, 'Checked-In', 32.00),
    (6, 19.80, 'Loaded', 27.00),
    (7, 21.50, 'Checked-In', 29.00),
    (8, 24.00, 'Loaded', 34.00),
    (9, 17.90, 'Checked-In', 24.00),
    (10, 26.00, 'Loaded', 36.00);



SELECT * FROM Baggage;
















INSERT INTO AdditionalServices (TicketID, ServiceType, Quantity, ServiceFee)
VALUES
    (1, 'Extra Baggage', 1, 100.00),
    (2, 'Upgraded Meal', 1, 20.00),
    (3, 'Preferred Seat', 1, 30.00),
    (4, 'Extra Baggage', 2, 100.00),
    (5, 'Upgraded Meal', 1, 20.00),
    (6, 'Preferred Seat', 1, 30.00),
    (7, 'Extra Baggage', 1, 100.00),
    (8, 'Upgraded Meal', 2, 20.00),
    (9, 'Preferred Seat', 1, 30.00),
    (10, 'Extra Baggage', 2, 100.00);





SELECT * FROM AdditionalServices;














INSERT INTO AuthenticationLog (EmployeeID, LoginTimestamp, LogoutTimestamp, Status, ActionType, IPAddress, SupervisorIntervention, SessionID)
VALUES
    (1, '2025-11-01 08:00:00', '2025-11-01 08:30:00', 'Success', 'Login', '192.168.1.1', 0, 'S01'),
    (2, '2025-11-02 12:15:00', '2025-11-02 12:45:00', 'Failed', 'Login', '192.168.1.2', 1, 'S02'),
    (3, '2025-11-03 06:15:00', '2025-11-03 06:45:00', 'Success', 'Login', '192.168.1.3', 0, 'S03'),
    (4, '2025-11-04 09:40:00', '2025-11-04 10:10:00', 'Success', 'Login', '192.168.1.4', 0, 'S04'),
    (5, '2025-11-05 14:50:00', '2025-11-05 15:20:00', 'Failed', 'Login', '192.168.1.5', 1, 'S05'),
    (6, '2025-11-06 11:20:00', '2025-11-06 11:50:00', 'Success', 'Login', '192.168.1.6', 0, 'S06'),
    (7, '2025-11-07 07:50:00', '2025-11-07 08:20:00', 'Failed', 'Login', '192.168.1.7', 1, 'S07'),
    (8, '2025-11-08 15:40:00', '2025-11-08 16:10:00', 'Success', 'Login', '192.168.1.8', 0, 'S08'),
    (9, '2025-11-09 17:10:00', '2025-11-09 17:40:00', 'Failed', 'Login', '192.168.1.9', 1, 'S09'),
    (10, '2025-11-10 10:40:00', '2025-11-10 11:10:00', 'Success', 'Login', '192.168.1.10', 0, 'S10');



SELECT * FROM AuthenticationLog;













-- Question 2) Add the constraint to check that the reservation date is not in the past
ALTER TABLE Reservations 
ADD CONSTRAINT CHK_Reservation_FutureDate 
CHECK (ReservationDate >= SYSDATETIME());








-- Question 3a) Identifying Passengers with Pending Reservations
SELECT DISTINCT P.PassengerID, P.FirstName, P.LastName, P.Email, P.DoB
FROM Passenger P
JOIN Reservations R ON P.PassengerID = R.PassengerID
WHERE R.Status = 'Pending';






-- QUestion 3b) Identifying Passengers Older Than 40 Years
SELECT PassengerID, FirstName, LastName, Email, DoB
FROM Passenger
WHERE DATEDIFF(YEAR, DoB, GETDATE()) > 40;










-- Question 3c) Identifying Passengers with Pending Reservations and Over 40 Years Old
SELECT DISTINCT P.PassengerID, P.FirstName, P.LastName, P.Email, P.DoB
FROM Passenger P
JOIN Reservations R 
ON P.PassengerID = R.PassengerID
WHERE R.Status = 'Pending' 
AND DATEDIFF(YEAR, P.DoB, GETDATE()) > 40;



-- 4a) Search for Passengers by Last Name and Sort by Most Recent Ticket
GO
CREATE PROCEDURE SearchPassengerByLastName
    @LastName NVARCHAR(50)
AS
BEGIN
    SELECT P.PassengerID, P.FirstName, P.LastName, T.TicketID, T.IssueDate, T.IssueTime
    FROM Passenger P
    JOIN Reservations R ON P.PassengerID = R.PassengerID
    JOIN Tickets T ON R.ReservationID = T.ReservationID
    WHERE P.LastName LIKE '%' + @LastName + '%'
    ORDER BY T.IssueDate DESC, T.IssueTime DESC;
END;
GO



-- Verifying 4a above
EXEC SearchPassengerByLastName Doe;





-- Question 4b) Get Business Class Passengers with Reservations Today and Meal Preference
GO
CREATE PROCEDURE GetBusinessClassPassengersToday
AS
BEGIN
    SELECT P.PassengerID, P.FirstName, P.LastName, P.MealPreference, T.Class, R.ReservationDate
    FROM Passenger P
    JOIN Reservations R ON P.PassengerID = R.PassengerID
    JOIN Tickets T ON R.ReservationID = T.ReservationID
    WHERE T.Class = 'Business' 
    AND CAST(R.ReservationDate AS DATE) = CAST(GETDATE() AS DATE);
END;
GO


-- Verifying 4b above
EXEC GetBusinessClassPassengersToday;



-- 4c) Insert a New Employee
GO
CREATE PROCEDURE InsertNewEmployee
    @Username NVARCHAR(50),
    @PasswordHash NVARCHAR(255),
    @Role NVARCHAR(20),
    @Email NVARCHAR(100),
    @Name NVARCHAR(100),
    @SupervisorID INT NULL
AS
BEGIN
    INSERT INTO Employee (Username, PasswordHash, Role, Email, Name, SupervisorID, LastPasswordChange, IsActive, CreatedAt)
    VALUES (@Username, @PasswordHash, @Role, @Email, @Name, @SupervisorID, GETDATE(), 1, GETDATE());
END;
GO

SELECT * FROM Employee;


-- Verifying 4c above
EXEC InsertNewEmployee  
    @Username = 'qdsuf',  
    @PasswordHash = '5f4dcc3b5aa765d',
    @Role = 'Ticketing Staff',  
    @Email = 'qdsuf@adbairport.com',  
    @Name = 'Quadri Yusuf',  
    @SupervisorID = 2; 
GO

-- Verifying 4c above
SELECT * FROM Employee;




-- Question 4d) Update Passenger Details
GO
CREATE PROCEDURE UpdatePassengerDetails
    @PassengerID INT,
    @FirstName NVARCHAR(50),
    @LastName NVARCHAR(50),
    @Email NVARCHAR(100),
    @DoB DATE,
    @MealPreference NVARCHAR(15)
AS
BEGIN
    SET NOCOUNT ON;

    -- Start transaction for safety
    BEGIN TRANSACTION;

    -- Check if Passenger Exists
    IF EXISTS (SELECT 1 FROM Passenger WHERE PassengerID = @PassengerID)
    BEGIN
        -- Update the Passenger Details
        UPDATE Passenger
        SET FirstName = @FirstName,
            LastName = @LastName,
            Email = @Email,
            DoB = @DoB,
            MealPreference = @MealPreference
        WHERE PassengerID = @PassengerID;

        -- Commit transaction if update was successful
        COMMIT TRANSACTION;

        PRINT 'Passenger details updated successfully.';
    END
    ELSE
    BEGIN
        -- Rollback transaction in case of failure
        ROLLBACK TRANSACTION;

        PRINT 'Error: PassengerID not found.';
    END;
END;
GO





-- Verifying 4d above
EXEC UpdatePassengerDetails
    @PassengerID = 9,
    @FirstName = 'Loveth',
    @LastName = 'Utin',
    @Email = 'lovethutin@email.com',
    @DoB = '1989-06-25',
    @MealPreference = 'Vegetarian';
GO


-- Verifying 4d above
SELECT * FROM Passenger;




-- Question 5) Creating the View for Employee Revenue on a Flight
GO
CREATE VIEW EmployeeRevenueByFlight AS
SELECT 
    E.EmployeeID,
    E.Name AS EmployeeName,
    F.FlightID,
    F.FlightNumber,
    T.TicketID,
    T.EBoardingNumber,
    T.Class,
    T.BaseFare,
    T.TotalFare,
    ISNULL(B.Weight, 0) AS BaggageWeight,
    ISNULL(B.Fee, 0) AS BaggageFee,
    A.ServiceType,
    ISNULL(A.Quantity, 0) AS ServiceQuantity,
    ISNULL(A.ServiceFee, 0) AS ServiceFee,
    (T.TotalFare + ISNULL(B.Fee, 0) + ISNULL(A.ServiceFee * A.Quantity, 0)) AS TotalRevenue
FROM Tickets T
JOIN Reservations R ON T.ReservationID = R.ReservationID
JOIN Flights F ON R.FlightID = F.FlightID
LEFT JOIN Employee E ON T.IssuingEmployeeID = E.EmployeeID
LEFT JOIN Baggage B ON T.TicketID = B.TicketID
LEFT JOIN AdditionalServices A ON T.TicketID = A.TicketID;
GO




-- Verifying 5 above
SELECT * FROM EmployeeRevenueByFlight WHERE EmployeeID = 1 AND FlightID = 4;









-- 6. Create a trigger so that the current seat allotment of a passenger automatically updates to reserved when the ticket is issued.
GO
CREATE TRIGGER trg_UpdateSeatOnTicketIssue
ON Tickets
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    -- Update only affected reservations to 'Reserved' when a ticket is issued
    UPDATE R
    SET Status = 'Reserved'
    FROM Reservations R
    INNER JOIN inserted I ON R.ReservationID = I.ReservationID
    WHERE R.Status <> 'Reserved';
END;
GO











-- Checking Before Execution
SELECT ReservationID, Status FROM Reservations WHERE ReservationID = 3;













--Inserting a Ticket to Fire the Trigger
INSERT INTO Tickets (ReservationID, IssuingEmployeeID, IssueDate, IssueTime, Class, BaseFare, TotalFare, SeatNumber, EBoardingNumber)
VALUES (3, 2, '2025-06-03', '08:00:00', 'Business', 250.00, 300.00, '22C', 'EBD123456');












--Update the CHECK Constraint to Include 'Reserved'
ALTER TABLE Reservations DROP CONSTRAINT CK__Reservati__Statu__5535A963;

ALTER TABLE Reservations ADD CONSTRAINT CK_Status_Reservations 
CHECK (Status IN ('Confirmed', 'Pending', 'Cancelled', 'Reserved'));


















--Checking After Execution
SELECT ReservationID, Status FROM Reservations WHERE ReservationID = 3;



-- 7. You should provide a function or view which allows the ticketing system to identify the total number of baggage’s 
-- (which are checkedin) made on a specified date for a specific flight.
GO
CREATE VIEW vw_CheckedInBaggageCount AS
SELECT 
    F.FlightID,
    F.FlightNumber,
    T.IssueDate,
    COUNT(B.BaggageID) AS TotalCheckedInBaggage
FROM Flights F
JOIN Reservations R ON F.FlightID = R.FlightID
JOIN Tickets T ON R.ReservationID = T.ReservationID
JOIN Baggage B ON T.TicketID = B.TicketID
WHERE B.Status = 'Checked-In'
GROUP BY F.FlightID, F.FlightNumber, T.IssueDate;
GO






-- Calling and Testing 7 above
SELECT * FROM vw_CheckedInBaggageCount 
WHERE FlightNumber = 'ADB101' 
AND IssueDate = '2025-03-30';



--8a) User-Defined Function: Calculate Total Revenue for a Flight including fares and additional service fees.
GO
CREATE FUNCTION fn_TotalFlightRevenue (@FlightID INT)  
RETURNS DECIMAL(10,2)  
AS  
BEGIN  
    DECLARE @TotalRevenue DECIMAL(10,2);

    SELECT @TotalRevenue = 
        SUM(T.TotalFare) + 
        SUM(ISNULL(A.ServiceFee, 0)) + 
        SUM(ISNULL(B.Fee, 0))
    FROM Reservations R
    JOIN Tickets T ON R.ReservationID = T.ReservationID
    LEFT JOIN AdditionalServices A ON T.TicketID = A.TicketID
    LEFT JOIN Baggage B ON T.TicketID = B.TicketID
    WHERE R.FlightID = @FlightID;

    RETURN ISNULL(@TotalRevenue, 0);
END;
GO



-- Calling and Testing 8a above
SELECT dbo.fn_TotalFlightRevenue(1) AS FlightRevenue;




--8b Trigger: Auto-Cancel Expired Pending Reservations, i.e. Reservations of over 1 year
GO
CREATE TRIGGER trg_AutoCancelPendingReservations
ON Reservations
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Cancel reservations that have been pending for over 1 year
    UPDATE Reservations
    SET Status = 'Cancelled'
    WHERE Status = 'Pending' 
      AND ReservationDate < DATEADD(YEAR, -1, GETDATE());
END;
GO



-- 8c) T-SQL Query to retrieve all issued tickets along with Passenger details (name, email, meal preference), Flight details (origin, destination, and schedule), Issuing employee details (who issued the ticket), Total fare breakdown (including baggage fees and additional services) and Reservations that were confirmed.
WITH BaggageSummary AS (
    -- Subquery to calculate total baggage fee per ticket
    SELECT 
        TicketID, 
        SUM(Fee) AS TotalBaggageFee
    FROM Baggage
    GROUP BY TicketID
),
ServiceSummary AS (
    -- Subquery to calculate total additional service fee per ticket
    SELECT 
        TicketID, 
        SUM(ServiceFee) AS TotalServiceFee
    FROM AdditionalServices
    GROUP BY TicketID
)
SELECT 
    T.TicketID,
    P.FirstName + ' ' + P.LastName AS PassengerName,
    P.Email,
    P.MealPreference,
    F.FlightNumber,
    F.Origin,
    F.Destination,
    F.DepartureTime,
    F.ArrivalTime,
    E.Name AS IssuingEmployee,
    T.BaseFare,
    COALESCE(BS.TotalBaggageFee, 0) AS BaggageFees,
    COALESCE(SS.TotalServiceFee, 0) AS ServiceFees,
    (T.BaseFare + COALESCE(BS.TotalBaggageFee, 0) + COALESCE(SS.TotalServiceFee, 0)) AS TotalFare
FROM Tickets T
JOIN Reservations R ON T.ReservationID = R.ReservationID
JOIN Passenger P ON R.PassengerID = P.PassengerID
JOIN Flights F ON R.FlightID = F.FlightID
LEFT JOIN Employee E ON T.IssuingEmployeeID = E.EmployeeID
LEFT JOIN BaggageSummary BS ON T.TicketID = BS.TicketID
LEFT JOIN ServiceSummary SS ON T.TicketID = SS.TicketID
WHERE R.Status = 'Confirmed'
ORDER BY F.DepartureTime DESC;














