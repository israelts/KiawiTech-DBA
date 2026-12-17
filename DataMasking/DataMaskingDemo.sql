-- Step 1: Create the demonstration database

CREATE DATABASE KiawiTech_DDM_Demo;
GO

USE KiawiTech_DDM_Demo;
GO

-- Step 2: Create a table with masked columns

CREATE TABLE EmployeeDemo
(
    EmployeeID INT PRIMARY KEY,
    FullName VARCHAR(100),
    Email VARCHAR(100)
        MASKED WITH (FUNCTION = 'email()'),
    PhoneNumber VARCHAR(20)
        MASKED WITH (FUNCTION = 'default()')
);
GO

-- Step 3: Insert sample records

INSERT INTO EmployeeDemo
    (EmployeeID, FullName, Email, PhoneNumber)
VALUES
    (1, 'John Smith', 'john@gmail.com', '0733414139'),
    (2, 'Mary Jones', 'mary@gmail.com', '0821234567'),
    (3, 'Peter Brown', 'peter@gmail.com', '0765551234');
GO

-- Step 4: Create a user with limited access

CREATE USER TraineeViewer WITHOUT LOGIN;
GO

GRANT SELECT ON dbo.EmployeeDemo TO TraineeViewer;
GO

-- Step 5: View the original information as an administrator

SELECT * FROM dbo.EmployeeDemo;
GO

-- Step 6: View the masked information as a trainee 

EXECUTE AS USER = 'TraineeViewer';
GO

SELECT *
FROM dbo.EmployeeDemo;
GO

REVERT;
GO
--  Partialy mask FullName

USE KiawiTech_DDM_Demo;
GO

ALTER TABLE dbo.EmployeeDemo
ALTER COLUMN FullName
ADD MASKED WITH (FUNCTION = 'partial(1,"XXXX",1)');
GO