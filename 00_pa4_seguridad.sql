/* ============================================================================
   ACTIVIDAD 4: AUTENTICACIÓN, USUARIOS, ROLES Y SEGURIDAD - PA4_NovaMarket
   ============================================================================

   MATRIZ DE PERFILES (principio de mínimo privilegio)
   ----------------------------------------------------------------------------
   Perfil      | Cargo               | Login / Usuario / Rol                                   | Tablas y permisos
   ------------|---------------------|---------------------------------------------------------|---------------------------------------------------------------
   Vendedor    | Vendedor (Martín)   | login_vendedor_martin / usr_vendedor_martin / rol_ventas | Cliente, Pedido, DetallePedido, Pago: SELECT, INSERT, UPDATE
               |                     |                                                         | Producto, Categoria: solo SELECT
               |                     |                                                         | DENY: DELETE en Pedido, DetallePedido, Pago; SELECT en Proveedor y Empleado
   Almacén     | Encargada de        | login_almacen_sofia / usr_almacen_sofia / rol_almacen    | Producto: SELECT, INSERT y UPDATE solo en Stock y StockMinimo (no precios)
               | almacén (Sofía)     |                                                         | Categoria, Proveedor: SELECT, INSERT, UPDATE
               |                     |                                                         | Pedido, DetallePedido: solo SELECT
               |                     |                                                         | DENY: todo en Pago, Cliente y Empleado
   Analista BI | Analista de datos   | login_analista_andres / usr_analista_andres /            | Todo el esquema dbo: solo SELECT
               | (Andrés)            | rol_analista_bi                                         | DENY: INSERT, UPDATE, DELETE
   Admin       | Administradora de   | login_admin_rosa / usr_admin_rosa / db_owner             | Control total sobre PA4_NovaMarket (incluye gestionar usuarios,
               | la base (Rosa)      |                                                         | roles, permisos, claves y certificados)
   ============================================================================ */

-- ----------------------------------------------------------------------------
-- PASO 0: Modo de autenticación (por qué SQL Server y no Windows)
-- ----------------------------------------------------------------------------
/*
   Se usa AUTENTICACIÓN DE SQL SERVER (usuario y contraseña guardados en la
   instancia) en lugar de autenticación de Windows porque:
     - El entorno de la actividad no depende de un dominio de Active Directory:
       los perfiles (vendedor, almacén, analista) no tienen cuentas de Windows
       en el servidor.
     - Permite crear y probar cuentas por perfil de forma independiente del
       sistema operativo y conectarse desde cualquier cliente (SSMS, Azure Data
       Studio, aplicaciones).
   En un entorno de producción con dominio, la autenticación de Windows es la
   opción más segura (Kerberos, sin contraseñas guardadas en SQL Server,
   políticas centralizadas).

   IMPORTANTE: si la instancia está configurada SOLO con autenticación de
   Windows, los logins de SQL Server se crean sin error pero NO PUEDEN
   CONECTARSE hasta activar el MODO MIXTO:
     SSMS > clic derecho en la instancia > Propiedades > Seguridad >
     "Modo de autenticación de SQL Server y Windows" > Aceptar >
     reiniciar el servicio de SQL Server.
*/

USE master;
GO

-- Verificación: 1 = solo Windows (los logins SQL no podrán conectarse), 0 = modo mixto
SELECT CASE SERVERPROPERTY('IsIntegratedSecurityOnly')
           WHEN 1 THEN 'Solo Windows: activar modo mixto y reiniciar el servicio'
           ELSE 'Modo mixto activo'
       END AS modo_autenticacion;
GO

-- ----------------------------------------------------------------------------
-- PASO 1: Creación de Logins a nivel de instancia (master)
-- ----------------------------------------------------------------------------
/* Las contraseñas NO se suben al repositorio: reemplazar <CAMBIAR_PASSWORD>
   por una contraseña real y compleja (mayúsculas, minúsculas, números y
   símbolos) solo en la copia local antes de ejecutar. */

USE master;
GO

-- Limpieza previa si el script se vuelve a ejecutar
IF EXISTS (SELECT 1 FROM sys.server_principals WHERE name = 'login_vendedor_martin') DROP LOGIN login_vendedor_martin;
IF EXISTS (SELECT 1 FROM sys.server_principals WHERE name = 'login_almacen_sofia')   DROP LOGIN login_almacen_sofia;
IF EXISTS (SELECT 1 FROM sys.server_principals WHERE name = 'login_analista_andres') DROP LOGIN login_analista_andres;
IF EXISTS (SELECT 1 FROM sys.server_principals WHERE name = 'login_admin_rosa')      DROP LOGIN login_admin_rosa;
GO

-- Creación de inicios de sesión con políticas de complejidad activadas
CREATE LOGIN login_vendedor_martin
    WITH PASSWORD = N'<CAMBIAR_PASSWORD>', CHECK_POLICY = ON, CHECK_EXPIRATION = OFF;

CREATE LOGIN login_almacen_sofia
    WITH PASSWORD = N'<CAMBIAR_PASSWORD>', CHECK_POLICY = ON, CHECK_EXPIRATION = OFF;

CREATE LOGIN login_analista_andres
    WITH PASSWORD = N'<CAMBIAR_PASSWORD>', CHECK_POLICY = ON, CHECK_EXPIRATION = OFF;

CREATE LOGIN login_admin_rosa
    WITH PASSWORD = N'<CAMBIAR_PASSWORD>', CHECK_POLICY = ON, CHECK_EXPIRATION = OFF;
GO

-- ----------------------------------------------------------------------------
-- PASO 2: Creación de Roles Personalizados y Usuarios en PA4_NovaMarket
-- ----------------------------------------------------------------------------
USE PA4_NovaMarket;
GO

-- Limpieza de usuarios y roles si ya existen
IF USER_ID('usr_vendedor_martin') IS NOT NULL DROP USER usr_vendedor_martin;
IF USER_ID('usr_almacen_sofia')   IS NOT NULL DROP USER usr_almacen_sofia;
IF USER_ID('usr_analista_andres') IS NOT NULL DROP USER usr_analista_andres;
IF USER_ID('usr_admin_rosa')      IS NOT NULL DROP USER usr_admin_rosa;

IF DATABASE_PRINCIPAL_ID('rol_ventas')      IS NOT NULL DROP ROLE rol_ventas;
IF DATABASE_PRINCIPAL_ID('rol_almacen')     IS NOT NULL DROP ROLE rol_almacen;
IF DATABASE_PRINCIPAL_ID('rol_analista_bi') IS NOT NULL DROP ROLE rol_analista_bi;
GO

-- Creación de Roles de Base de Datos
CREATE ROLE rol_ventas;
CREATE ROLE rol_almacen;
CREATE ROLE rol_analista_bi;
GO

-- Creación de Usuarios vinculados a los Logins
CREATE USER usr_vendedor_martin FOR LOGIN login_vendedor_martin;
CREATE USER usr_almacen_sofia   FOR LOGIN login_almacen_sofia;
CREATE USER usr_analista_andres FOR LOGIN login_analista_andres;
CREATE USER usr_admin_rosa      FOR LOGIN login_admin_rosa;
GO

-- ----------------------------------------------------------------------------
-- PASO 3: Asignación de Permisos Granulares a cada Rol
-- ----------------------------------------------------------------------------

-- A. Permisos para rol_ventas (Operaciones comerciales y cobros)
GRANT SELECT, INSERT, UPDATE ON dbo.Cliente       TO rol_ventas;
GRANT SELECT, INSERT, UPDATE ON dbo.Pedido        TO rol_ventas;
GRANT SELECT, INSERT, UPDATE ON dbo.DetallePedido TO rol_ventas;
GRANT SELECT, INSERT, UPDATE ON dbo.Pago          TO rol_ventas;
GRANT SELECT                 ON dbo.Producto      TO rol_ventas;
GRANT SELECT                 ON dbo.Categoria     TO rol_ventas;

-- Denegación explícita de eliminación y acceso a datos sensibles/proveedores
DENY DELETE ON dbo.Pedido        TO rol_ventas;
DENY DELETE ON dbo.DetallePedido TO rol_ventas;
DENY DELETE ON dbo.Pago          TO rol_ventas;
DENY SELECT ON dbo.Proveedor     TO rol_ventas;
DENY SELECT ON dbo.Empleado      TO rol_ventas;
GO

-- B. Permisos para rol_almacen (Control de inventario, catálogo y abastecimiento)
GRANT SELECT, INSERT         ON dbo.Producto      TO rol_almacen;
-- UPDATE solo sobre las columnas de inventario: no puede modificar precios ni otros datos
GRANT UPDATE (Stock, StockMinimo) ON dbo.Producto TO rol_almacen;
GRANT SELECT, INSERT, UPDATE ON dbo.Categoria     TO rol_almacen;
GRANT SELECT, INSERT, UPDATE ON dbo.Proveedor     TO rol_almacen;
GRANT SELECT                 ON dbo.Pedido        TO rol_almacen;
GRANT SELECT                 ON dbo.DetallePedido TO rol_almacen;

-- Denegación explícita a información financiera y datos de clientes/personal
DENY SELECT, INSERT, UPDATE, DELETE ON dbo.Pago     TO rol_almacen;
DENY SELECT, INSERT, UPDATE, DELETE ON dbo.Cliente  TO rol_almacen;
DENY SELECT, INSERT, UPDATE, DELETE ON dbo.Empleado TO rol_almacen;
GO

-- C. Permisos para rol_analista_bi (Explotación de datos y reportes)
GRANT SELECT ON SCHEMA::dbo TO rol_analista_bi;

DENY INSERT, UPDATE, DELETE ON SCHEMA::dbo TO rol_analista_bi;
GO

-- D. Perfil de administrador (Rosa): control total de la base de datos
--    Se usa el rol fijo db_owner, que ya incluye todos los permisos sobre PA4_NovaMarket.

-- ----------------------------------------------------------------------------
-- PASO 4: Asignación de Usuarios a sus Roles correspondientes
-- ----------------------------------------------------------------------------
ALTER ROLE rol_ventas      ADD MEMBER usr_vendedor_martin;
ALTER ROLE rol_almacen     ADD MEMBER usr_almacen_sofia;
ALTER ROLE rol_analista_bi ADD MEMBER usr_analista_andres;
ALTER ROLE db_owner        ADD MEMBER usr_admin_rosa;
GO

-- ----------------------------------------------------------------------------
-- PASO 5: Claves y certificados (para qué sirven)
-- ----------------------------------------------------------------------------
/*
   - MASTER KEY (clave maestra de la base de datos): clave raíz que protege las
     demás claves y certificados guardados en la base. Se cifra con una
     contraseña (y con la clave maestra del servicio). Sin ella no se pueden
     proteger los certificados ni claves simétricas.
   - CERTIFICATE (certificado): objeto con un par de claves (pública/privada)
     que sirve para firmar módulos (procedimientos almacenados), proteger
     claves simétricas, cifrar datos y respaldar con TDE o conexiones cifradas.
   - SYMMETRIC KEY (clave simétrica): cifra y descifra los datos de columnas
     sensibles (por ejemplo, correo o documento del cliente); se protege con
     el certificado.
   Cadena de protección: Master Key -> Certificado -> Clave simétrica -> Datos.

   Respaldar certificado y clave maestra: sin ellos, los datos cifrados no se
   podrían recuperar al restaurar la base en otro servidor.
*/
IF NOT EXISTS (SELECT 1 FROM sys.symmetric_keys WHERE name = '##MS_DatabaseMasterKey##')
    CREATE MASTER KEY ENCRYPTION BY PASSWORD = N'<CAMBIAR_PASSWORD>';
GO

IF NOT EXISTS (SELECT 1 FROM sys.certificates WHERE name = 'cert_NovaMarket')
    CREATE CERTIFICATE cert_NovaMarket
        WITH SUBJECT = 'Certificado de proteccion de datos - PA4_NovaMarket',
             EXPIRY_DATE = '20301231';
GO

-- Ejemplo opcional: clave simétrica protegida por el certificado
IF NOT EXISTS (SELECT 1 FROM sys.symmetric_keys WHERE name = 'sk_NovaMarket')
    CREATE SYMMETRIC KEY sk_NovaMarket
        WITH ALGORITHM = AES_256
        ENCRYPTION BY CERTIFICATE cert_NovaMarket;
GO

-- Verificación de objetos criptográficos
SELECT name, 'Clave' AS tipo FROM sys.symmetric_keys
UNION ALL
SELECT name, 'Certificado' FROM sys.certificates WHERE name = 'cert_NovaMarket';
GO

-- ----------------------------------------------------------------------------
-- PASO 6: Pruebas de permisos
--   Todas las pruebas que modifican datos van dentro de BEGIN TRAN ... ROLLBACK
--   y acotadas (WHERE / TOP) para no alterar la información real.
-- ----------------------------------------------------------------------------

-- Prueba 1: VENDEDOR - lo que NO puede hacer
EXECUTE AS USER = 'usr_vendedor_martin';
BEGIN TRY
    SELECT TOP 1 * FROM dbo.Cliente;        -- OK
    SELECT TOP 1 * FROM dbo.Empleado;       -- Error 229 (denegado)
END TRY
BEGIN CATCH
    PRINT 'Vendedor / SELECT Empleado -> ' + ERROR_MESSAGE();
END CATCH;

BEGIN TRAN;
    BEGIN TRY
        DELETE FROM dbo.Pedido WHERE PedidoID = 1;   -- Error 229 (denegado)
    END TRY
    BEGIN CATCH
         PRINT 'Vendedor / DELETE Pedido -> ' + ERROR_MESSAGE();
    END CATCH;
ROLLBACK TRAN;
REVERT;
GO

-- Prueba 2: VENDEDOR - lo que SÍ puede hacer (insertar un pedido, con ROLLBACK)
EXECUTE AS USER = 'usr_vendedor_martin';
SELECT HAS_PERMS_BY_NAME('dbo.Pedido', 'OBJECT', 'INSERT') AS puede_insertar_pedido;  -- 1
SELECT HAS_PERMS_BY_NAME('dbo.Pedido', 'OBJECT', 'DELETE') AS puede_borrar_pedido;    -- 0

BEGIN TRAN;
    INSERT INTO dbo.Pedido (ClienteID, EmpleadoID, FechaPedido, Estado, Canal)
    VALUES (1, 2, CAST(GETDATE() AS DATE), 'PENDIENTE', 'Tienda');
    SELECT TOP 1 * FROM dbo.Pedido ORDER BY PedidoID DESC;   -- se ve el pedido de prueba
ROLLBACK TRAN;   -- el pedido de prueba no queda guardado
REVERT;
GO

-- Prueba 3: ALMACÉN
EXECUTE AS USER = 'usr_almacen_sofia';

SELECT TOP 1 * FROM dbo.Producto;           -- OK

BEGIN TRAN;
    UPDATE TOP (1) dbo.Producto SET Stock = Stock;   -- OK (columna permitida)
ROLLBACK TRAN;

BEGIN TRAN;
    BEGIN TRY
        UPDATE TOP (1) dbo.Producto SET PrecioCosto = PrecioCosto; -- Error 230 (columna no permitida)
    END TRY
BEGIN CATCH
    PRINT 'Almacen / UPDATE Precio -> ' + ERROR_MESSAGE();
END CATCH;
ROLLBACK TRAN;

BEGIN TRY
    SELECT TOP 1 * FROM dbo.Pago;           -- Error 229 (denegado)
END TRY
BEGIN CATCH
    PRINT 'Almacen / SELECT Pago -> ' + ERROR_MESSAGE();
END CATCH;
REVERT;
GO

-- Prueba 4: ANALISTA BI - solo lectura
EXECUTE AS USER = 'usr_analista_andres';
SELECT TOP 1 * FROM dbo.Producto;           -- OK
BEGIN TRAN;
BEGIN TRY
    UPDATE TOP (1) dbo.Producto SET Nombre = Nombre;   -- Error 229
END TRY
BEGIN CATCH
    PRINT 'Analista / UPDATE Producto -> ' + ERROR_MESSAGE();
END CATCH;
ROLLBACK TRAN;
REVERT;
GO

-- Prueba 5: ADMIN - acceso total
EXECUTE AS USER = 'usr_admin_rosa';
SELECT TOP 1 * FROM dbo.Empleado;           -- OK
SELECT IS_MEMBER('db_owner') AS es_db_owner;   -- 1
REVERT;
GO

-- ----------------------------------------------------------------------------
-- PASO 7: Resumen de permisos por rol
--   class_desc indica si el permiso es sobre un objeto o sobre el esquema;
--   para permisos de esquema se muestra el nombre del esquema (no NULL).
-- ----------------------------------------------------------------------------
SELECT dp.name AS rol,
       p.permission_name,
       p.state_desc,
       p.class_desc,
       CASE p.class_desc
            WHEN 'SCHEMA'           THEN SCHEMA_NAME(p.major_id)
            WHEN 'OBJECT_OR_COLUMN' THEN OBJECT_NAME(p.major_id)
                                         + CASE WHEN p.minor_id > 0
                                                THEN '.' + COL_NAME(p.major_id, p.minor_id)
                                                ELSE '' END
            ELSE CAST(p.major_id AS VARCHAR(20))
       END AS objeto
FROM sys.database_permissions p
JOIN sys.database_principals dp ON p.grantee_principal_id = dp.principal_id
WHERE dp.name LIKE 'rol_%'
ORDER BY dp.name, p.class_desc, objeto;
GO