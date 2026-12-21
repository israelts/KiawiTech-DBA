/*==============================================================
  Batch 21 - 2nd Subgroup Project
  PART ONE - DATABASE DESIGN : Kids Hospital
  Run on the PROD instance.  Adjust the file paths in Step 1 to
  match your own PROD data and log folders.
==============================================================*/

-------------------------------------------------------------
-- STEP 1: Create the database (best practice: separate data
--         and log files, sensible size/growth, FULL recovery)
-------------------------------------------------------------
USE master;
GO

IF DB_ID('KidsHospitalDB') IS NOT NULL
BEGIN
    ALTER DATABASE KidsHospitalDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE KidsHospitalDB;
END
GO

CREATE DATABASE KidsHospitalDB
ON PRIMARY
(   NAME       = N'KidsHospitalDB_Data',
    FILENAME   = N'D:\MSSQL\PRODDATA\KidsHospitalDB_Data.mdf',
    SIZE       = 100MB,
    FILEGROWTH = 50MB )
LOG ON
(   NAME       = N'KidsHospitalDB_Log',
    FILENAME   = N'L:\MSSQL\PRODLOG\KidsHospitalDB_Log.ldf',
    SIZE       = 50MB,
    FILEGROWTH = 25MB );
GO

ALTER DATABASE KidsHospitalDB SET RECOVERY FULL;
GO

-------------------------------------------------------------
-- STEP 2: Patient table
--  i)   NOT NULL on every column + CHECK against empty strings
--  ii)  Gender = CHAR(1)  (only the first character is allowed)
--  iii) CHECK Age <= 9
--  iv)  PatientID INT IDENTITY(100,100) PRIMARY KEY
-------------------------------------------------------------
USE KidsHospitalDB;
GO

CREATE TABLE dbo.Patient
(
    PatientID  INT          IDENTITY(100,100) NOT NULL,
    LastName   VARCHAR(50)  NOT NULL,
    FirstName  VARCHAR(50)  NOT NULL,
    Age        TINYINT      NOT NULL,
    Gender     CHAR(1)      NOT NULL,
    Country    VARCHAR(60)  NOT NULL,

    CONSTRAINT PK_Patient            PRIMARY KEY (PatientID),
    CONSTRAINT UQ_Patient_ID_Country UNIQUE (PatientID, Country),   -- supports the Pharmacy foreign key
    CONSTRAINT CK_Patient_Age        CHECK (Age BETWEEN 0 AND 9),
    CONSTRAINT CK_Patient_Gender     CHECK (Gender IN ('M','F')),
    CONSTRAINT CK_Patient_LastName   CHECK (LEN(LTRIM(RTRIM(LastName)))  > 0),  -- blocks '' and '   '
    CONSTRAINT CK_Patient_FirstName  CHECK (LEN(LTRIM(RTRIM(FirstName))) > 0),
    CONSTRAINT CK_Patient_Country    CHECK (LEN(LTRIM(RTRIM(Country)))   > 0)
);
GO

-------------------------------------------------------------
-- STEP 3: Pharmacy table
--  i)   NOT NULL on every column
--  v)   Foreign key to Patient  -> only registered patients buy
--  vi)  Country must be 'Nigeria' (CHECK) and, through the
--       composite FK (PatientID, Country), must match the
--       patient's own country
--  vii) DateandTime defaults to the current date/time
-------------------------------------------------------------
CREATE TABLE dbo.Pharmacy
(
    PatientID       INT           NOT NULL,
    Country         VARCHAR(60)   NOT NULL,
    MedicineBought  VARCHAR(100)  NOT NULL,
    DateandTime     DATETIME2(0)  NOT NULL
        CONSTRAINT DF_Pharmacy_DateandTime DEFAULT (SYSDATETIME()),

    CONSTRAINT FK_Pharmacy_Patient
        FOREIGN KEY (PatientID, Country)
        REFERENCES dbo.Patient (PatientID, Country),
    CONSTRAINT CK_Pharmacy_Country  CHECK (Country = 'Nigeria'),
    CONSTRAINT CK_Pharmacy_Medicine CHECK (LEN(LTRIM(RTRIM(MedicineBought))) > 0)
);
GO

-------------------------------------------------------------
-- STEP 4: Insert 10 records into Patient
-------------------------------------------------------------
INSERT INTO dbo.Patient (LastName, FirstName, Age, Gender, Country) VALUES
('Okafor',   'Chinedu', 5, 'M', 'Nigeria'),       -- 100
('Adeyemi',  'Tolu',    7, 'F', 'Nigeria'),       -- 200
('Mensah',   'Kofi',    4, 'M', 'Ghana'),         -- 300
('Bello',    'Aisha',   9, 'F', 'Nigeria'),       -- 400
('Otieno',   'Brian',   3, 'M', 'Kenya'),         -- 500
('Eze',      'Ngozi',   6, 'F', 'Nigeria'),       -- 600
('Naidoo',   'Aryan',   8, 'M', 'South Africa'),  -- 700
('Ibrahim',  'Musa',    2, 'M', 'Nigeria'),       -- 800
('Johnson',  'Emily',   5, 'F', 'USA'),           -- 900
('Nwosu',    'Amara',   1, 'F', 'Nigeria');       -- 1000
GO

-------------------------------------------------------------
-- STEP 5: Insert 5 records into Pharmacy
--         (DateandTime is NOT supplied - the default fills it)
-------------------------------------------------------------
INSERT INTO dbo.Pharmacy (PatientID, Country, MedicineBought) VALUES
(100, 'Nigeria', 'Paracetamol Syrup'),
(200, 'Nigeria', 'Amoxicillin Suspension'),
(400, 'Nigeria', 'Vitamin C Drops'),
(600, 'Nigeria', 'Oral Rehydration Salts'),
(800, 'Nigeria', 'Ibuprofen Syrup');
GO

-------------------------------------------------------------
-- STEP 6: JOIN - ONLY patients who actually bought medicine
-------------------------------------------------------------
SELECT  p.PatientID, p.LastName, p.FirstName, p.Age, p.Gender,
        p.Country, ph.MedicineBought, ph.DateandTime
FROM    dbo.Patient  AS p
INNER JOIN dbo.Pharmacy AS ph
        ON ph.PatientID = p.PatientID
ORDER BY p.PatientID;
GO

/*==============================================================
  PROOF OF DATA INTEGRITY  (each statement below MUST FAIL)
  Run them one at a time and screenshot the error messages.
==============================================================*/
-- T1: NULL value (rule i)
INSERT INTO dbo.Patient (LastName, FirstName, Age, Gender, Country)
VALUES ('Test', NULL, 5, 'M', 'Nigeria');

-- T2: blank / empty string (rule i)
INSERT INTO dbo.Patient (LastName, FirstName, Age, Gender, Country)
VALUES ('', 'Ada', 5, 'F', 'Nigeria');

-- T3: full word in Gender -> truncation error (rule ii)
INSERT INTO dbo.Patient (LastName, FirstName, Age, Gender, Country)
VALUES ('Test', 'Ada', 5, 'Female', 'Nigeria');

-- T4: patient older than 9 (rule iii)
INSERT INTO dbo.Patient (LastName, FirstName, Age, Gender, Country)
VALUES ('Test', 'Ada', 12, 'F', 'Nigeria');

-- T5: patient not registered at Kids Hospital (rule v)
INSERT INTO dbo.Pharmacy (PatientID, Country, MedicineBought)
VALUES (999, 'Nigeria', 'Paracetamol Syrup');

-- T6: non-Nigerian pharmacy sale (rule vi)
INSERT INTO dbo.Pharmacy (PatientID, Country, MedicineBought)
VALUES (300, 'Ghana', 'Paracetamol Syrup');

-- T7: manual date entry is not needed - proof the default works
SELECT PatientID, MedicineBought, DateandTime FROM dbo.Pharmacy;
