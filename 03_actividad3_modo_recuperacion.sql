/* ============================================================
   EF - Actividad 3: Selección del modo de recuperación
   Curso: Programación Avanzada de Base de Datos (30627)
   Base de datos: PA4_NovaMarket

   Problema: La organización debe elegir entre recuperación
   completa, de registro masivo o sencilla.
   Decisión: recuperación completa (FULL).

   Orden: este script se ejecuta ANTES del script de backups de
   la Actividad 2, porque el modo FULL recién queda activo del
   todo cuando se hace el primer backup completo.
   ============================================================ */

USE PA4_NovaMarket;
GO

-- 1. Estado ANTES del cambio
--    last_log_backup_lsn en NULL significa que todavía no empezó
--    la cadena de backups del log.
SELECT d.name                 AS BaseDatos,
       d.recovery_model_desc  AS ModoRecuperacion,
       d.log_reuse_wait_desc  AS EsperaReutilizacionLog,
       rs.last_log_backup_lsn AS UltimoLSNBackupLog
FROM sys.databases AS d
JOIN sys.database_recovery_status AS rs
  ON rs.database_id = d.database_id
WHERE d.name = 'PA4_NovaMarket';
GO

-- 2. Configurar el modo de recuperación completa
ALTER DATABASE PA4_NovaMarket SET RECOVERY FULL;
GO

-- 3. Estado DESPUÉS del cambio
--    El modo ya figura como FULL, pero UltimoLSNBackupLog sigue en
--    NULL: hasta que se haga el primer backup completo, SQL Server
--    sigue vaciando el log como si estuviera en SIMPLE y no permite
--    hacer backups del log. Por eso la Actividad 2 empieza con un
--    backup completo.
SELECT d.name                 AS BaseDatos,
       d.recovery_model_desc  AS ModoRecuperacion,
       d.log_reuse_wait_desc  AS EsperaReutilizacionLog,
       rs.last_log_backup_lsn AS UltimoLSNBackupLog
FROM sys.databases AS d
JOIN sys.database_recovery_status AS rs
  ON rs.database_id = d.database_id
WHERE d.name = 'PA4_NovaMarket';
GO

-- 4. Archivos de la base: con FULL el archivo de log (.ldf) crece
--    hasta que se hace backup del log, por eso conviene vigilarlo
SELECT name                                       AS ArchivoLogico,
       type_desc                                  AS Tipo,
       CAST(size * 8 / 1024.0 AS DECIMAL(10,2))   AS TamanoMB
FROM sys.database_files;
GO
