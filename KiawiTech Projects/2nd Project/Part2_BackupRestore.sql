/*==============================================================
  Batch 21 - 2nd Subgroup Project
  PART TWO - DATABASE MAINTENANCE (BACKUP AND RESTORE)
  Each step says which instance to run it on (DEV / STG / PROD / UAT).
  Adjust the folder paths to match your own servers.
  Logical file names in AdventureWorks2022.bak are:
      AdventureWorks2022      (data)
      AdventureWorks2022_log  (log)
  Confirm with:  RESTORE FILELISTONLY FROM DISK = N'<path to .bak>';
==============================================================*/

-------------------------------------------------------------
-- Q4  (run on DEV)  Drop the old copy, then restore the .bak
-------------------------------------------------------------
USE master;
GO

IF DB_ID('AdventureWorks2022') IS NOT NULL
BEGIN
    ALTER DATABASE AdventureWorks2022 SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE AdventureWorks2022;
END
GO

RESTORE FILELISTONLY
FROM DISK = N'B:\MSSQL\DEVBACKUP\AdventureWorks2022.bak';
GO

RESTORE DATABASE AdventureWorks2022
FROM DISK = N'B:\MSSQL\DEVBACKUP\AdventureWorks2022.bak'
WITH MOVE N'AdventureWorks2022'     TO N'D:\MSSQL\DEVDATA\AW2022.mdf',
     MOVE N'AdventureWorks2022_log' TO N'L:\MSSQL\DEVLOG\AW2022_log.ldf',
     STATS = 10, RECOVERY;
GO

-------------------------------------------------------------
-- Q5  Database refresh DEV -> STG
--     Refresh = overwrite the STG copy with the current DEV copy
-------------------------------------------------------------
-- (a) run on DEV
BACKUP DATABASE AdventureWorks2022
TO DISK = N'B:\MSSQL\DEVBACKUP\AW2022_DEV.bak'
WITH INIT, COMPRESSION, CHECKSUM, STATS = 10;
GO

-- (b) copy AW2022_DEV.bak to  B:\MSSQL\STGBACKUP\  (File Explorer or robocopy)

-- (c) run on STG
USE master;
GO

RESTORE DATABASE AdventureWorks2022
FROM DISK = N'B:\MSSQL\STGBACKUP\AW2022_DEV.bak'
WITH REPLACE,
     MOVE N'AdventureWorks2022'     TO N'D:\MSSQL\STGDATA\AW2022.mdf',
     MOVE N'AdventureWorks2022_log' TO N'L:\MSSQL\STGLOG\AW2022_log.ldf',
     STATS = 10, RECOVERY;
GO

-------------------------------------------------------------
-- Q6  Full backup on STG, restore on PROD as AdventureWorks2022_001
-------------------------------------------------------------
-- (a) run on STG
BACKUP DATABASE AdventureWorks2022
TO DISK = N'B:\MSSQL\STGBACKUP\AW2022_STG.bak'
WITH INIT, COMPRESSION, CHECKSUM, STATS = 10;
GO

-- (b) copy AW2022_STG.bak to  B:\MSSQL\PRODBACKUP\

-- (c) run on PROD  (new database name + new physical file names)
RESTORE DATABASE AdventureWorks2022_001
FROM DISK = N'B:\MSSQL\PRODBACKUP\AW2022_STG.bak'
WITH MOVE N'AdventureWorks2022'     TO N'D:\MSSQL\PRODDATA\AW2022_001.mdf',
     MOVE N'AdventureWorks2022_log' TO N'L:\MSSQL\PRODLOG\AW2022_001_log.ldf',
     STATS = 10, RECOVERY;
GO

-- Optional best practice: rename the logical files to match
-- ALTER DATABASE AdventureWorks2022_001 MODIFY FILE (NAME = N'AdventureWorks2022',     NEWNAME = N'AdventureWorks2022_001');
-- ALTER DATABASE AdventureWorks2022_001 MODIFY FILE (NAME = N'AdventureWorks2022_log', NEWNAME = N'AdventureWorks2022_001_log');

-------------------------------------------------------------
-- Q7  (run on PROD)  Drop any OLD AdventureWorks2022
-------------------------------------------------------------
USE master;
GO
IF DB_ID('AdventureWorks2022') IS NOT NULL
BEGIN
    ALTER DATABASE AdventureWorks2022 SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE AdventureWorks2022;
END
GO

-------------------------------------------------------------
-- Q8  Single user mode using the GUI (no script)
--     Object Explorer > right-click AdventureWorks2022_001 > Properties
--     > Options > Restrict Access > SINGLE_USER > OK > Yes
-- Q9  Back to multi user mode using T-SQL
--     (run from master, not from inside the database)
-------------------------------------------------------------
USE master;
GO

ALTER DATABASE AdventureWorks2022_001 SET MULTI_USER;
GO

SELECT name, user_access_desc
FROM   sys.databases
WHERE  name = 'AdventureWorks2022_001';
GO

-------------------------------------------------------------
-- Q10  When was the last full, differential and log backup taken?
-------------------------------------------------------------
SELECT  d.name AS DatabaseName,
        MAX(CASE WHEN b.type = 'D' THEN b.backup_finish_date END) AS LastFull,
        MAX(CASE WHEN b.type = 'I' THEN b.backup_finish_date END) AS LastDifferential,
        MAX(CASE WHEN b.type = 'L' THEN b.backup_finish_date END) AS LastLog
FROM    sys.databases AS d
LEFT JOIN msdb.dbo.backupset AS b
        ON b.database_name = d.name
GROUP BY d.name
ORDER BY d.name;
GO

-- More detail: size, user who ran it, file location
SELECT  b.database_name, b.type, b.backup_start_date, b.backup_finish_date,
        b.backup_size / 1048576.0 AS BackupSizeMB, b.user_name,
        m.physical_device_name
FROM    msdb.dbo.backupset AS b
JOIN    msdb.dbo.backupmediafamily AS m ON m.media_set_id = b.media_set_id
ORDER BY b.backup_finish_date DESC;
GO
-- type codes: D = full, I = differential, L = transaction log

-------------------------------------------------------------
-- Q11  (run on UAT - restore AdventureWorks2022 there first,
--       exactly like Q4, using UAT folders)
--      Striped backup, simulated disaster, recovery
-------------------------------------------------------------

-- (a) striped backup: 3 files written in parallel
BACKUP DATABASE AdventureWorks2022
TO DISK = N'B:\MSSQL\UAT002BACKUP\AW_Stripe1.bak',
   DISK = N'B:\MSSQL\UAT002BACKUP\AW_Stripe2.bak',
   DISK = N'B:\MSSQL\UAT002BACKUP\AW_Stripe3.bak'
WITH INIT, CHECKSUM, STATS = 10;
GO

-- (b) proof before the disaster
USE AdventureWorks2022;
SELECT COUNT(*) AS RowsBefore FROM Sales.SalesTaxRate;
GO

-- Make sure no foreign key references the table you will drop:
SELECT OBJECT_NAME(parent_object_id) AS ReferencingTable
FROM   sys.foreign_keys
WHERE  referenced_object_id = OBJECT_ID('Sales.SalesTaxRate');
GO

-- (c) DISASTER: table dropped by "human error"
DROP TABLE Sales.SalesTaxRate;
GO

SELECT COUNT(*) FROM Sales.SalesTaxRate;   -- fails: Invalid object name
GO

-- (d) RECOVERY from ALL three stripes
USE master;
GO

ALTER DATABASE AdventureWorks2022 SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
GO

RESTORE DATABASE AdventureWorks2022
FROM DISK = N'B:\MSSQL\UAT002BACKUP\AW_Stripe1.bak',
     DISK = N'B:\MSSQL\UAT002BACKUP\AW_Stripe2.bak',
     DISK = N'B:\MSSQL\UAT002BACKUP\AW_Stripe3.bak'
WITH REPLACE, STATS = 10, RECOVERY;
GO

ALTER DATABASE AdventureWorks2022 SET MULTI_USER;
GO

-- (e) proof after recovery
USE AdventureWorks2022;
SELECT COUNT(*) AS RowsAfter FROM Sales.SalesTaxRate;
GO

-------------------------------------------------------------
-- Q12  (run on PROD)  SIMPLE recovery, then shrink the log file
-------------------------------------------------------------
USE master;
GO

ALTER DATABASE AdventureWorks2022_001 SET RECOVERY SIMPLE;
GO

USE AdventureWorks2022_001;
GO

-- size BEFORE (screenshot)
SELECT name, type_desc, size * 8 / 1024 AS SizeMB
FROM   sys.database_files;
GO

DBCC SHRINKFILE (N'AdventureWorks2022_log', 1);   -- target 1 MB
GO

-- size AFTER (screenshot)
SELECT name, type_desc, size * 8 / 1024 AS SizeMB
FROM   sys.database_files;
GO

-------------------------------------------------------------
-- Q13  Back to FULL recovery
-------------------------------------------------------------
USE master;
GO

ALTER DATABASE AdventureWorks2022_001 SET RECOVERY FULL;
GO

-- SIMPLE broke the log chain: a new full backup restarts it
BACKUP DATABASE AdventureWorks2022_001
TO DISK = N'B:\MSSQL\PRODBACKUP\AW2022_001_Full.bak'
WITH INIT, CHECKSUM, STATS = 10;
GO

SELECT name, recovery_model_desc FROM sys.databases WHERE name = 'AdventureWorks2022_001';
GO
