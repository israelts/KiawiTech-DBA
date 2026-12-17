
USE ConstraintDemoDB;
GO

-- 1. Primary Key
ALTER TABLE dbo.TraineeDemo
ADD CONSTRAINT PK_TraineeDemo
PRIMARY KEY (TraineeID);
GO

-- 2. Unique constraint
ALTER TABLE dbo.TraineeDemo
ADD CONSTRAINT UQ_TraineeDemo_Email
UNIQUE (Email);
GO

-- 3. Default constraint
ALTER TABLE dbo.TraineeDemo
ADD CONSTRAINT DF_TraineeDemo_RegistrationDate
DEFAULT (CONVERT(date, GETDATE()))
FOR RegistrationDate;
GO

-- 4. Foreign Key
ALTER TABLE dbo.TraineeDemo
ADD CONSTRAINT FK_TraineeDemo_Department
FOREIGN KEY (DepartmentID)
REFERENCES dbo.Department(DepartmentID);
GO
