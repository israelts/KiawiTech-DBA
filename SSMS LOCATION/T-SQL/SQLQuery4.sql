-- Constrain
USE SchoolDB
GO

-- Create tables 
CREATE TABLE Teacher
(
	TeachID INT PRIMARY KEY,
	tFistName VARCHAR (50) NOT NULL,
	tLastName VARCHAR (50) NOT NULL,
);

CREATE TABLE Student
(
	StudID INT PRIMARY KEY,
	sFirstName VARCHAR (50) NOT NULL,
	sLastName VARCHAR (50) NOT NULL,
	TeachID INT,
	CONSTRAINT FK_Student_Teacher FOREIGN KEY (TeachID)
	REFERENCES Teacher (TeachID)

);

CREATE TABLE Subject
(
	SubName VARCHAR (50),
	TeachID INT,
	StudID INT,

	CONSTRAINT FK_Subject_Teacher FOREIGN KEY (TeachID)
	REFERENCES Teacher (TeachID),
	CONSTRAINT FK_Subject_Student FOREIGN KEY (StudID)
	REFERENCES Student (StudID)

);

CREATE TABLE Class
(	
	ClassName CHAR(10) PRIMARY KEY,
	StudID INT,
	CONSTRAINT FK_Class_Student FOREIGN KEY (StudID)
	REFERENCES Student (StudID)
);

CREATE TABLE Address
(
	AddNo BIGINT PRIMARY KEY,
	City VARCHAR (50) NOT NULL,
	Quarter VARCHAR(50) NOT NULL,
	StrNo VARCHAR(60) NOT NULL,
	StudID INT,
	CONSTRAINT FK_Address_Student FOREIGN KEY (StudID)
	REFERENCES Student (StudID)
);