
USE ConstraintDemoDB;
GO

-- Test 1: PRIMARY KEY violation
INSERT INTO dbo.TraineeDemo
(TraineeID, FullName, Email, Course, RegistrationDate, DepartmentID)
VALUES
(1, 'Duplicate Person', 'duplicate1@example.com', 'SQL DBA', '2026-01-10 00:00:00.000', 1);
GO

-- Test 2: UNIQUE violation
INSERT INTO dbo.TraineeDemo
(TraineeID, FullName, Email, Course, RegistrationDate, DepartmentID)
VALUES
(101, 'Another Person', 'john@example.com', 'SQL DBA', '2026-02-01 00:00:00.000', 1);
GO

-- Test 3: NOT NULL violation
INSERT INTO dbo.TraineeDemo
(TraineeID, FullName, Email, Course, RegistrationDate, DepartmentID)
VALUES
(102, NULL, 'nullname@example.com', 'SQL DBA', '2026-02-01', 1);
GO

-- Test 4: CHECK violation
INSERT INTO dbo.TraineeDemo
(TraineeID, FullName, Email, Course, RegistrationDate, DepartmentID)
VALUES
(103, 'Young Person', 'young@example.com', 'SQL DBA', '2026-02-01', 1);
GO

-- Test 5: FOREIGN KEY violation
INSERT INTO dbo.TraineeDemo
(TraineeID, FullName, Email, Course, RegistrationDate, DepartmentID)
VALUES
(104, 'Unknown Department', 'unknown@example.com', 'SQL DBA', '2026-02-01', 999);
GO

-- Test 6: DEFAULT demonstration
INSERT INTO dbo.TraineeDemo
(TraineeID, FullName, Email, Course, DepartmentID)
VALUES
(105, 'Default Date', 'default@example.com', 'SQL DBA', 1);
GO

SELECT * FROM dbo.TraineeDemo
WHERE TraineeID = 105;
