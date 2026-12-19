# 📊 4606 | Evaluación Integral - NovaMarket

ISIL - Evaluación Integral de Programación Avanzada de Base de Datos · Microsoft SQL Server

* Sesiones 14 y 15 (Prioritario)
* Sesiones 1 y 13 (Integración pertinente)

## 👥 Integrantes:

| N° | Integrantes | Usuario GitHub | Actividad | Archivos | Participación
| :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | `nombre y correo` | `@usuario1` | **Actividad 1** --Nombre de la actividad--   | `...` | **--** 
| 2 | `nombre y correo` | `@usuario2` | **Actividad 2** --Nombre de la actividad--   | `...` | **--** 
| 3 | `nombre y correo` | `@usuario3` | **Actividad 3** --Nombre de la actividad--   | `...` | **--** 
| 4 | María Fernanda León Catalán - `75443768@mail.isil.pe` | `@serennnn4` | **Actividad 4:** Restauración: Simulación y restauración final  | `...` | **100%** 
| 5 | Luigui Alva Sánchez - `48584750@mail.isil.pe` | `@onzo95` | **Actividad 5:** Realización del Repositorio (README.md)   | `...` | **100%** 

## Descripción:

## Objetivo:


---


## 🛠️ Desarrollo por Actividades:
**Base de Datos:** Este script recrea desde cero la base de datos PA4_NovaMarket en SQL Server para las prácticas de la PA4: primero elimina la base si ya existe (forzando SINGLE_USER con rollback inmediato) y la crea nuevamente; luego define las tablas maestras (Categoria, Proveedor, Producto, Cliente, Empleado) y operativas (Pedido, DetallePedido, Pago) con sus claves primarias, foráneas, unicidad, valores por defecto y validaciones CHECK; a continuación carga datos de prueba (6 categorías, 5 proveedores, 25 productos, 20 clientes, 7 empleados, 45 pedidos de enero a noviembre de 2026, sus líneas de detalle y pagos parciales o totales); y finalmente ejecuta tres consultas de verificación para comprobar el conteo de filas por tabla, el total/pagado/saldo de cada pedido y el estado de stock de los productos.

**Actividad 1:** Realiza un diagnóstico integral de solo lectura y evaluación de riesgos sobre la base de datos PA4_NovaMarket antes de diseñar la estrategia de copias de seguridad, sin modificar datos ni objetos: revisa el estado y modelo de recuperación de la base, sus archivos físicos y tamaños, el volumen de filas por tabla, las restricciones de integridad, los objetos programados del servidor (triggers, funciones, vistas, procedimientos), los usuarios y roles usr_%, los elementos criptográficos (claves simétricas y certificados que deben respaldarse aparte), el movimiento mensual de pedidos y pagos, el monto financiero expuesto (total vendido vs. total cobrado) y el historial de respaldos registrados en msdb.




## 💡 Solución propuesta:


## 👇 Indicaciones:


## 📸 Evidencias:
Actividad 1: Diagnóstico integral y riesgos.
Consultas de diagnóstico: Describen la base, sus datos, sus
objetos y su seguridad antes de diseñar la estrategia de copias
de seguridad. No modifican nada.

<p align="left">
  <img src="Captura de pantalla (64).png" alt="Consulta1" width="1038" height="1268">
</p>

<p align="left">
  <img src="Captura de pantalla (66).png" alt="Consulta2-3" width="1038" height="1268">
</p>

<p align="left">
  <img src="Captura de pantalla (67).png" alt="Consulta4-5" width="1038" height="1268">
</p>

<p align="left">
  <img src="Captura de pantalla (68).png" alt="Consulta6-7" width="1038" height="1268">
</p>

<p align="left">
  <img src="consultas.png" alt="Consulta8-9-10" width="900" height="1150">
</p>

<p align="left">
  <img src="Captura de pantalla (69).png" alt="Consulta8-resultado" width="800" height="1050">
</p>

<p align="left">
  <img src="Captura de pantalla (71).png" alt="Consulta8,9,10-resultado" width="800" height="1050">
</p>


## 🎯 Conclusiones:


## 📽 Video de exposición

Video de exposición en YouTube: https://youtu.be/kfltk587WuA
