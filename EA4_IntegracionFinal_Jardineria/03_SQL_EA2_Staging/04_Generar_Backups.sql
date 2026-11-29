/*
Copias de seguridad solicitadas en EA2.
Cambiar las rutas por carpetas existentes en el equipo/servidor SQL Server.
Ejecutar con permisos suficientes. Los .bak se generan al ejecutar el script.
*/
BACKUP DATABASE jardineria
TO DISK = 'C:\SQLBackups\jardineria_EA2.bak'
WITH INIT, FORMAT, NAME = 'Backup base Jardineria EA2';
GO

BACKUP DATABASE Staging_Jardineria
TO DISK = 'C:\SQLBackups\Staging_Jardineria_EA2.bak'
WITH INIT, FORMAT, NAME = 'Backup base Staging Jardineria EA2';
GO
