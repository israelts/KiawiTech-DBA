----Statistics in SQL

use [AdventureWorks2022]

---Example of data contained in histogram
	DBCC SHOW_STATISTICS ("AdventureWorks2022.Person.Person",IX_Person_LastName_FirstName_MiddleName) 
	WITH HISTOGRAM; 
	GO 


--Breakdown of the Data in row 199
SELECT LastName FROM AdventureWorks2022.Person.Person
WHERE LastName > 'Zhu' and LastName <= 'Zwilling'


---Script to view statistics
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
WHERE stat.object_id = OBJECT_ID('HumanResources.Employee');


--Manually creating statistics
---Creating new statistics

Use [AdventureWorks2022]
GO
CREATE STATISTICS [AK_Location_LocationID] ON [Production].[Location]([LocationID])
GO

--Auto create statistics
/*SQL Server automatically creates statistics on the individual columns for the query predicate to improve the cardinality estimate and prepare a cost-effective execution plan*/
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
WHERE stat.object_id = OBJECT_ID('HumanResources.Employee')
and name like '_WA%';

---Updating statistics
	/*Updated statistics provide query optimizer with the best possible information for generating query plans.
	Statistics are updated when they are created or modified.
	They are periodically updated by SQL server, unless the administrator has disabled automatic statistics updates*/
	
USE [AdventureWorks2022]

sp_updatestats;  ---updating all statistics in a database

UPDATE STATISTICS HumanResources.Employee WITH FULLSCAN; ---costs time and resources but will ensure that statistics are accurate.
UPDATE STATISTICS HumanResources.Employee WITH SAMPLE 50 PERCENT; -- Will only use half the rows and extrapolate the rest, meaning the updating will be faster, but the statistics may not be accurate.
--Manually updating statistics

use [AdventureWorks2022]
UPDATE STATISTICS [Person].[Person] [IX_Person_LastName_FirstName_MiddleName];

UPDATE STATISTICS TableName(StatsName) WITH FULLSCAN ---costs time and resources but will ensure that statistics are accurate.

UPDATE STATISTICS TableName(StatsName) WITH SAMPLE 50 PERCENT --Will only use half the rows and extrapolate the rest, meaning the updating will be faster, but the statistics may not be accurate.

Update STATISTICS HumanResources.Employee IX_Employee_OrganizationNode WITH SAMPLE 1000 ROWS   -- specifies 1000 rows sample to update the statistics.

/*NB: SQL Server automatically updates the statistics after the index rebuild
however; it does not update the column statistics. 
We should update column statistics after index rebuild as well.*/

Update STATISTICS HumanResources.Employee  WITH FULLSCAN, COLUMNS

---Creating new statistics


---Setting �Auto Create and auto update Statistics� to �True� in a database.
/*We regularly perform DML operations such as insert, update, delete and such operations change the data distribution or histogram value. Due to these operations, statistics might be out of date, and it might cause issues with the query optimizer efficiency. By default, the SQL Server database has an option Auto Update Statistics true, WHERE query optimizer updates the SQL Server update statistics when the statistics are out of date. */
USE [master]
ALTER DATABASE [AdventureWorks2019] SET AUTO_CREATE_STATISTICS ON
ALTER DATABASE [AdventureWorks2019] SET AUTO_UPDATE_STATISTICS ON WITH NO_WAIT   ---AUTO UPDATE

GO;

---Use the following script to check the statistics auto created in SQL server - change only table name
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
WHERE stat.object_id = OBJECT_ID('Person.Person')
and name like '_WA%';

---Finding and dropping overlapping statistics

WITH    autostats ( object_id, stats_id, name, column_id )
AS ( SELECT   sys.stats.object_id ,
sys.stats.stats_id ,
sys.stats.name ,
sys.stats_columns.column_id
FROM     sys.stats
INNER JOIN sys.stats_columns ON sys.stats.object_id = sys.stats_columns.object_id
AND sys.stats.stats_id = sys.stats_columns.stats_id
WHERE    sys.stats.auto_created = 1
AND sys.stats_columns.stats_column_id = 1
)
SELECT  OBJECT_NAME(sys.stats.object_id) AS [Table] ,
sys.columns.name AS [Column] ,
sys.stats.name AS [Overlapped] ,
autostats.name AS [Overlapping] ,
'DROP STATISTICS [' + OBJECT_SCHEMA_NAME(sys.stats.object_id)
+ '].[' + OBJECT_NAME(sys.stats.object_id) + '].['
+ autostats.name + ']'
FROM    sys.stats
INNER JOIN sys.stats_columns ON sys.stats.object_id = sys.stats_columns.object_id
AND sys.stats.stats_id = sys.stats_columns.stats_id
INNER JOIN autostats ON sys.stats_columns.object_id = autostats.object_id
AND sys.stats_columns.column_id = autostats.column_id
INNER JOIN sys.columns ON sys.stats.object_id = sys.columns.object_id
AND sys.stats_columns.column_id = sys.columns.column_id
WHERE   sys.stats.auto_created = 0
AND sys.stats_columns.stats_column_id = 1
AND sys.stats_columns.stats_id != autostats.stats_id
AND OBJECTPROPERTY(sys.stats.object_id, 'IsMsShipped') = 0





---Important link
https://www.sqlshack.com/sql-server-statistics-and-how-to-perform-update-statistics-in-sql/

sp_updatestats;

