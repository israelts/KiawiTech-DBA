USE ConstraintDemoDB;
GO

-- Test 1: PRIMARY KEY violation
INSERT INTO dbo.TraineeDemo
(TraineeID, FullName, Email, Course, RegistrationDate, DepartmentID)
VALUES
(1, 'Duplicate Person', 'duplicate1@example.com', 'SQL DBA', '2026-01-10 00:00:00.000', 1);
GO
