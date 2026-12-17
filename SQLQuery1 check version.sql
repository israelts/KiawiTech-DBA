SELECT @@SERVERNAME AS ServerName,  
	SERVERPROPERTY('ProductVersion') AS ProductVersion,  
	SERVERPROPERTY('Edition') AS Edition,
	SERVERPROPERTY('InstanceName') AS InstanceName;1