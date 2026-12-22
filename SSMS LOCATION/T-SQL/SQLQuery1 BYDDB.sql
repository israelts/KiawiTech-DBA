-- Creat database 
CREATE DATABASE BYDDB;
GO

USE BYDDB;
GO

-- Create tables

CREATE TABLE DEPARTMENTS
(  
	DepartmentID INT PRIMARY KEY IDENTITY(1,1),
    DepartmentName VARCHAR(100) NOT NULL UNIQUE,
    Location VARCHAR(100) DEFAULT 'Johannesburg'
)
