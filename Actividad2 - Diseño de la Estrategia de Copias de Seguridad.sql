	/* ============================================================
   ACTIVIDAD 2: ESTRATEGIA DE COPIAS DE SEGURIDAD
   Base de datos: PA4_NovaMarket
   ============================================================ */

ALTER DATABASE [PA4_NovaMarket] SET RECOVERY FULL;
GO

-- 2. COPIA DE SEGURIDAD COMPLETA (BASE)
--    Se realiza una vez al día (o según la ventana de mantenimiento).
--    - WITH INIT: Sobrescribe el archivo si ya existe.
--    - WITH COMPRESSION: Reduce el tamaño del archivo (buena práctica).
--    - WITH CHECKSUM: Verifica la integridad de las páginas durante la copia[reference:3].
--    - WITH STATS = 10: Muestra el progreso cada 10%.
BACKUP DATABASE [PA4_NovaMarket]
TO DISK = N'C:\Backups\NovaMarket_FULL.bak'
WITH INIT,
     COMPRESSION,
     CHECKSUM,
     STATS = 10,
     NAME = N'PA4_NovaMarket - Full Backup';
GO

-- 3. COPIA DE SEGURIDAD DIFERENCIAL
--    Se ejecuta varias veces al día (ej. cada 4-6 horas) después de la copia completa.
--    Solo respalda los cambios desde la última copia COMPLETA, por lo que es más rápida y pequeña[reference:4].
--    - WITH DIFFERENTIAL: Especifica el tipo de copia.
BACKUP DATABASE [PA4_NovaMarket]
TO DISK = N'C:\Backups\NovaMarket_DIFF.bak'
WITH DIFFERENTIAL,
     INIT,
     COMPRESSION,
     CHECKSUM,
     STATS = 10,
     NAME = N'PA4_NovaMarket - Differential Backup';
GO

-- 4. COPIA DEL REGISTRO DE TRANSACCIONES (LOG BACKUP)
--    Se ejecuta con alta frecuencia (ej. cada 15-30 minutos) para minimizar la pérdida de datos.
--    Solo es posible bajo el modelo de recuperación COMPLETA o BULK-LOGGED[reference:5].
--    - WITH NORECOVERY: Deja la base de datos en estado de restauración (opcional aquí,
--      pero es la práctica recomendada para copias de log que se usarán en una cadena de restauración).
BACKUP LOG [PA4_NovaMarket]
TO DISK = N'C:\Backups\NovaMarket_LOG.trn'
WITH INIT,
     COMPRESSION,
     CHECKSUM,
     NORECOVERY,
     STATS = 10,
     NAME = N'PA4_NovaMarket - Transaction Log Backup';
GO

-- 5. VERIFICACIÓN DE LA INTEGRIDAD DE LAS COPÍAS (RESTORE VERIFYONLY)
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