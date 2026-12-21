

-- There are a few ways, and all of them work. The first is the one I used in your script.

-- 1. DB_ID() (simplest and most common)

IF DB_ID('KidsHospitalDB') IS NOT NULL
    PRINT 'Database exists';
ELSE
    PRINT 'Database does not exist';

--  DB_ID() returns the database's ID number if it exists, and NULL if it doesn't.

-- 2. Query sys.databases (shows more detail)

IF EXISTS (SELECT 1 FROM sys.databases WHERE name = 'KidsHospitalDB')
    PRINT 'Database exists';
ELSE
    PRINT 'Database does not exist';

-- You can also see the details instead of just checking:

SELECT name, database_id, create_date, state_desc, recovery_model_desc
FROM sys.databases
WHERE name = 'KidsHospitalDB';

-- If this returns no rows, the database doesn't exist. This version is useful because it shows the state (ONLINE, OFFLINE, RESTORING) and the recovery model.

-- 3. List all databases on the instance

SELECT name FROM sys.databases ORDER BY name;

-- Using the check to create a database only if it's missing (the safe pattern)

IF DB_ID('KidsHospitalDB') IS NULL
BEGIN
    CREATE DATABASE KidsHospitalDB;
    PRINT 'Database created';
END
ELSE
    PRINT 'Database already exists - nothing was changed';

-- This never deletes anything, so it is the safest choice on a real PROD server.

-- Using the check to drop and recreate (practice only)

IF DB_ID('KidsHospitalDB') IS NOT NULL
BEGIN
    ALTER DATABASE KidsHospitalDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE KidsHospitalDB;
END
GO
CREATE DATABASE KidsHospitalDB;

 -- Which one to use

-- Quick yes/no check in a script: DB_ID().
-- When you also want details like state and recovery model: sys.databases.

-- Make sure you run the check from the master database or any database, since sys.databases is visible from everywhere on the instance. Also, the name check is case-insensitive on most default installations, but it depends on your server's collation.