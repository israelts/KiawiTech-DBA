-- Create database call Tesla 
CREATE DATABASE TeslaDB;
GO

-- Use database TeslaDB
USE TeslaDB;
Go

-- Create Schemas 
CREATE SCHEMA HR;
GO
CREATE SCHEMA Finnace;
GO
CREATE SCHEMA IT;
GO

-- Creation of tables from each schemas 
	CREATE TABLE HR.Employee
(
    EmployeeID INT IDENTITY(100,1),
    FirstName VARCHAR(50),
    LastName VARCHAR(50),
    Gender VARCHAR(10),
    Email VARCHAR(100),
    HireDate DATE,
    Salary DECIMAL(10,2)
);
GO

CREATE TABLE HR.Department
(
    DepartmentID INT,
    DepartmentName VARCHAR(100),
    Location VARCHAR(100)
);
GO
CREATE TABLE Finnace.Salary
(
    SalaryID INT,
    EmployeeID INT,
    BasicSalary DECIMAL(10,2),
    Allowance DECIMAL(10,2),
    Deduction DECIMAL(10,2),
    NetSalaryStored AS
(BasicSalary + Allowance - Deduction) PERSISTED
);
GO
CREATE TABLE Finance.Payment
(
    PaymentID INT,
    EmployeeID INT,
    PaymentDate DATE,
    Amount DECIMAL(10,2),
    PaymentMethod VARCHAR(30)
);
GO
CREATE TABLE IT.Equipment
(
    EquipmentID INT,
    EquipmentName VARCHAR(100),
    Brand VARCHAR(50),
    PurchaseDate DATE,
    Price DECIMAL(10,2)
);
GO
CREATE TABLE IT.Software
(
    SoftwareID INT,
    SoftwareName VARCHAR(100),
    LicenseType VARCHAR(50),
    ExpiryDate DATE
);
GO

INSERT INTO HR.Employee
(FirstName, LastName, Gender, Email, HireDate, Salary)
VALUES
('John', 'Smith', 'Male', 'john@gmail.com', '2024-01-15', 15000.00),
('Mary', 'Johnson', 'Female', 'mary@gmail.com', '2023-05-20', 18000.00),
('David', 'Brown', 'Male', 'david@gmail.com', '2022-09-10', 22000.00),
('Sarah', 'Wilson', 'Female', 'sarah@gmail.com', '2025-02-01', 17000.00),
('Peter', 'Miller', 'Male', 'peter@gmail.com', '2024-07-12', 16000.00);
GO
INSERT INTO HR.Department
(DepartmentID, DepartmentName, Location)
VALUES
(1, 'Human Resources', 'Johannesburg'),
(2, 'Marketing', 'Pretoria'),
(3, 'Administration', 'Durban'),
(4, 'Operations', 'Cape Town');
GO
INSERT INTO Finnace.Salary
(SalaryID, EmployeeID, BasicSalary, Allowance, Deduction)
VALUES
(1, 100, 15000, 2000, 500),
(2, 101, 18000, 2500, 700),
(3, 102, 22000, 3000, 1000),
(4, 103, 17000, 1500, 500),
(5, 104, 16000, 2000, 400);
GO
INSERT INTO Finance.Payment
(PaymentID, EmployeeID, PaymentDate, Amount, PaymentMethod)
VALUES
(1, 100, '2026-10-25', 16500, 'Bank Transfer'),
(2, 101, '2026-10-25', 19800, 'Bank Transfer'),
(3, 102, '2026-10-25', 24000, 'Bank Transfer'),
(4, 103, '2026-10-25', 18000, 'Bank Transfer');
GO
INSERT INTO IT.Equipment
(EquipmentID, EquipmentName, Brand, PurchaseDate, Price)
VALUES
(1, 'Laptop', 'Dell', '2025-01-10', 12000),
(2, 'Desktop Computer', 'HP', '2024-05-15', 10000),
(3, 'Printer', 'Canon', '2025-03-20', 4500),
(4, 'Monitor', 'Samsung', '2025-06-12', 3500);
GO
INSERT INTO IT.Software
(SoftwareID, SoftwareName, LicenseType, ExpiryDate)
VALUES
(1, 'Microsoft Office', 'Annual', '2027-01-01'),
(2, 'Windows 11', 'Perpetual', NULL),
(3, 'SQL Server', 'Developer', NULL),
(4, 'Adobe Photoshop', 'Annual', '2027-05-20');
GO

SELECT
    EmployeeID,
    BasicSalary,
    Allowance,
    Deduction,
    NetSalaryStored
FROM Finnace.Salary;