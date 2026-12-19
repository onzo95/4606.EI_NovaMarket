/* ============================================================
   ACTIVIDAD 2: ESTRATEGIA DE COPIAS DE SEGURIDAD
   Base de datos: PA4_NovaMarket

   Requisito: haber ejecutado antes la Actividad 3, que deja la
   base en modo de recuperación completa (FULL).
   ============================================================ */

USE master;
GO

-- 1. MODO DE RECUPERACIÓN
--    Ya se configuró en la Actividad 3. Se vuelve a asegurar aquí
--    porque los backups del log solo existen en FULL o BULK_LOGGED.
ALTER DATABASE [PA4_NovaMarket] SET RECOVERY FULL;
GO

-- Carpeta donde se guardan las copias. SQL Server no la crea solo
-- al hacer el BACKUP, por eso se crea antes (si ya existe, no pasa nada).
EXEC master.dbo.xp_create_subdir N'C:\Backups';
GO

-- 2. COPIA DE SEGURIDAD COMPLETA (BASE)
--    Se realiza una vez al día (o según la ventana de mantenimiento).
--    - WITH INIT: Sobrescribe el archivo si ya existe.
--    - WITH CHECKSUM: Verifica la integridad de las páginas durante la copia.
--    - WITH STATS = 10: Muestra el progreso cada 10%.
BACKUP DATABASE [PA4_NovaMarket]
TO DISK = N'C:\Backups\NovaMarket_FULL.bak'
WITH INIT,
     CHECKSUM,
     STATS = 10,
     NAME = N'PA4_NovaMarket - Full Backup';
GO

-- 3. COPIA DE SEGURIDAD DIFERENCIAL
--    Se ejecuta varias veces al día (ej. cada 4-6 horas) después de la copia completa.
--    Solo respalda los cambios desde la última copia COMPLETA, por lo que es más rápida y pequeña.
--    - WITH DIFFERENTIAL: Especifica el tipo de copia.
BACKUP DATABASE [PA4_NovaMarket]
TO DISK = N'C:\Backups\NovaMarket_DIFF.bak'
WITH DIFFERENTIAL,
     INIT,
     CHECKSUM,
     STATS = 10,
     NAME = N'PA4_NovaMarket - Differential Backup';
GO

-- 4. COPIA DEL REGISTRO DE TRANSACCIONES (LOG BACKUP)
--    Se ejecuta con alta frecuencia (ej. cada 15-30 minutos) para minimizar la pérdida de datos.
--    Solo es posible bajo el modelo de recuperación COMPLETA o BULK-LOGGED.
--    En operación real cada backup del log va en su propio archivo, para no
--    sobrescribir los anteriores y no romper la cadena de restauración.
BACKUP LOG [PA4_NovaMarket]
TO DISK = N'C:\Backups\NovaMarket_LOG.trn'
WITH INIT,
     CHECKSUM,
     STATS = 10,
     NAME = N'PA4_NovaMarket - Transaction Log Backup';
GO

-- 5. VERIFICACIÓN DE LA INTEGRIDAD DE LAS COPIAS (RESTORE VERIFYONLY)
--    Es una buena práctica comprobar que los archivos de respaldo son válidos y legibles
--    sin realizar una restauración completa.
RESTORE VERIFYONLY
FROM DISK = N'C:\Backups\NovaMarket_FULL.bak'
WITH CHECKSUM;
GO

RESTORE VERIFYONLY
FROM DISK = N'C:\Backups\NovaMarket_DIFF.bak'
WITH CHECKSUM;
GO

RESTORE VERIFYONLY
FROM DISK = N'C:\Backups\NovaMarket_LOG.trn'
WITH CHECKSUM;
GO

-- 6. EVIDENCIA: copias registradas por SQL Server en msdb
--    type: D = completa, I = diferencial, L = log
SELECT bs.database_name                         AS BaseDatos,
       CASE bs.type WHEN 'D' THEN 'Completa'
                    WHEN 'I' THEN 'Diferencial'
                    WHEN 'L' THEN 'Log' END     AS TipoCopia,
       bs.name                                  AS Nombre,
       bs.backup_start_date                     AS Inicio,
       bs.backup_finish_date                    AS Fin,
       CAST(bs.backup_size / 1024.0 / 1024.0 AS DECIMAL(10,2)) AS TamanoMB,
       bmf.physical_device_name                 AS Archivo
FROM msdb.dbo.backupset AS bs
JOIN msdb.dbo.backupmediafamily AS bmf
  ON bmf.media_set_id = bs.media_set_id
WHERE bs.database_name = N'PA4_NovaMarket'
ORDER BY bs.backup_finish_date DESC;
GO
