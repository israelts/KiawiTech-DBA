
--Create a New Database and create a table before partitioning
Create Database Partition_Exist


--Create Table and ensure ✔ Clustered index exists, ✔ Date column exists ✔ Table NOT partitioned yet
Use Partition_Exist

DROP TABLE IF EXISTS dbo.Product;
GO

CREATE TABLE dbo.Product
(
    ProductID     int IDENTITY(1,1) NOT NULL,
    ProductName   varchar(100) NOT NULL,
    Category      varchar(50)  NOT NULL,
    Price         decimal(10,2) NOT NULL,
    ProductDate   date NOT NULL,
    CONSTRAINT PK_Product PRIMARY KEY CLUSTERED (ProductID)
);
GO

--Check to confirm if table is partitioned or not

IF EXISTS (
    SELECT 1
    FROM sys.indexes i
    JOIN sys.data_spaces ds ON i.data_space_id = ds.data_space_id
    WHERE i.object_id = OBJECT_ID('dbo.Product')
      AND i.index_id IN (0,1)
      AND ds.type_desc = 'PARTITION_SCHEME'
)
    PRINT 'Table is PARTITIONED';
ELSE
    PRINT 'Table is NOT partitioned';

SELECT * FROM Product;

--Insert Random data into the table
;WITH n AS
(
    SELECT TOP (50000)
           ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS rn
    FROM sys.objects a
    CROSS JOIN sys.objects b
)
INSERT INTO dbo.Product (ProductName, Category, Price, ProductDate)
SELECT
    CONCAT('Product-', rn),
    CASE rn % 5
        WHEN 0 THEN 'Electronics'
        WHEN 1 THEN 'Food'
        WHEN 2 THEN 'Clothing'
        WHEN 3 THEN 'Books'
        ELSE 'Household'
    END,
    CAST(10 + (rn % 500) * 0.75 AS decimal(10,2)),
    DATEADD(DAY, rn % 1095, '2023-01-01') -- spreads rows across 36 months
FROM n;
GO

--Confirm if data has been created
select * from [dbo].[Product]

--Now, we have our existing NON-Partitioned table.

--Let us create our partition on just 1 File (PRIMARY). So No other filegroups are needed here.

--Create partition function. We’ll partition monthly, using RANGE RIGHT and using Date Column as your Partition Column. We have here 36 partition boundaries values or conditions (P = n+1)----How many Partition Numbers should we be expecting?

CREATE PARTITION FUNCTION pf_ProductDate (date)
AS RANGE RIGHT FOR VALUES
(
    '2023-02-01','2023-03-01','2023-04-01','2023-05-01','2023-06-01',
    '2023-07-01','2023-08-01','2023-09-01','2023-10-01','2023-11-01','2023-12-01',
    '2024-01-01','2024-02-01','2024-03-01','2024-04-01','2024-05-01','2024-06-01',
    '2024-07-01','2024-08-01','2024-09-01','2024-10-01','2024-11-01','2024-12-01',
    '2025-01-01','2025-02-01','2025-03-01','2025-04-01','2025-05-01','2025-06-01',
    '2025-07-01','2025-08-01','2025-09-01','2025-10-01','2025-11-01','2025-12-01',
    '2026-01-01'
);
GO



--Create partition scheme. Let us create the PS on 1 filegroup: all on PRIMARY)
CREATE PARTITION SCHEME ps_ProductDate
AS PARTITION pf_ProductDate
ALL TO ([PRIMARY]);
GO


--Let`s check our filegroup.
SELECT 
    fg.data_space_id,
    fg.name AS FilegroupName,
    fg.type_desc AS FilegroupType,
    fg.is_default,
    fg.is_read_only
FROM sys.filegroups fg
ORDER BY fg.data_space_id;

--******--KEY STEP: Rebuild clustered index onto the partition scheme, Because: PK is clustered, PK is unique; but Partition column must be part of every unique index. So We recreate the clustered PK as: (ProductDate, ProductID)

ALTER TABLE dbo.Product DROP CONSTRAINT PK_Product;
GO

CREATE UNIQUE CLUSTERED INDEX CX_Product
ON dbo.Product (ProductDate, ProductID)
WITH (ONLINE = ON, SORT_IN_TEMPDB = ON)
ON ps_ProductDate(ProductDate);
GO

--✔ Our Product Table is now physically partitioned, ✔ Monthly partitions, ✔ and has a Proper unique clustering key

--Let us now validate if our partitioning worked by checking the Total ROWS per Partition (We have 37 partitions).

SELECT
    p.partition_number,
    SUM(p.rows) AS rows_in_partition
FROM sys.partitions p
WHERE p.object_id = OBJECT_ID('dbo.Product')
  AND p.index_id IN (0,1)
GROUP BY p.partition_number
ORDER BY p.partition_number;


--Verify data distribution for each partition/month
SELECT
    FORMAT(ProductDate,'yyyy-MM') AS Month,
    COUNT(*) AS RowsPerMonth
FROM dbo.Product
GROUP BY FORMAT(ProductDate,'yyyy-MM')
ORDER BY Month;


-- Partition elimination test. Only one partition will be accessed.
SET STATISTICS IO ON;

SELECT COUNT(*)
FROM dbo.Product
WHERE ProductDate >= '2024-02-24'
  AND ProductDate <  '2024-02-28';


SELECT * FROM Product;


--Let us demonstrate Partition SWITCH by Creating an archive table that supports SWITCH

Use [Partition_Exist]

CREATE TABLE dbo.Product_Archive
(
    ProductID     int NOT NULL,
    ProductName   varchar(100) NOT NULL,
    Category      varchar(50)  NOT NULL,
    Price         decimal(10,2) NOT NULL,
    ProductDate   date NOT NULL
)
ON ps_ProductDate(ProductDate); -- This time, create the Archive table on the Partition Scheme since there is no specific partition filegroups. With this, we can have all our archived data into 1 particular table if we want.
GO

-- For the table to match the source, let us create a clustered index on the archive table as well
CREATE UNIQUE CLUSTERED INDEX CX_Product_Archive
ON dbo.Product_Archive (ProductDate, ProductID)
ON ps_ProductDate(ProductDate);
GO

--2) Helper: get the partition number for a given month start. This makes SWITCH scripts deterministic/dynamic and NOT hard-coded.
DECLARE @MonthStart date = '2023-02-01'
SELECT
  @MonthStart AS MonthStart,
  $PARTITION.pf_ProductDate(@MonthStart) AS PartitionNumber;

  -- get partition number for multiple 

DECLARE @MonthStart DATE = '2023-03-01';

WHILE @MonthStart <= '2025-11-01'
BEGIN
    SELECT
        @MonthStart AS MonthStart,
        $PARTITION.pf_ProductDate(@MonthStart) AS PartitionNumber;

    SET @MonthStart = DATEADD(MONTH, 1, @MonthStart);
END;
GO

  --Always ensure the Archive table is empty before you switch out data into the table
  TRUNCATE TABLE dbo.Product_Archive;

--Now, choose the specific partition that you want to switch out into the archive table
ALTER TABLE dbo.Product
  SWITCH PARTITION 2
  TO dbo.Product_Archive PARTITION 2;
GO

--------------------------------------------------------------

ALTER TABLE dbo.Product_Archive
  SWITCH PARTITION 2
  TO dbo.Product PARTITION 2;
GO


-- switch for multiple 

DECLARE @Partition INT = 3;

WHILE @Partition <= 35
BEGIN
    ALTER TABLE dbo.Product
    SWITCH PARTITION @Partition
    TO dbo.Product_Archive PARTITION @Partition;

    SET @Partition += 1;
END;
GO

--check the data in the archive table
Select * from [dbo].[Product_Archive]

--Also check all the partitions in the archive table to see which one has been filled 
SELECT
    p.partition_number,
    SUM(p.rows) AS rows_in_partition
FROM sys.partitions p
WHERE p.object_id = OBJECT_ID('dbo.Product_Archive')
  AND p.index_id IN (0,1)
GROUP BY p.partition_number
ORDER BY p.partition_number;
------------------------------------------------------------------------
SELECT
    p.partition_number,
    SUM(p.rows) AS rows_in_partition
FROM sys.partitions p
WHERE p.object_id = OBJECT_ID('dbo.Product')
  AND p.index_id IN (0,1)
GROUP BY p.partition_number
ORDER BY p.partition_number;


--Script to SPLIT:Now, let us assume we are in Jan 2026 and there is no partition for February 2026, we can add the next month boundary or automate the proccess with a stored procedure/SQL Agent Job.
DECLARE @NextBoundary date = '2026-02-01';

ALTER PARTITION SCHEME ps_ProductDate NEXT USED [PRIMARY];
ALTER PARTITION FUNCTION pf_ProductDate() SPLIT RANGE (@NextBoundary);
GO


---- to add multible boundries at once 

DECLARE @Date DATE = '2026-03-01';

WHILE @Date <= '2026-07-01'
BEGIN
    ALTER PARTITION SCHEME ps_ProductDate NEXT USED [PRIMARY];
    ALTER PARTITION FUNCTION pf_ProductDate() SPLIT RANGE (@Date);

    SET @Date = DATEADD(MONTH, 1, @Date);
END;
GO

-- archive table must be empty
TRUNCATE TABLE dbo.Product_Archive;

Select * from [dbo].[Product_Archive]




--OR OPTION 2
--From the existing table (Product), create a duplicate table with same structure main table(call it: Product_Partitioned)
--Create your partition Function and Schema on the table; then use the data on the Product table and insert INTO the Product_Partitioned table



