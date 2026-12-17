
/* ==========================================
   KIAWITECHIT ACADEMY
   QUESTION 19 - FOREIGN KEY DEMONSTRATION
   ========================================== */

-- STEP 1: Create database
USE master;
GO

IF DB_ID('RelationshipDemoDB') IS NULL
    CREATE DATABASE RelationshipDemoDB;
GO

USE RelationshipDemoDB;
GO

-- STEP 2: Remove old tables if they exist
IF OBJECT_ID('dbo.Trainee', 'U') IS NOT NULL
    DROP TABLE dbo.Trainee;
GO

IF OBJECT_ID('dbo.Department', 'U') IS NOT NULL
    DROP TABLE dbo.Department;
GO

-- STEP 3: Create the parent table
CREATE TABLE dbo.Department
(
    DepartmentID INT IDENTITY(100,100)
        CONSTRAINT PK_Department PRIMARY KEY,

    DepartmentName VARCHAR(80) NOT NULL
);
GO

-- STEP 4: Create the child table
CREATE TABLE dbo.Trainee
(
    TraineeID INT IDENTITY(1,1)
        CONSTRAINT PK_Trainee PRIMARY KEY,

    FullName VARCHAR(100) NOT NULL,

    Email VARCHAR(100) NOT NULL,

    DepartmentID INT NOT NULL,

    CONSTRAINT FK_Trainee_Department
        FOREIGN KEY (DepartmentID)
        REFERENCES dbo.Department(DepartmentID)
);
GO

-- STEP 5: Insert 20 departments
INSERT INTO dbo.Department (DepartmentName)
VALUES
('Database Administration'),
('Cybersecurity'),
('Software Development'),
('Networking'),
('Cloud Computing'),
('Data Analytics'),
('IT Support'),
('Systems Administration'),
('Web Development'),
('Mobile Development'),
('Data Engineering'),
('Artificial Intelligence'),
('Information Systems'),
('Quality Assurance'),
('IT Project Management'),
('Business Intelligence'),
('Computer Science'),
('DevOps'),
('Digital Forensics'),
('IT Governance');
GO

-- STEP 6: Insert 20 trainees
INSERT INTO dbo.Trainee
(FullName, Email, DepartmentID)
VALUES
('John Smith', 'john1@example.com', 100),
('Mary James', 'mary2@example.com', 200),
('Peter Brown', 'peter3@example.com', 300),
('Sarah White', 'sarah4@example.com', 400),
('David Green', 'david5@example.com', 500),
('Linda Jones', 'linda6@example.com', 600),
('Michael King', 'michael7@example.com', 700),
('Grace Adams', 'grace8@example.com', 800),
('Daniel Scott', 'daniel9@example.com', 900),
('Helen Young', 'helen10@example.com', 1000),
('Paul Martin', 'paul11@example.com', 1100),
('Alice Hall', 'alice12@example.com', 1200),
('Robert Allen', 'robert13@example.com', 1300),
('Janet Lewis', 'janet14@example.com', 1400),
('Kevin Walker', 'kevin15@example.com', 1500),
('Susan Wright', 'susan16@example.com', 1600),
('Brian Hill', 'brian17@example.com', 1700),
('Diana Green', 'diana18@example.com', 1800),
('George Baker', 'george19@example.com', 1900),
('Mary Clark', 'mary20@example.com', 2000);
GO

-- STEP 7: Verify the 20 records in each table
SELECT COUNT(*) AS TotalDepartments
FROM dbo.Department;

SELECT COUNT(*) AS TotalTrainees
FROM dbo.Trainee;
GO

-- STEP 8: Display the relationship
SELECT
    T.TraineeID,
    T.FullName,
    T.Email,
    D.DepartmentID,
    D.DepartmentName
FROM dbo.Trainee AS T
INNER JOIN dbo.Department AS D
    ON T.DepartmentID = D.DepartmentID
ORDER BY T.TraineeID;
GO






-- Demonstrate that the Foreign Key works
-- To prove that the Foreign Key protects the relationship, try inserting a trainee with a DepartmentID that does not exist.

INSERT INTO dbo.Trainee
(FullName, Email, DepartmentID)
VALUES
('Invalid Trainee', 'invalid@example.com', 9999);