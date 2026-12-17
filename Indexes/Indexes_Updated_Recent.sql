--Indexes in SQL Server

CREATE DATABASE IndexTrainingDB;
GO

USE IndexTrainingDB;
GO

CREATE TABLE Employees
(
    EmployeeID INT NOT NULL,
    FirstName VARCHAR(50),
    LastName VARCHAR(50),
    Department VARCHAR(50),
    Salary DECIMAL(10,2)
);
GO

--Populating the tables

USE IndexTrainingDB;
GO

INSERT INTO Employees
    (EmployeeID, FirstName, LastName, Department, Salary)
VALUES
(1, 'John', 'Smith', 'IT', 75000.00),
(2, 'Mary', 'Johnson', 'HR', 65000.00),
(3, 'David', 'Brown', 'Finance', 82000.00),
(4, 'Sarah', 'Williams', 'IT', 90000.00),
(5, 'Michael', 'Jones', 'Marketing', 58000.00),
(6, 'Linda', 'Davis', 'HR', 62000.00),
(7, 'James', 'Miller', 'Finance', 78000.00),
(8, 'Patricia', 'Wilson', 'IT', 85000.00),
(9, 'Robert', 'Moore', 'Sales', 55000.00),
(10, 'Jennifer', 'Taylor', 'Marketing', 60000.00),
(11, 'William', 'Anderson', 'IT', 95000.00),
(12, 'Elizabeth', 'Thomas', 'HR', 68000.00),
(13, 'Richard', 'Jackson', 'Finance', 88000.00),
(14, 'Susan', 'White', 'Sales', 57000.00),
(15, 'Joseph', 'Harris', 'IT', 92000.00),
(16, 'Jessica', 'Martin', 'Marketing', 63000.00),
(17, 'Thomas', 'Thompson', 'Finance', 81000.00),
(18, 'Karen', 'Garcia', 'HR', 67000.00),
(19, 'Charles', 'Martinez', 'Sales', 59000.00),
(20, 'Nancy', 'Robinson', 'IT', 98000.00);
GO

-- Verify the inserted records
SELECT COUNT(*) AS TotalEmployees
FROM Employees;
GO
---Heap table: Scanning from a table without an index
SELECT *
FROM Employees;
GO

---Demonstrating a clustered index:

CREATE CLUSTERED INDEX CIX_EmployeeID
ON Employees(EmployeeID);
GO

SELECT *
FROM Employees
WHERE EmployeeID = 10;
GO

--Creating non clustered index

CREATE NONCLUSTERED INDEX IX_Department
ON Employees(Department);
GO

SELECT EmployeeID, FirstName, Department
FROM Employees
WHERE Department = 'IT';
GO

--Create a Non-Clustered Index on Salary

CREATE NONCLUSTERED INDEX IX_Salary
ON Employees(Salary);
GO

SELECT EmployeeID, FirstName, LastName, Salary
FROM Employees
WHERE Salary > 80000;
GO

--A unique index: ensures that duplicate combinations of index key values cannot be inserted.
CREATE UNIQUE NONCLUSTERED INDEX
IX_EmployeeID_Unique
ON Employees(EmployeeID);

--Composite Index contains two or more columns.
CREATE NONCLUSTERED INDEX IX_Department_Salary
ON Employees(Department, Salary);

SELECT *
FROM Employees
WHERE Department = 'IT'
AND Salary > 50000;


--Index Fragmentation
/*Index fragmentation describes inefficient organization of index pages.

Two important concepts are:
- Logical fragmentation: Leaf pages are not in the same logical order as their physical page sequence.
- Low page density: Pages contain significant unused space, potentially increasing the number of pages SQL Server must read.*/

--A traditional teaching guideline is to consider reorganizing at 5–30% fragmentation and rebuilding above 30%. However, these are not universal SQL Server recommendations. Actual maintenance should consider page count, page density, workload, query performance, and maintenance cost.

--How to Check Index Fragmentation
SELECT
    OBJECT_NAME(ips.object_id) AS TableName,
    i.name AS IndexName,
    ips.index_type_desc,
    ips.avg_fragmentation_in_percent,
    ips.avg_page_space_used_in_percent,
    ips.page_count
FROM sys.dm_db_index_physical_stats
(
    DB_ID(),
    NULL,
    NULL,
    NULL,
    'SAMPLED'
) AS ips
JOIN sys.indexes AS i
    ON ips.object_id = i.object_id
    AND ips.index_id = i.index_id
WHERE ips.index_id > 0
ORDER BY ips.avg_fragmentation_in_percent DESC;


--Index reorganize
ALTER INDEX IX_LastName
ON Employees
REORGANIZE;

--Index rebuild
ALTER INDEX IX_LastName
ON Employees
REBUILD;


--How to Find Unused Indexes
SELECT
    OBJECT_NAME(i.object_id) AS TableName,
    i.name AS IndexName,
    ISNULL(s.user_seeks, 0) AS UserSeeks,
    ISNULL(s.user_scans, 0) AS UserScans,
    ISNULL(s.user_lookups, 0) AS UserLookups,
    ISNULL(s.user_updates, 0) AS UserUpdates
FROM sys.indexes AS i
LEFT JOIN sys.dm_db_index_usage_stats AS s
    ON i.object_id = s.object_id
    AND i.index_id = s.index_id
    AND s.database_id = DB_ID()
WHERE i.type_desc = 'NONCLUSTERED'
AND i.object_id > 0;



---Create a large table
USE IndexTrainingDB;
GO

CREATE TABLE Sales
(
    SaleID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT,
    SaleDate DATE,
    Amount DECIMAL(10,2)
);
GO


---Inserting 100,000 records
;WITH Numbers AS
(
    SELECT TOP (100000)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.all_objects a
    CROSS JOIN sys.all_objects b
)
INSERT INTO Sales (CustomerID, SaleDate, Amount)
SELECT
    (n % 1000) + 1,
    DATEADD(DAY, -(n % 365), '2026-01-01'),
    (n % 10000) * 1.0
FROM Numbers;
GO


--Measure performance before indexing
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT *
FROM Sales
WHERE CustomerID = 500;


--Create an index
CREATE NONCLUSTERED INDEX IX_CustomerID
ON Sales(CustomerID);

--Execute same query
SELECT *
FROM Sales
WHERE CustomerID = 500;

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

--Compare the logical reads, CPU time, elapsed time, and actual execution plans. Results can vary because of caching and optimizer decisions.

