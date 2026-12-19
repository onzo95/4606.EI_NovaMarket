  /* ------------------------------------------------------------------- 
  Actividad 4: SIMULACIÓN DE CONTINGENCIA + RESTAURACIÓN

   Objetivo: Simular una modificación masiva errónea (UPDATE sin
   WHERE) y recuperar el estado íntegro utilizando la cadena de
   respaldos de la Actividad 2: FULL -> DIFF -> LOG.
   --------------------------------------------------------------------*/

-- A. ESTADO ANTES DE LA CONTINGENCIA --

USE PA4_NovaMarket;
GO

-- 1. Estado general y modo de recuperación
SELECT name                  AS BaseDatos,
       state_desc          AS Estado,
       recovery_model_desc AS ModoRecuperacion
FROM sys.databases
WHERE name = 'PA4_NovaMarket';

-- 2. Conteo de filas en las 8 tablas del caso
SELECT t.name      AS Tabla,
       SUM(p.rows) AS Filas
FROM sys.tables AS t
JOIN sys.partitions AS p
  ON p.object_id = t.object_id
 AND p.index_id IN (0, 1)
GROUP BY t.name
ORDER BY t.name;

-- 3. Métricas económicas de control (mismas que Actividad 1)
SELECT
    (SELECT CAST(SUM(d.Cantidad * d.PrecioUnitario * (1 - d.Descuento / 100)) AS DECIMAL(12,2))
     FROM dbo.DetallePedido AS d
     JOIN dbo.Pedido AS p ON p.PedidoID = d.PedidoID
     WHERE p.Estado <> 'ANULADO')     AS TotalVendido,
    (SELECT SUM(Monto) FROM dbo.Pago) AS TotalCobrado;

-- 4. Muestra de control de precios antes del incidente
SELECT TOP 10 ProductoID, Nombre, PrecioCosto, PrecioLista, Stock
FROM dbo.Producto
ORDER BY ProductoID;

-- 5. Promedio y mínimo de PrecioLista | Resumen de integridad.
SELECT COUNT(*)                                AS TotalProductos,
       MIN(PrecioLista)                       AS PrecioMinimo,
       MAX(PrecioLista)                        AS PrecioMaximo,
       CAST(AVG(PrecioLista) AS DECIMAL(10,2)) AS PrecioPromedio
FROM dbo.Producto;
GO

    --  B: SIMULACIÓN CONTROLADA DEL INCIDENTE -- 
USE PA4_NovaMarket;
GO

UPDATE dbo.Producto
SET PrecioLista = 1.00;
GO

-- 1. Evidencia del daño provocado
SELECT TOP 10 ProductoID, Nombre, PrecioCosto, PrecioLista, Stock
FROM dbo.Producto
ORDER BY ProductoID;

SELECT COUNT(*)               AS TotalProductos,
       MIN(PrecioLista)           AS PrecioMinimo,
       MAX(PrecioLista)           AS PrecioMaximo,
       CAST(AVG(PrecioLista) AS DECIMAL(10,2)) AS PrecioPromedio
FROM dbo.Producto;
GO


-- C.  RESTAURACIÓN MEDIANTE LA CADENA DE LA ACTIVIDAD 2 -- 
   /* Se restaura FULL -> DIFF -> LOG (hasta el último respaldo limpio
   tomado ANTES del incidente) para revertir por completo el error.  */

USE master;
GO

-- 1 Cerrar conexiones activas para poder restaurar
ALTER DATABASE PA4_NovaMarket
SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
GO

-- 2 Restaurar copia COMPLETA (dejar en NORECOVERY para aplicar DIFF y LOG)
RESTORE DATABASE PA4_NovaMarket
FROM DISK = N'C:\Backups\NovaMarket_FULL.bak'
WITH FILE = 1,
     NORECOVERY,
     REPLACE,
     CHECKSUM,
     STATS = 10;
GO

-- 3 Restaurar copia DIFERENCIAL (mantener NORECOVERY para aplicar LOG)
RESTORE DATABASE PA4_NovaMarket
FROM DISK = N'C:\Backups\NovaMarket_DIFF.bak'
WITH FILE = 1,
     NORECOVERY,
     CHECKSUM,
     STATS = 10;
GO

-- 4 Restaurar copia del REGISTRO DE TRANSACCIONES (cerrar con RECOVERY)
RESTORE LOG PA4_NovaMarket
FROM DISK = N'C:\Backups\NovaMarket_LOG.trn'
WITH FILE = 1,
     RECOVERY,
     CHECKSUM,
     STATS = 10;
GO

-- 5 Habilitar nuevamente el acceso multiusuario
ALTER DATABASE PA4_NovaMarket
SET MULTI_USER;
GO


--  D. VERIFICACIÓN POSTERIOR A LA RESTAURACIÓN -- 

USE PA4_NovaMarket;
GO

-- 1 Verificar que la base esté ONLINE y en modo FULL
SELECT name                AS BaseDatos,
       state_desc          AS Estado,
       recovery_model_desc AS ModoRecuperacion
FROM sys.databases
WHERE name = 'PA4_NovaMarket';

-- 2 Conteo de filas por tabla
SELECT t.name      AS Tabla,
       SUM(p.rows) AS Filas
FROM sys.tables AS t
JOIN sys.partitions AS p
  ON p.object_id = t.object_id
 AND p.index_id IN (0, 1)
GROUP BY t.name
ORDER BY t.name;

-- 3 Métricas económicas restauradas
SELECT
    (SELECT CAST(SUM(d.Cantidad * d.PrecioUnitario * (1 - d.Descuento / 100)) AS DECIMAL(12,2))
     FROM dbo.DetallePedido AS d
     JOIN dbo.Pedido AS p ON p.PedidoID = d.PedidoID
     WHERE p.Estado <> 'ANULADO')     AS TotalVendido,
    (SELECT SUM(Monto) FROM dbo.Pago) AS TotalCobrado;

-- 4 Confirmación de que precio real de Producto han sido recuperados.
SELECT TOP 10 ProductoID, Nombre, PrecioCosto, PrecioLista, Stock
FROM dbo.Producto
ORDER BY ProductoID;

SELECT COUNT(*)                   AS TotalProductos,
       MIN(PrecioLista)           AS PrecioMinimo,
       MAX(PrecioLista)           AS PrecioMaximo,
       CAST(AVG(PrecioLista) AS DECIMAL(10,2)) AS PrecioPromedio
FROM dbo.Producto;

-- 5 Historial de restauración en msdb.
SELECT TOP 5
       rh.destination_database_name AS BaseDatos,
       rh.restore_date              AS FechaRestauracion,
       CASE rh.restore_type
           WHEN 'D' THEN 'Completa (FULL)'
           WHEN 'I' THEN 'Diferencial (DIFF)'
           WHEN 'L' THEN 'Log de transacciones'
           ELSE rh.restore_type
       END                          AS TipoRestauracion,
       bmf.physical_device_name     AS ArchivoUtilizado
FROM msdb.dbo.restorehistory AS rh
JOIN msdb.dbo.backupset AS bs
  ON bs.backup_set_id = rh.backup_set_id
JOIN msdb.dbo.backupmediafamily AS bmf
  ON bmf.media_set_id = bs.media_set_id
WHERE rh.destination_database_name = 'PA4_NovaMarket'
ORDER BY rh.restore_date DESC;
GO