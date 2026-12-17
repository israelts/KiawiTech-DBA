
/*
=========================================================
PROJECT: SQL SERVER DBA PRACTICE
TOPIC: TABLE PARTITIONING
DATABASE: ProductDB
AUTHOR: DBA Student
DESCRIPTION: Product date partitioning practice
=========================================================
*/

USE ProductDB;
GO

/* 1. CREATE PARTITION FUNCTION */

CREATE PARTITION FUNCTION pf_ProductDate (DATE)
AS RANGE RIGHT FOR VALUES
(
    '2023-02-01',
    '2023-03-01',
    '2023-04-01',
    '2023-05-01',
    '2023-06-01',
    '2023-07-01',
    '2023-08-01',
    '2023-09-01',
    '2023-10-01',
    '2023-11-01',
    '2023-12-01',
    '2024-01-01',
    '2024-02-01',
    '2024-03-01',
    '2024-04-01',
    '2024-05-01',
    '2024-06-01',
    '2024-07-01',
    '2024-08-01',
    '2024-09-01',
    '2024-10-01',
    '2024-11-01',
    '2024-12-01',
    '2025-01-01',
    '2025-02-01',
    '2025-03-01',
    '2025-04-01',
    '2025-05-01',
    '2025-06-01',
    '2025-07-01',
    '2025-08-01',
    '2025-09-01',
    '2025-10-01',
    '2025-11-01',
    '2025-12-01',
    '2026-01-01'
);
GO

/* 2. CREATE PARTITION SCHEME */

CREATE PARTITION SCHEME ps_ProductDate
AS PARTITION pf_ProductDate
ALL TO ([PRIMARY]);
GO

/* 3. ADD NEXT FIVE MONTHLY BOUNDARIES */

DECLARE @Date DATE = '2026-02-01';

WHILE @Date <= '2026-06-01'
BEGIN
    ALTER PARTITION SCHEME ps_ProductDate
    NEXT USED [PRIMARY];

    ALTER PARTITION FUNCTION pf_ProductDate()
    SPLIT RANGE (@Date);

    SET @Date = DATEADD(MONTH, 1, @Date);
END;
GO

/* 4. CHECK PARTITION NUMBERS */

DECLARE @MonthStart DATE = '2023-03-01';

WHILE @MonthStart <= '2025-11-01'
BEGIN
    SELECT
        @MonthStart AS MonthStart,
        $PARTITION.pf_ProductDate(@MonthStart)
        AS PartitionNumber;

    SET @MonthStart = DATEADD(MONTH, 1, @MonthStart);
END;
GO

/* 5. VIEW ALL PARTITION BOUNDARIES */

SELECT
    pf.name AS PartitionFunction,
    prv.boundary_id,
    CONVERT(DATE, prv.value) AS BoundaryDate
FROM sys.partition_functions pf
INNER JOIN sys.partition_range_values prv
    ON pf.function_id = prv.function_id
WHERE pf.name = 'pf_ProductDate'
ORDER BY prv.boundary_id;
GO

/*
=========================================================
END OF PRODUCT PARTITIONING PRACTICE
=========================================================
*/
