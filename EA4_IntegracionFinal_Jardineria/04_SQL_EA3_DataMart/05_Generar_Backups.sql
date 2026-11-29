/* EA3 - BACKUPS
   Ejecutar en SQL Server después de crear y cargar las tres bases.
   Cambiar las rutas por una carpeta EXISTENTE en el servidor SQL Server.
   Los .bak no se pueden generar desde un script sin ejecutar SQL Server.
*/
BACKUP DATABASE Jardineria TO DISK = 'C:\SQLBackups\Jardineria_EA3.bak' WITH INIT, FORMAT, NAME='Backup Jardineria EA3';
GO
BACKUP DATABASE Staging_Jardineria TO DISK = 'C:\SQLBackups\Staging_Jardineria_EA3.bak' WITH INIT, FORMAT, NAME='Backup Staging Jardineria EA3';
GO
BACKUP DATABASE DataMart_Jardineria TO DISK = 'C:\SQLBackups\DataMart_Jardineria_EA3.bak' WITH INIT, FORMAT, NAME='Backup DataMart Jardineria EA3';
GO
