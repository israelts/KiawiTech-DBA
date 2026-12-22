-- Constraints on SQL Server 

USE ChurchDB
GO

-- Create table 
CREATE TABLE Member
(
	MemberID INT IDENTITY (1,1) PRIMARY KEY,
	FirstName VARCHAR (50) NOT NULL,
	LastName VARCHAR (50) NOT NULL,
	PhoneNumber BIGINT NOT NULL UNIQUE,
	Age INT CHECK (Age >= 18),
	Gender CHAR (6) CHECK (Gender IN ('Male', 'Female')),
	MemberStatus CHAR (10) DEFAULT 'Active',
	DateJoined DATE DEFAULT GETDATE ()
)
SELECT * FROM Member