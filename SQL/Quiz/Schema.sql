--2. Create Tables
CREATE TABLE Artist (
  ArtistId INT PRIMARY KEY,
  Name VARCHAR(100) NOT NULL
);

CREATE TABLE Genre (
  GenreId INT PRIMARY KEY,
  Name VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE Album (
  AlbumId INT PRIMARY KEY,
  Title VARCHAR(150) NOT NULL,
  ArtistId INT NOT NULL REFERENCES Artist(ArtistId)
);

CREATE TABLE Track (
  TrackId INT PRIMARY KEY,
  Name VARCHAR(150) NOT NULL,
  AlbumId INT NOT NULL REFERENCES Album(AlbumId),
  GenreId INT NOT NULL REFERENCES Genre(GenreId),
  Milliseconds INT NOT NULL CHECK (Milliseconds > 0),
  UnitPrice DECIMAL(5,2) NOT NULL CHECK (UnitPrice >= 0)
);

CREATE TABLE Employee (
  EmployeeId INT PRIMARY KEY,
  FirstName VARCHAR(40) NOT NULL,
  LastName VARCHAR(40) NOT NULL,
  Title VARCHAR(50),
  ReportsTo INT NULL REFERENCES Employee(EmployeeId)
);

CREATE TABLE Customer (
  CustomerId INT PRIMARY KEY,
  FirstName VARCHAR(40) NOT NULL,
  LastName VARCHAR(40) NOT NULL,
  Country VARCHAR(40) NOT NULL,
  Email VARCHAR(80) NOT NULL UNIQUE,
  SupportRepId INT NULL REFERENCES Employee(EmployeeId)
);

CREATE TABLE Invoice (
  InvoiceId INT PRIMARY KEY,
  CustomerId INT NOT NULL REFERENCES Customer(CustomerId),
  InvoiceDate DATE NOT NULL,
  Total DECIMAL(10,2) NOT NULL DEFAULT 0
);

CREATE TABLE InvoiceLine (
  InvoiceLineId INT PRIMARY KEY,
  InvoiceId INT NOT NULL REFERENCES Invoice(InvoiceId),
  TrackId INT NOT NULL REFERENCES Track(TrackId),
  UnitPrice DECIMAL(5,2) NOT NULL,
  Quantity INT NOT NULL CHECK (Quantity > 0)
);

--3. Insert Sample Records
INSERT INTO Artist VALUES
(1, 'AC/DC'),
(2, 'Queen'),
(3, 'Miles Davis'),
(4, 'Metallica'),
(5, 'U2');

INSERT INTO Genre VALUES
(1, 'Rock'),
(2, 'Jazz'),
(3, 'Metal'),
(4, 'Pop');

INSERT INTO Album VALUES
(1, 'Back in Black', 1),
(2, 'A Night at the Opera', 2),
(3, 'Kind of Blue', 3),
(4, 'Master of Puppets', 4),
(5, 'Achtung Baby', 5);

INSERT INTO Track VALUES
(1, 'Hells Bells', 1, 1, 312000, 1.29),
(2, 'Back in Black', 1, 1, 255000, 0.99),
(3, 'You Shook Me All Night Long', 1, 1, 210000, 0.99),
(4, 'Bohemian Rhapsody', 2, 1, 355000, 1.29),
(5, 'Love of My Life', 2, 4, 219000, 0.99),
(6, 'So What', 3, 2, 562000, 0.99),
(7, 'Blue in Green', 3, 2, 337000, 1.29),
(8, 'Master of Puppets', 4, 3, 515000, 0.99),
(9, 'Battery', 4, 3, 312000, 0.99),
(10, 'One', 5, 4, 276000, 1.29),
(11, 'Mysterious Ways', 5, 1, 244000, 0.99),
(12, 'Freddie Freeloader', 3, 2, 586000, 0.99);

INSERT INTO Employee VALUES
(1, 'Andrew', 'Adams', 'General Manager', NULL),
(2, 'Nancy', 'Edwards', 'Sales Manager', 1),
(3, 'Jane', 'Peacock', 'Sales Support Agent', 2),
(4, 'Margaret', 'Park', 'Sales Support Agent', 2),
(5, 'Steve', 'Johnson', 'Sales Support Agent', 2);

INSERT INTO Customer VALUES
(1, 'Ali', 'Khan', 'Pakistan', 'ali.khan@example.com', 3),
(2, 'Sara', 'Ahmed', 'Pakistan', 'sara.ahmed@example.com', 4),
(3, 'John', 'Smith', 'USA', 'john.smith@example.com', 3),
(4, 'Emily', 'Brown', 'USA', 'emily.brown@example.com', 4),
(5, 'Lucas', 'Silva', 'Brazil', 'lucas.silva@example.com', 5),
(6, 'Priya', 'Sharma', 'India', 'priya.sharma@example.com', 3),
(7, 'Emma', 'Wilson', 'Canada', 'emma.wilson@example.com', 5),
(8, 'Omar', 'Farooq', 'Pakistan', 'omar.farooq@example.com', NULL);

INSERT INTO Invoice VALUES
(1, 1, '2025-01-05', 3.57),
(2, 3, '2025-01-18', 2.97),
(3, 2, '2025-02-02', 2.28),
(4, 4, '2025-02-14', 4.56),
(5, 5, '2025-03-03', 3.27),
(6, 1, '2025-03-21', 3.57),
(7, 6, '2025-04-09', 3.87),
(8, 3, '2025-04-25', 1.98),
(9, 2, '2025-05-11', 5.55),
(10, 7, '2025-05-30', 2.28),
(11, 4, '2025-06-07', 3.27),
(12, 1, '2025-06-19', 3.27);

INSERT INTO InvoiceLine VALUES
(1, 1, 1, 1.29, 1),
(2, 1, 4, 1.29, 1),
(3, 1, 6, 0.99, 1),
(4, 2, 8, 0.99, 2),
(5, 2, 9, 0.99, 1),
(6, 3, 4, 1.29, 1),
(7, 3, 5, 0.99, 1),
(8, 4, 10, 1.29, 1),
(9, 4, 11, 0.99, 1),
(10, 4, 1, 1.29, 1),
(11, 4, 2, 0.99, 1),
(12, 5, 6, 0.99, 1),
(13, 5, 7, 1.29, 1),
(14, 5, 12, 0.99, 1),
(15, 6, 8, 0.99, 1),
(16, 6, 10, 1.29, 2),
(17, 7, 4, 1.29, 3),
(18, 8, 2, 0.99, 1),
(19, 8, 3, 0.99, 1),
(20, 9, 12, 0.99, 2),
(21, 9, 1, 1.29, 1),
(22, 9, 8, 0.99, 1),
(23, 9, 4, 1.29, 1),
(24, 10, 5, 0.99, 1),
(25, 10, 10, 1.29, 1),
(26, 11, 9, 0.99, 2),
(27, 11, 4, 1.29, 1),
(28, 12, 11, 0.99, 1),
(29, 12, 7, 1.29, 1),
(30, 12, 2, 0.99, 1);

