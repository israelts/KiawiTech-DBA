use [master];
GO
USE [master]
GO
ALTER DATABASE [ShoppingDb] SET  SINGLE_USER WITH ROLLBACK IMMEDIATE
GO

GO
USE [master]
GO
EXEC master.dbo.sp_detach_db @dbname = N'ShoppingDb'
GO
