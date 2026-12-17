
--Create Statictics
CREATE STATISTICS Stats_Customer_Age
ON Customers (Age);

--Check all Statictics on a table
EXEC sp_helpstats
    'Customers',
    'ALL';

	--The 3 main components of statistics
DBCC SHOW_STATISTICS
('Customers', 'Stats_Customer_Age')
WITH HISTOGRAM

--Details of statictics
SELECT sp.stats_id, 
       name, 
       filter_definition, 
       last_updated, 
       rows, 
       rows_sampled, 
       steps, 
       unfiltered_rows, 
       modification_counter
FROM sys.stats AS stat
     CROSS APPLY sys.dm_db_stats_properties(stat.object_id, stat.stats_id) AS sp
WHERE stat.object_id = OBJECT_ID('Customers');


--Insert 500 records on Customers Table in BackupDB
USE BackupDB;
GO

;WITH CustomerData AS
(
    SELECT TOP (500)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS RowNum
    FROM sys.all_objects a
    CROSS JOIN sys.all_objects b
)
INSERT INTO Customers
(
    FirstName,
    LastName,
    Age,
    Gender,
    Country
)
SELECT
    CASE (RowNum % 10)
        WHEN 0 THEN 'John'
        WHEN 1 THEN 'Mary'
        WHEN 2 THEN 'Peter'
        WHEN 3 THEN 'James'
        WHEN 4 THEN 'Sarah'
        WHEN 5 THEN 'David'
        WHEN 6 THEN 'Grace'
        WHEN 7 THEN 'Michael'
        WHEN 8 THEN 'Linda'
        ELSE 'Robert'
    END,

    CASE (RowNum % 10)
        WHEN 0 THEN 'Smith'
        WHEN 1 THEN 'Johnson'
        WHEN 2 THEN 'Brown'
        WHEN 3 THEN 'Williams'
        WHEN 4 THEN 'Jones'
        WHEN 5 THEN 'Miller'
        WHEN 6 THEN 'Davis'
        WHEN 7 THEN 'Wilson'
        WHEN 8 THEN 'Taylor'
        ELSE 'Anderson'
    END,

    18 + (RowNum % 53),

    CASE
        WHEN RowNum % 2 = 0 THEN 'M'
        ELSE 'F'
    END,

    CASE (RowNum % 10)
        WHEN 0 THEN 'Germany'
        WHEN 1 THEN 'USA'
        WHEN 2 THEN 'UK'
        WHEN 3 THEN 'Canada'
        WHEN 4 THEN 'Cameroon'
        WHEN 5 THEN 'France'
        WHEN 6 THEN 'Italy'
        WHEN 7 THEN 'Nigeria'
        WHEN 8 THEN 'Spain'
        ELSE 'Australia'
    END
FROM CustomerData;
GO


--Verify the inserted records

SELECT COUNT(*) AS TotalCustomers
FROM Customers;


--Or select few records
SELECT TOP 20 *
FROM Customers
ORDER BY CustomerID;

EXEC sp_helpstats 'Customers', 'ALL';


---updating all statistics in a database
exec sp_updatestats;  


--Update statistics for the entire table:
UPDATE STATISTICS Customers;


--Update statistics with a full scan: ---costs time and resources but will ensure that statistics are accurate.
UPDATE STATISTICS Customers WITH FULLSCAN;
GO


UPDATE STATISTICS Customers WITH SAMPLE 50 PERCENT --Will only use half the rows and extrapolate the rest, meaning the updating will be faster, but the statistics may not be accurate.




--Inspect statistics information
DBCC SHOW_STATISTICS
(
    'Customers',
    'Stats_Customer_Age'
);



--Check how many rows have changed
SELECT
    OBJECT_NAME(s.object_id) AS TableName,
    s.name AS StatisticsName,
    sp.last_updated,
    sp.rows AS TotalRows,
    sp.rows_sampled,
    sp.modification_counter AS ModifiedRows
FROM sys.stats s
CROSS APPLY
    sys.dm_db_stats_properties(s.object_id, s.stats_id) sp
WHERE s.object_id = OBJECT_ID('dbo.Customers');

--EXECUTION PLAN
--Ctrl + M or include Actual Execution Plan in ssms

SELECT
    Country,
    COUNT(*) AS TotalCustomers,
    AVG(Age) AS AverageAge
FROM dbo.Customers
GROUP BY Country
HAVING COUNT(*) > 10
ORDER BY TotalCustomers DESC;
GO

--Explanation: What are we asking SQL Server to do?
--1. Read the Customers table.
--2. Group customers according to their country.
--4. Calculate the average age for each country.
--5. Display only countries with more than 10 customers.
--6. Sort the results from the highest customer count to the lowest.


--Create an Index
CREATE NONCLUSTERED INDEX IX_Customers_Country
ON dbo.Customers(Country);
GO


-- Query 1: Index Scan
SELECT
    Country
FROM dbo.Customers;
GO

--Versus

-- Query 2: Index Seek
SELECT
    Country
FROM dbo.Customers
WHERE Country = 'Germany';
GO


--Other Important scripts for Statistics

--List statistics on a table
SELECT
    s.name AS StatisticsName,
    OBJECT_NAME(s.object_id) AS TableName,
    s.auto_created,
    s.user_created,
    s.has_filter
FROM sys.stats s
WHERE s.object_id = OBJECT_ID('dbo.Customers');




--Check when statistics were last updated
SELECT
    OBJECT_NAME(s.object_id) AS TableName,
    s.name AS StatisticsName,
    STATS_DATE(s.object_id, s.stats_id)
        AS LastUpdated
FROM sys.stats s
WHERE s.object_id = OBJECT_ID('dbo.Customers');

