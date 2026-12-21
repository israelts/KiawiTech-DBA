/*==============================================================
  Batch 21 - 2nd Subgroup Project
  PART FOUR - TABLE PARTITIONING AND DATABASE SNAPSHOT
  Run everything on the DEV instance.
  Sections:  A  Q7   New database, filegroups, partition function/scheme, new table
             B  Q8   Partition an EXISTING table that already has data
             C  Q12  Database snapshot of AdventureWorks2022
  Adjust the folder paths to match your own server.
==============================================================*/

/*##############################################################
  SECTION A - Q7  HORIZONTAL PARTITIONING ON A NEW TABLE
##############################################################*/
USE master;
GO

IF DB_ID('PartitionDemoDB') IS NOT NULL
BEGIN
    ALTER DATABASE PartitionDemoDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE PartitionDemoDB;
END
GO

-- Steps 1-3: database with FOUR extra filegroups, one file each
CREATE DATABASE PartitionDemoDB
ON PRIMARY
 ( NAME = N'PartDemo_Primary', FILENAME = N'D:\MSSQL\DEVDATA\PartDemo_Primary.mdf', SIZE = 50MB, FILEGROWTH = 25MB ),
FILEGROUP FG_Pre2025
 ( NAME = N'PartDemo_Pre2025', FILENAME = N'D:\MSSQL\DEVDATA\PartDemo_Pre2025.ndf', SIZE = 20MB, FILEGROWTH = 10MB ),
FILEGROUP FG_2025
 ( NAME = N'PartDemo_2025',    FILENAME = N'D:\MSSQL\DEVDATA\PartDemo_2025.ndf',    SIZE = 20MB, FILEGROWTH = 10MB ),
FILEGROUP FG_2026
 ( NAME = N'PartDemo_2026',    FILENAME = N'D:\MSSQL\DEVDATA\PartDemo_2026.ndf',    SIZE = 20MB, FILEGROWTH = 10MB ),
FILEGROUP FG_2027Plus
 ( NAME = N'PartDemo_2027Plus',FILENAME = N'D:\MSSQL\DEVDATA\PartDemo_2027Plus.ndf',SIZE = 20MB, FILEGROWTH = 10MB )
LOG ON
 ( NAME = N'PartDemo_Log', FILENAME = N'L:\MSSQL\DEVLOG\PartDemo_Log.ldf', SIZE = 20MB, FILEGROWTH = 10MB );
GO

USE PartitionDemoDB;
GO

-- Step 4: partition FUNCTION (the boundaries). RANGE RIGHT: the boundary value
--         belongs to the partition on its right, so 2026-01-01 starts the 2026 partition.
CREATE PARTITION FUNCTION pf_OrderDate (DATE)
AS RANGE RIGHT FOR VALUES ('2025-01-01', '2026-01-01', '2027-01-01');
GO

-- Step 5: partition SCHEME (maps each partition to a filegroup).
--         4 partitions need 4 filegroups: < 2025 | 2025 | 2026 | >= 2027
CREATE PARTITION SCHEME ps_OrderDate
AS PARTITION pf_OrderDate
TO (FG_Pre2025, FG_2025, FG_2026, FG_2027Plus);
GO

-- Step 6: create the TABLE on the scheme.
--         The partition column (OrderDate) must be part of the clustered key.
CREATE TABLE dbo.Orders
(   OrderID      INT IDENTITY(1,1) NOT NULL,
    OrderDate    DATE          NOT NULL,
    CustomerName VARCHAR(50)   NOT NULL,
    Amount       DECIMAL(10,2) NOT NULL,
    CONSTRAINT PK_Orders PRIMARY KEY CLUSTERED (OrderDate, OrderID)
) ON ps_OrderDate (OrderDate);
GO

-- Insert the records
INSERT dbo.Orders (OrderDate, CustomerName, Amount) VALUES
('2024-03-15','Ada Obi',120.00),   ('2024-11-02','Ben Moyo',75.50),
('2025-01-20','Cathy Dube',210.00),('2025-06-09','Dan Eze',64.25),   ('2025-12-31','Eve Naidoo',99.99),
('2026-02-14','Femi Ade',310.00),  ('2026-07-04','Grace Kim',45.00), ('2026-09-30','Hassan Ali',150.75),
('2027-01-01','Ivy Chen',88.80),   ('2027-05-18','Jide Bello',199.00);
GO

-- SHOW 1: which partition did each row land in?   Expected 2 / 3 / 3 / 2
SELECT  $PARTITION.pf_OrderDate(OrderDate) AS PartitionNo,
        COUNT(*)       AS NumRows,
        MIN(OrderDate) AS FirstDate,
        MAX(OrderDate) AS LastDate
FROM    dbo.Orders
GROUP BY $PARTITION.pf_OrderDate(OrderDate)
ORDER BY PartitionNo;
GO

-- SHOW 2: partition -> filegroup -> number of rows
SELECT  p.partition_number, fg.name AS FileGroupName, p.rows AS NumRows
FROM    sys.partitions AS p
JOIN    sys.indexes AS i              ON i.object_id = p.object_id AND i.index_id = p.index_id
JOIN    sys.partition_schemes AS sch  ON sch.data_space_id = i.data_space_id
JOIN    sys.destination_data_spaces AS dds ON dds.partition_scheme_id = sch.data_space_id
                                          AND dds.destination_id = p.partition_number
JOIN    sys.filegroups AS fg          ON fg.data_space_id = dds.data_space_id
WHERE   p.object_id = OBJECT_ID('dbo.Orders') AND p.index_id = 1
ORDER BY p.partition_number;
GO

-- SHOW 3: partition elimination. Turn on "Include Actual Execution Plan" (Ctrl+M)
--         and run: only ONE partition is read (see Actual Partition Count = 1 in the plan).
SELECT * FROM dbo.Orders
WHERE  OrderDate >= '2026-01-01' AND OrderDate < '2027-01-01';
GO

-- BONUS (maintenance): add a new partition for 2028 (sliding window)
-- ALTER PARTITION SCHEME ps_OrderDate NEXT USED FG_2027Plus;
-- ALTER PARTITION FUNCTION pf_OrderDate() SPLIT RANGE ('2028-01-01');

/*##############################################################
  SECTION B - Q8  PARTITION AN EXISTING TABLE THAT ALREADY HAS DATA
  Run after Section A (it reuses pf_OrderDate and ps_OrderDate)
##############################################################*/

USE PartitionDemoDB;
GO

-- The "company's existing table": 3,000 rows, NOT partitioned, stored on PRIMARY
IF OBJECT_ID('dbo.SalesHistory') IS NOT NULL DROP TABLE dbo.SalesHistory;
CREATE TABLE dbo.SalesHistory
(   SalesID  INT IDENTITY(1,1) NOT NULL,
    SaleDate DATE          NOT NULL,
    Product  VARCHAR(40)   NOT NULL,
    Amount   DECIMAL(10,2) NOT NULL,
    CONSTRAINT PK_SalesHistory PRIMARY KEY CLUSTERED (SalesID)
) ON [PRIMARY];
GO

INSERT dbo.SalesHistory (SaleDate, Product, Amount)
SELECT TOP (3000)
       DATEADD(DAY, (n - 1) % 1200, '2024-01-01'),
       'Product ' + CAST((n % 20) + 1 AS VARCHAR(5)),
       CAST((n % 500) + 10 AS DECIMAL(10,2))
FROM  (SELECT ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
       FROM sys.all_objects AS a CROSS JOIN sys.all_objects AS b) AS t;
GO

-- BEFORE: everything lives in one place (one partition, PRIMARY filegroup)
SELECT p.partition_number, p.rows AS NumRows
FROM   sys.partitions AS p
WHERE  p.object_id = OBJECT_ID('dbo.SalesHistory') AND p.index_id = 1;
GO

-- Steps 1-5 already exist (filegroups, function, scheme from Section A).
-- Step 6: rebuild the table's clustered index ON THE SCHEME.
--         The partition column must be in the clustered key, so the key changes:
ALTER TABLE dbo.SalesHistory DROP CONSTRAINT PK_SalesHistory;
GO

ALTER TABLE dbo.SalesHistory
    ADD CONSTRAINT PK_SalesHistory
    PRIMARY KEY CLUSTERED (SaleDate, SalesID)
    ON ps_OrderDate (SaleDate);
GO

-- AFTER: SQL Server moved the rows into the 4 partitions by itself
SELECT  $PARTITION.pf_OrderDate(SaleDate) AS PartitionNo,
        COUNT(*)      AS NumRows,
        MIN(SaleDate) AS FirstDate,
        MAX(SaleDate) AS LastDate
FROM    dbo.SalesHistory
GROUP BY $PARTITION.pf_OrderDate(SaleDate)
ORDER BY PartitionNo;
GO

/*##############################################################
  SECTION C - Q12  DATABASE SNAPSHOT  (AdventureWorks2022 on DEV)
##############################################################*/

USE master;
GO

-- 1. Find the logical name of EVERY data file (a snapshot needs one entry per data file; no log)
SELECT name, physical_name
FROM   sys.master_files
WHERE  database_id = DB_ID('AdventureWorks2022') AND type_desc = 'ROWS';
GO

-- 2. Create the snapshot
IF DB_ID('AdventureWorks2022_Snap') IS NOT NULL DROP DATABASE AdventureWorks2022_Snap;
GO

CREATE DATABASE AdventureWorks2022_Snap
ON ( NAME = N'AdventureWorks2022',                      -- logical name from step 1
     FILENAME = N'D:\MSSQL\DEVDATA\AW2022_Snap.ss' )      -- sparse file
AS SNAPSHOT OF AdventureWorks2022;
GO

-- 3. It appears under Databases > Database Snapshots, and here:
SELECT name, source_database_id, create_date
FROM   sys.databases
WHERE  source_database_id IS NOT NULL;
GO

-- 4. Change the SOURCE, then compare
UPDATE AdventureWorks2022.HumanResources.Department
SET    Name = N'Renamed Department'
WHERE  DepartmentID = 1;
GO

SELECT 'Source'   AS WhichDB, Name FROM AdventureWorks2022.HumanResources.Department      WHERE DepartmentID = 1;  -- new value
SELECT 'Snapshot' AS WhichDB, Name FROM AdventureWorks2022_Snap.HumanResources.Department WHERE DepartmentID = 1;  -- ORIGINAL value
GO

-- 5. The snapshot file is sparse: it only holds pages that changed
SELECT DB_NAME(database_id) AS DatabaseName, file_id,
       size_on_disk_bytes / 1024 AS SizeOnDiskKB
FROM   sys.dm_io_virtual_file_stats(DB_ID('AdventureWorks2022_Snap'), NULL);
GO

-- OPTIONAL 6: revert the source to the snapshot (undoes the UPDATE).
--   Works only when this is the ONLY snapshot of the source. Everything changed
--   since the snapshot is lost, and the log chain breaks: take a full backup afterwards.
-- USE master;
-- RESTORE DATABASE AdventureWorks2022 FROM DATABASE_SNAPSHOT = 'AdventureWorks2022_Snap';

-- CLEAN UP when finished
-- DROP DATABASE AdventureWorks2022_Snap;
