/* ============================================================
   EF - Actividad 1: Diagnóstico integral y riesgos
   Curso: Programación Avanzada de Base de Datos (30627)
   Base de datos: PA4_NovaMarket

   Consultas de diagnóstico: describen la base, sus datos, sus
   objetos y su seguridad antes de diseñar la estrategia de copias
   de seguridad. No modifican nada.

   Requisito: haber ejecutado antes 00_base_de_datos.sql y los
   scripts de la PA4 (triggers, funciones y seguridad).
   ============================================================ */

USE PA4_NovaMarket;
GO

-- 1. Datos generales de la base: estado, modo de recuperación actual y fecha de creación
SELECT name                  AS BaseDatos,
       state_desc            AS Estado,
       recovery_model_desc   AS ModoRecuperacionActual,
       compatibility_level   AS NivelCompatibilidad,
       create_date           AS FechaCreacion
FROM sys.databases
WHERE name = DB_NAME();

-- 2. Archivos físicos de la base (datos y registro de transacciones) y su tamaño
SELECT name                       AS ArchivoLogico,
       type_desc                  AS Tipo,
       physical_name              AS RutaFisica,
       CAST(size * 8 / 1024.0 AS DECIMAL(10,2)) AS TamanoMB
FROM sys.database_files;

-- 3. Tablas y cantidad de filas: qué información hay que proteger
SELECT t.name        AS Tabla,
       SUM(p.rows)   AS Filas
FROM sys.tables AS t
JOIN sys.partitions AS p
  ON p.object_id = t.object_id
 AND p.index_id IN (0, 1)
GROUP BY t.name
ORDER BY Filas DESC;

-- 4. Restricciones de integridad del modelo físico (sesiones 1 a 4)
SELECT type_desc  AS TipoRestriccion,
       COUNT(*)   AS Cantidad
FROM sys.objects
WHERE type IN ('PK', 'F', 'UQ', 'C', 'D')
GROUP BY type_desc
ORDER BY Cantidad DESC;

-- 5. Objetos programados del lado del servidor (sesiones 9 a 12)
SELECT o.type_desc              AS TipoObjeto,
       o.name                   AS Objeto,
       OBJECT_NAME(o.parent_object_id) AS TablaAsociada,
       o.create_date            AS FechaCreacion
FROM sys.objects AS o
WHERE o.type IN ('TR', 'FN', 'IF', 'TF', 'P', 'V')
ORDER BY o.type_desc, o.name;

-- 6. Usuarios y roles de la base con sus integrantes (sesión 13)
SELECT r.name  AS Rol,
       m.name  AS Usuario
FROM sys.database_role_members AS rm
JOIN sys.database_principals AS r ON r.principal_id = rm.role_principal_id
JOIN sys.database_principals AS m ON m.principal_id = rm.member_principal_id
WHERE m.name LIKE 'usr_%'
ORDER BY r.name, m.name;

-- 7. Clave maestra, certificados y claves simétricas (sesión 13)
--    Se respaldan aparte: sin ellos no se recuperan datos cifrados
SELECT name AS Objeto, 'Clave simétrica' AS Tipo, create_date AS FechaCreacion
FROM sys.symmetric_keys
UNION ALL
SELECT name, 'Certificado', start_date
FROM sys.certificates
WHERE name NOT LIKE '##%';

-- 8. Movimiento por mes: cuántos pedidos y pagos se registran
--    (ayuda a decidir cada cuánto respaldar)
SELECT FORMAT(p.FechaPedido, 'yyyy-MM')  AS Mes,
       COUNT(DISTINCT p.PedidoID)         AS Pedidos,
       COUNT(DISTINCT d.DetalleID)        AS LineasDetalle,
       COUNT(DISTINCT pg.PagoID)          AS Pagos
FROM dbo.Pedido AS p
LEFT JOIN dbo.DetallePedido AS d ON d.PedidoID = p.PedidoID
LEFT JOIN dbo.Pago AS pg        ON pg.PedidoID = p.PedidoID
GROUP BY FORMAT(p.FechaPedido, 'yyyy-MM')
ORDER BY Mes;

-- 9. Monto en juego: total vendido y total cobrado
--    (lo que se perdería si se pierden Pedido, DetallePedido o Pago)
SELECT
    (SELECT CAST(SUM(Cantidad * PrecioUnitario * (1 - Descuento / 100)) AS DECIMAL(12,2))
     FROM dbo.DetallePedido AS d
     JOIN dbo.Pedido AS p ON p.PedidoID = d.PedidoID
     WHERE p.Estado <> 'ANULADO')          AS TotalVendido,
    (SELECT SUM(Monto) FROM dbo.Pago)       AS TotalCobrado;

-- 10. Copias de seguridad registradas hasta hoy
--     Si salen NULL, la base todavía no tiene ningún respaldo
SELECT DB_NAME() AS BaseDatos,
       MAX(CASE WHEN type = 'D' THEN backup_finish_date END) AS UltimaCompleta,
       MAX(CASE WHEN type = 'I' THEN backup_finish_date END) AS UltimaDiferencial,
       MAX(CASE WHEN type = 'L' THEN backup_finish_date END) AS UltimoLog
FROM msdb.dbo.backupset
WHERE database_name = DB_NAME();
GO
