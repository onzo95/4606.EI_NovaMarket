# 📊 4606 | Evaluación Integral - NovaMarket

ISIL - Evaluación Integral de Programación Avanzada de Base de Datos (30627) · Microsoft SQL Server

* Sesiones 14 y 15 (Prioritario)
* Sesiones 1 a 13 (Integración pertinente)

## 👥 Integrantes:

| N° | Integrantes | Usuario GitHub | Actividad | Archivos | Participación
| :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | Rodrigo Gómez Carrasco - `72207949@mail.isil.pe` | `@rdkhub` | **Actividad 1:** Diagnóstico integral y riesgos organizacionales | `01_actividad1_diagnostico.sql` | **100%**
| 2 | Jean Luc Mellet del Castillo - `73994056@mail.isil.pe` | `@usuario` | **Actividad 2:** Diseño de la estrategia de copias de seguridad | `02_actividad2_estrategia_backups.sql` | **100%**
| 3 | Nadia Mabel Vinces Asca - `70474181@mail.isil.pe` | `@whitecatador` | **Actividad 3:** Selección del modo de recuperación | `03_actividad3_modo_recuperacion.sql` | **100%**
| 4 | María Fernanda León Catalán - `75443768@mail.isil.pe` | `@serennnn4` | **Actividad 4:** Restauración: Simulación y restauración final | `04_actividad4_restauracion.sql` | **100%**
| 5 | Luigui Alva Sánchez - `48584750@mail.isil.pe` | `@onzo95` | **Actividad 5:** Realización del Repositorio (README.md) | `README.md` | **100%**

### Matriz de participación

Los cinco integrantes participaron en el desarrollo, las pruebas y la exposición.

| Integrante | Programación / scripts | Implementación y documentación | Pruebas y evidencias | Exposición en el video | Participación |
| :--- | :--- | :--- | :--- | :--- | :---: |
| Rodrigo Gómez Carrasco | Script de consultas de diagnóstico | Diagnóstico, riesgos, información a proteger y mapa de componentes | Ejecución de las 10 consultas de diagnóstico | Actividad 1 | ✅ 100% |
| Jean Luc Mellet del Castillo | Script de backups completo, diferencial y de log | Estrategia de copias de seguridad | `RESTORE VERIFYONLY` y consulta de `msdb` | Actividad 2 | ✅ 100% |
| Nadia Mabel Vinces Asca | Script de configuración del modo de recuperación | Cuadro comparativo y decisión justificada | Estado antes y después del cambio a FULL | Actividad 3 | ✅ 100% |
| María Fernanda León Catalán | Script de contingencia y restauración | Simulación del incidente y procedimiento de restauración | Consultas de validación antes, durante y después | Actividad 4 | ✅ 100% |
| Luigui Alva Sánchez | Organización del repositorio | README.md | Revisión del orden de ejecución | Presentación del repositorio | ✅ 100% |

## Descripción:

NovaMarket es una empresa que vende equipos de redes, seguridad, cómputo y energía a personas y empresas. Registra sus clientes, productos, pedidos, detalle de pedidos y pagos en una base de datos Microsoft SQL Server (`PA4_NovaMarket`), que ya cuenta con restricciones de integridad, triggers, funciones y control de acceso por roles desarrollados en la PA4. La empresa depende de esa base para operar todos los días, pero no tiene ninguna copia de seguridad: una falla de hardware o software, un `DELETE`/`UPDATE` incorrecto, un virus o un desastre podrían hacer que pierda sus ventas y cobros.

## Objetivo:

Diseñar e implementar una estrategia de copias de seguridad y recuperación para `PA4_NovaMarket` que permita recuperar la información ante una afectación del servicio, eligiendo el modo de recuperación adecuado y comprobando con una contingencia simulada que la restauración funciona.

## 📁 Archivos del repositorio:

| Orden | Archivo | Contenido |
| :---: | :--- | :--- |
| 1 | `00_base_de_datos.sql` | Crea la base `PA4_NovaMarket` y carga los datos de prueba |
| 2 | `01_actividad1_diagnostico.sql` | Actividad 1: consultas de diagnóstico (solo lectura) |
| 3 | `03_actividad3_modo_recuperacion.sql` | Actividad 3: cambio al modo de recuperación FULL |
| 4 | `02_actividad2_estrategia_backups.sql` | Actividad 2: copias completa, diferencial y de log |
| 5 | `04_actividad4_restauracion.sql` | Actividad 4: contingencia simulada y restauración |

---

## 🛠️ Desarrollo por Actividades:

### Base de Datos

Este script recrea desde cero la base de datos PA4_NovaMarket en SQL Server: primero elimina la base si ya existe (forzando SINGLE_USER con rollback inmediato) y la crea nuevamente; luego define las tablas maestras (Categoria, Proveedor, Producto, Cliente, Empleado) y operativas (Pedido, DetallePedido, Pago) con sus claves primarias, foráneas, unicidad, valores por defecto y validaciones CHECK; a continuación carga datos de prueba (6 categorías, 5 proveedores, 25 productos, 20 clientes, 7 empleados, 45 pedidos de enero a noviembre de 2026, sus líneas de detalle y pagos parciales o totales); y finalmente ejecuta tres consultas de verificación para comprobar el conteo de filas por tabla, el total/pagado/saldo de cada pedido y el estado de stock de los productos.

---

### Actividad 1 · Diagnóstico integral y riesgos organizacionales

Script: `01_actividad1_diagnostico.sql`. Realiza un diagnóstico de solo lectura sobre `PA4_NovaMarket` antes de diseñar la estrategia de copias de seguridad: revisa el estado y modo de recuperación de la base, sus archivos físicos y tamaños, el volumen de filas por tabla, las restricciones de integridad, los objetos programados (triggers, funciones, vistas, procedimientos), los usuarios y roles, los elementos criptográficos, el movimiento mensual de pedidos y pagos, el monto vendido y cobrado, y el historial de respaldos registrados en `msdb`.

#### 1. La base de datos del caso

NovaMarket recibe pedidos por cuatro canales (web, tienda, WhatsApp y teléfono) y cobra en uno o varios pagos. Toda esa operación vive en `PA4_NovaMarket`.

| Tabla | Filas | Qué guarda | Cuánto cambia |
|---|---|---|---|
| Pedido | 45 | Cabecera de cada venta: cliente, vendedor, fecha, estado y canal | Todos los días |
| DetallePedido | 94 | Productos de cada pedido con cantidad, precio de venta y descuento | Todos los días |
| Pago | 36 | Cobros de cada pedido, completos o en partes | Todos los días |
| Producto | 25 | Catálogo con precio de costo, precio de lista y stock | Con cada venta (stock) |
| Cliente | 20 | Personas y empresas, con documento, correo y teléfono | Semanal |
| Empleado | 7 | Personal y su cargo | Rara vez |
| Proveedor | 5 | Empresas que abastecen los productos | Rara vez |
| Categoria | 6 | Clasificación de productos | Rara vez |
| AuditoriaCliente | 0 al inicio | Historial de cambios de ciudad de los clientes (la llena un trigger) | Con cada cambio |

#### 2. Objetos previos y cómo aportan a la solución

| Contenido del curso | Qué hay en la base | Cómo ayuda a proteger la información | Qué no cubre |
|---|---|---|---|
| Modelo físico y restricciones (sesiones 1 a 4) | 8 tablas con PRIMARY KEY, FOREIGN KEY, UNIQUE, CHECK y DEFAULT | Impide datos inválidos: stock negativo, precios en cero, documentos repetidos, estados o canales que no existen. Las FOREIGN KEY no dejan borrar un pedido que tiene detalle o pagos | Un `DELETE` sobre `Pago` o `DetallePedido`, o un `UPDATE` sin `WHERE` que cambie todos los precios, sí pasan porque no violan ninguna restricción |
| Consultas (sesiones 1 a 4) | Consultas de resumen de pedidos, saldos y stock | Sirven para validar el estado de la base antes y después de un incidente | Solo muestran el problema; no lo revierten |
| Triggers (sesión 11) | `trg_Cliente_CambioCiudad` y `trg_Detalle_DescuentaStock` | El primero deja rastro de quién cambió una ciudad y cuándo. El segundo rechaza una venta sin stock y evita que el inventario quede inconsistente | No protegen contra borrados ni contra la pérdida de los archivos de la base |
| Funciones (sesión 12) | `fn_TotalPedido` y `fn_ProductosBajoStock` | Permiten comprobar rápido si los totales y el stock siguen cuadrando después de restaurar | Son de consulta; no recuperan datos |
| Transacciones (sesión 10) | Pruebas con `BEGIN TRAN` / `ROLLBACK` y los triggers que cancelan la operación | Si una operación falla a la mitad se deshace completa | Una transacción ya confirmada con `COMMIT` no se puede deshacer con `ROLLBACK` |
| Seguridad (sesión 13) | Roles `rol_ventas`, `rol_almacen`, `rol_analista_bi` y `db_owner` para la administradora; clave maestra, certificado y clave simétrica | Reduce quién puede dañar datos: ventas tiene `DENY DELETE` en pedidos y pagos, el analista solo lee, almacén no toca precios | La administradora (`db_owner`) puede borrar cualquier cosa. Los logins viven en `master`, no dentro de la base |

El modelo, los triggers y los permisos bajan la probabilidad de que los datos se dañen, pero ninguno permite recuperarlos si el daño ya ocurrió o si se pierde el servidor. Eso solo lo resuelven las copias de seguridad.

#### 3. Información que necesita protección

| Prioridad | Datos | Por qué |
|---|---|---|
| Alta | `Pedido`, `DetallePedido`, `Pago` | Son las ventas y el dinero cobrado. Cambian a diario y no se pueden volver a armar de memoria |
| Alta | `Producto` (sobre todo `Stock`) | El stock se descuenta con cada venta. Si se pierde, no se sabe qué hay en almacén |
| Media | `Cliente`, `AuditoriaCliente` | Datos de contacto y su historial. Cambian poco, pero son necesarios para facturar y atender |
| Baja | `Categoria`, `Proveedor`, `Empleado` | Cambian muy poco y se podrían reconstruir, aunque costaría tiempo |
| Aparte | Clave maestra y certificado | Se respaldan con `BACKUP CERTIFICATE` y `BACKUP MASTER KEY`, no con el backup de la base |
| Aparte | Logins (en `master`) | Un restore de `PA4_NovaMarket` trae los usuarios pero no los logins; en otro servidor habría que volver a crearlos con el script de seguridad |

#### 4. Riesgos identificados

| Riesgo | Ejemplo en NovaMarket | Qué se pierde | Probabilidad | Impacto | ¿Lo cubre algo hoy? |
|---|---|---|---|---|---|
| DELETE o UPDATE incorrecto | Alguien ejecuta `DELETE FROM dbo.Pago` o `UPDATE dbo.Producto SET PrecioLista = 0` sin `WHERE` | Todos los pagos o los precios del catálogo, en un segundo | Alta | Alto | En parte: los roles bloquean a ventas y al analista, pero no a la administradora |
| Falla de hardware | Se daña el disco donde están el `.mdf` y el `.ldf` | La base completa | Media | Muy alto | No |
| Falla de software | Un corte de luz o una actualización deja la base en estado `SUSPECT` o con páginas dañadas | Parte o toda la base | Media | Alto | No |
| Virus o ransomware | Un programa malicioso cifra o borra los archivos del servidor | La base y, si están en el mismo disco, también los backups | Baja | Muy alto | No |
| Desastre | Incendio, inundación o robo del equipo | El servidor y todo lo que tenga dentro | Baja | Muy alto | No |

El riesgo más probable es el error humano con `DELETE` o `UPDATE`. Por eso no alcanza con restaurar la base al último backup: también hace falta poder volver a un momento justo antes del error, para no perder las ventas registradas entre el último respaldo y el incidente. Los riesgos de hardware, virus y desastre piden además guardar copias fuera del disco del servidor.

#### 5. Mapa de componentes SQL Server

```mermaid
flowchart TB
    subgraph SRV["Instancia SQL Server (localhost)"]
        direction TB
        subgraph MASTER["Base master"]
            LOG["Logins: vendedor, almacén, analista, admin"]
        end
        subgraph DB["Base PA4_NovaMarket"]
            direction TB
            T["Tablas: Cliente, Producto, Pedido,<br/>DetallePedido, Pago, Empleado,<br/>Proveedor, Categoria, AuditoriaCliente"]
            R["Restricciones: PK, FK, UNIQUE, CHECK, DEFAULT"]
            TR["Triggers: trg_Cliente_CambioCiudad,<br/>trg_Detalle_DescuentaStock"]
            FN["Funciones: fn_TotalPedido,<br/>fn_ProductosBajoStock"]
            SEG["Usuarios y roles: rol_ventas, rol_almacen,<br/>rol_analista_bi, db_owner"]
            CR["Clave maestra, certificado y clave simétrica"]
        end
        ARCH["Archivos físicos: .mdf (datos) y .ldf (registro de transacciones)"]
    end
    BK["Copias de seguridad (Actividades 2 y 3)"]

    LOG --> SEG
    R --> T
    TR --> T
    FN --> T
    SEG --> T
    CR --> T
    DB --> ARCH
    ARCH --> BK
```

#### 6. Qué necesita la solución

1. Recuperar la base completa si se pierde el servidor o los archivos `.mdf` y `.ldf`.
2. Volver a un momento anterior a un `DELETE` o `UPDATE` incorrecto, perdiendo la menor cantidad posible de ventas.
3. Respaldar con más frecuencia lo que cambia a diario (pedidos, detalle y pagos). Como un backup siempre es de la base completa, eso se traduce en la frecuencia de cada tipo de copia.
4. Guardar las copias fuera del disco del servidor.
5. Respaldar aparte la clave maestra y el certificado, y tener a mano el script de logins.

#### Evidencias de la Actividad 1

Consultas 1 a 4: datos generales de la base, archivos físicos, tablas con su cantidad de filas y restricciones de integridad.

<p align="left"><img src="https://github.com/user-attachments/assets/be671860-a708-4290-932a-99ca7685bce3" alt="Consultas 1 a 4" width="900"></p>

Consultas 4 a 7: restricciones, objetos programados (triggers y funciones), usuarios con sus roles y claves y certificados.

<p align="left"><img src="https://github.com/user-attachments/assets/ef2f6f36-99d7-4188-85f1-d1a79aaf5b2c" alt="Consultas 4 a 7" width="900"></p>

Consultas 7 a 10: claves y certificados, movimiento mensual de pedidos y pagos, total vendido y cobrado, y copias de seguridad registradas. Antes de aplicar la estrategia, la base no tiene ningún backup (`NULL` en la consulta 10).

<p align="left"><img src="https://github.com/user-attachments/assets/cb8f9c02-c905-4e06-af38-74a7fd559cfc" alt="Consultas 7 a 10" width="900"></p>

---

### Actividad 2 · Diseño de la estrategia de copias de seguridad

Script: `02_actividad2_estrategia_backups.sql`. Se ejecuta después de la Actividad 3, porque los backups del log solo existen en el modo FULL.

| Qué se respalda | Tipo de copia | Cuándo | Por qué |
|---|---|---|---|
| Base completa `PA4_NovaMarket` | Completa (`BACKUP DATABASE`) | Una vez al día | Es el punto de partida de cualquier restauración |
| Cambios desde la última completa | Diferencial (`WITH DIFFERENTIAL`) | Cada 4 a 6 horas | Acorta la restauración: se aplica la completa y la última diferencial, sin todo el historial |
| Registro de transacciones | Log (`BACKUP LOG`) | Cada 15 a 30 minutos | Reduce la pérdida de ventas a minutos y permite volver a un momento anterior a un error con `STOPAT` |

Todas las copias usan `CHECKSUM` para verificar las páginas durante la copia y se guardan en `C:\Backups`, que el script crea si no existe. Después se comprueba que cada archivo se pueda leer con `RESTORE VERIFYONLY` y se consulta `msdb.dbo.backupset` para dejar constancia de las copias realizadas. En operación real cada backup del log va en su propio archivo, para no sobrescribir los anteriores y no romper la cadena de restauración.

#### Evidencias de la Actividad 2

Copia completa: SQL Server procesa las páginas de datos y del log y confirma el `BACKUP DATABASE`.

<p align="left"><img src="https://github.com/user-attachments/assets/cac0414b-e126-4087-97cc-6635bba6164f" alt="Copia de seguridad completa" width="900"></p>

Copia del log y verificación: el `BACKUP LOG` termina correctamente y `RESTORE VERIFYONLY` confirma que los tres archivos de respaldo son válidos.

<p align="left"><img src="https://github.com/user-attachments/assets/a1768644-5e81-4409-a8c4-6757b09c4be6" alt="Backup del log y RESTORE VERIFYONLY" width="900"></p>

Registro en `msdb`: las tres copias (completa, diferencial y de log) quedan registradas con su fecha, tamaño y archivo en `C:\Backups`.

<p align="left"><img src="https://github.com/user-attachments/assets/4119c4dc-2f07-4b78-8b95-e45e415f67f9" alt="Copias registradas en msdb" width="900"></p>

---

### Actividad 3 · Selección del modo de recuperación

Script: `03_actividad3_modo_recuperacion.sql`.

#### 1. Cuadro comparativo

| Criterio | Sencilla (SIMPLE) | Registro masivo (BULK_LOGGED) | Completa (FULL) |
|---|---|---|---|
| Registro de transacciones | Se trunca solo en cada checkpoint | Se conserva hasta hacer backup del log | Se conserva hasta hacer backup del log |
| Qué se registra | Todo, pero no se conserva | Operaciones masivas con registro mínimo | Todas las operaciones, de forma completa |
| Backups de log | No se pueden hacer | Sí se pueden hacer | Sí se pueden hacer |
| Punto de recuperación | Solo el momento del último backup | Hasta el último backup del log, pero registra mínimamente operaciones masivas | Cualquier instante (STOPAT) |
| Pérdida posible de datos | Todo lo hecho desde el último backup | Baja, salvo que un fallo ocurra durante una operación masiva | Mínima, hasta el último backup del log |
| Uso típico | Bases de datos de prueba | Cargas masivas | Producción con datos transaccionales críticos |

#### 2. Decisión: recuperación completa (FULL)

- Los datos cambian todo el tiempo, ya que pedidos, pagos y stock se modifican constantemente.
- Transacciones financieras como `Pago` y `DetallePedido` no se pueden reconstruir de memoria, y perder un pago implica reclamos de clientes y descuadres contables.
- Permite recuperar a un instante exacto. Por ejemplo, si alguien ejecuta un `DELETE` o `UPDATE` sin `WHERE` a las 15:42, se restaura hasta las 15:41 con `STOPAT`. Los otros dos modos no lo garantizan igual.
- El modo FULL registra cada transacción en el registro de transacciones, permitiendo restaurar la base de datos a un punto exacto en el tiempo con pérdida de datos nula o mínima.

**¿Por qué no los otros dos?**

- **SIMPLE:** el riesgo de pérdida es inaceptable para un negocio que vende todos los días. Solo lo usaría en un ambiente de pruebas.
- **BULK_LOGGED:** NovaMarket no hace cargas masivas frecuentes. Si hubiera una carga grande puntual, se puede cambiar a BULK_LOGGED solo durante esa ventana y volver a FULL después.

**Implicancias prácticas:**

- Hay que programar backups del log; si no, el archivo `.ldf` crece sin límite.
- Se necesita más espacio en disco para guardar la cadena de backups.
- Cada cierto tiempo hay que probar una restauración. Un backup que nunca se restauró no es una garantía.
- El modo de recuperación FULL requiere un primer backup completo para que opere a su máxima capacidad.

#### Evidencias de la Actividad 3

**Estado ANTES del cambio**

<p align="left"><img src="https://github.com/user-attachments/assets/d9067f5b-7712-4b89-8bb0-2856cc4198c2" alt="Estado antes del cambio" width="900"></p>

**Estado DESPUÉS del cambio**

<p align="left"><img src="https://github.com/user-attachments/assets/a55170d6-fe9f-4436-8038-0ffbc70d5fee" alt="Estado después del cambio" width="900"></p>

---

### Actividad 4 · Contingencia simulada, restauración y verificación

Script: `04_actividad4_restauracion.sql`.

#### Evidencias de la Actividad 4

Una estrategia de copias de seguridad solo resulta válida cuando se comprueba de forma práctica que permite recuperar los datos sin perder integridad. Es por ese motivo que se simuló de manera controlada uno de los riesgos operativos: la modificación masiva errónea mediante una sentencia `UPDATE` sin cláusula `WHERE` sobre la tabla `dbo.Producto`, alterando el campo `PrecioLista` de todos los registros al valor `1.00`.

Se eligió el valor `1.00` y no `0.00` porque el modelo físico de `PA4_NovaMarket` incluye la restricción `CK_Producto_PrecioLista CHECK (PrecioLista > 0)`. De esta manera, el incidente supera la validación de la restricción y representa un error humano realista que afecta directamente la operación comercial.

Para comprobar dicha recuperación, se trabajó el siguiente procedimiento:

A. **Línea base previa al incidente:** Se documentó el estado operativo (`ONLINE`), el modo de recuperación (`FULL`), el conteo de filas de las 8 tablas, las métricas económicas de control (`TotalVendido` y `TotalCobrado`), una muestra de productos y los valores resumen (`COUNT`, `MIN`, `MAX`, `AVG`) de `PrecioLista`.

   <img width="2320" height="1274" alt="image" src="https://github.com/user-attachments/assets/b077341a-1e46-4242-9e61-07f0c361901d" />

   *Etapa inicial: estado general, conteo de filas por tabla y métricas financieras.*

   <img width="2314" height="1197" alt="image" src="https://github.com/user-attachments/assets/c2261c8c-82bc-409b-b082-de681c92946f" />

   *Muestra de control de productos y resumen (`COUNT`, `MIN`, `MAX`, `AVG`) de `PrecioLista`.*

    
B. **Simulación y evidencia del daño:** Se ejecutó el `UPDATE` sin `WHERE` y se consultó nuevamente `dbo.Producto` para demostrar que todos los precios quedaron alterados a `1.00`.

<img width="2307" height="1230" alt="image" src="https://github.com/user-attachments/assets/1beaef9e-9fea-4ce3-b91c-9cc5b3356adb" />

C. **Restauración de la cadena de respaldos (Sesión 15):** Desde la base `master`, se colocó `PA4_NovaMarket` en modo `SINGLE_USER WITH ROLLBACK IMMEDIATE` para cerrar conexiones activas y evitar bloqueos durante la recuperación. A continuación, se aplicaron en orden estricto los tres respaldos generados en la Actividad 2, utilizando `CHECKSUM` para validar la integridad física de cada archivo:
   - `NovaMarket_FULL.bak` con `NORECOVERY, REPLACE`, para restaurar la copia base sobrescribiendo la base afectada y dejarla preparada para los respaldos siguientes.
   - `NovaMarket_DIFF.bak` con `NORECOVERY`, para incorporar los cambios posteriores al respaldo completo sin poner todavía en línea la base de datos.
   - `NovaMarket_LOG.trn` con `RECOVERY`, para aplicar el registro de transacciones y restablecer el estado `ONLINE`.
   - Finalmente, se devolvió el acceso normal mediante `MULTI_USER`.
     
   <img width="2305" height="1176" alt="image" src="https://github.com/user-attachments/assets/d0eaf478-82f3-401e-8f6d-d1f19563fe50" />

D. **Verificación posterior:** Se volvieron a ejecutar las mismas consultas de la línea base para contrastar los resultados, comprobando que los conteos por tabla, `TotalVendido`, `TotalCobrado` y los precios reales de `dbo.Producto` regresaron exactamente a su estado original. Adicionalmente, se consultó `msdb.dbo.restorehistory` como evidencia del servidor de que los tres respaldos (`FULL`, `DIFF` y `LOG`) fueron aplicados correctamente.

Aunque el modo de recuperación `FULL` también habilita la **restauración punto en el tiempo (*Point-in-Time Restore*, Sesión 15)** mediante un respaldo de cola (*tail-log*), en esta prueba controlada no existían transacciones válidas posteriores a `NovaMarket_LOG.trn`. Por esta razón, restaurar directamente la cadena limpia `FULL → DIFF → LOG` constituyó la alternativa más precisa y pertinente, ya que revierte por completo el error simulado y valida el funcionamiento conjunto de la estrategia definida en la Actividad 2.
   <img width="2305" height="1176" alt="image" src="https://github.com/user-attachments/assets/28c3cab1-f628-4002-b275-25b2ee209a75" />


---

## 💡 Solución propuesta:

La solución combina el modo de recuperación completa (FULL) con una cadena de copias completa, diferencial y de log. El modo FULL conserva todas las transacciones en el registro, lo que permite restaurar la base hasta un minuto antes de un error humano; la copia completa es el punto de partida de cualquier restauración, la diferencial acorta el tiempo de recuperación y las copias del log reducen la pérdida de datos a minutos. Los objetos previos del curso complementan la solución: las restricciones y triggers evitan datos inválidos, los roles limitan quién puede borrar información y las consultas y funciones de la PA4 sirven para validar que los datos restaurados están completos.

## 👇 Indicaciones:

Ejecutar los scripts en SSMS, en este orden, con autenticación de Windows sobre la instancia local:

1. `00_base_de_datos.sql`: creando la base y la carga los datos de prueba.
3. `01_actividad1_diagnostico.sql`: diagnóstico (solo consultas).
4. `03_actividad3_modo_recuperacion.sql`: cambia la base a FULL. Va antes que la Actividad 2 porque el modo FULL recién queda activo con el primer backup completo.
5. `02_actividad2_estrategia_backups.sql`: crea la carpeta `C:\Backups` y genera las copias completa, diferencial y de log.
6. `04_actividad4_restauracion.sql`: contingencia simulada y restauración.

## 🎯 Conclusiones:

El proyecto permitió resolver la principal debilidad de NovaMarket, la cual era operar con una base de datos crítica sin respaldos ni plan de recuperación. A partir del diagnóstico inicial, el modo `FULL` y una estrategia que combina copias completas, diferenciales y de log, la empresa ahora puede proteger sus ventas, pagos y stock frente a errores humanos y fallos del sistema.

Además, probar la restauración en la práctica confirmó que el plan sí funciona y permite recuperar la información sin pérdidas. Para llevarlo a un entorno real, solo habría que automatizar los backups del log, guardar las copias fuera del servidor y respaldar aparte las claves, certificados y logins de `master`.


## 📽 Video de exposición

Video público de YouTube: https://youtu.be/LGwOreJ3QVA
