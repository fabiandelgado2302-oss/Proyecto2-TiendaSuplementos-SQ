# Proyecto II: Análisis de un Comercio Electrónico con SQL Server (`TiendaSuplementosDB`)

**Curso:** Introducción al Análisis de Datos (BA1002)  
**Institución:** Tecnológico de Costa Rica (TEC)  
**Integrantes:**
* Fabián Antonio Delgado León (Carné: 2026801688)
* Andrés Alejandro Carrillo Arroyo (Carné: 201716733)
* Ostin José Sánchez Ruiz (Carné: 201822865) 

---

## 1. Descripción del Proyecto
Base de datos relacional en SQL Server para una tienda en línea de suplementos deportivos en Costa Rica (`TiendaSuplementosDB`). El sistema registra catálogos, clientes, carritos persistentes, compras transaccionales con historial de precios/costos, seguimiento de estados de pedido, movimientos de inventario, reseñas verificadas, reportes comerciales (R1–R10) y extracciones analíticas (A1–A5).

Toda la lógica de negocio y extracción se ejecuta mediante **Procedimientos Almacenados (SP)** en T-SQL. Tanto la aplicación en Python como el informe de Power BI consumen únicamente salidas de estos SP.

---

## 2. Estructura de Archivos del Proyecto
* `01_esquema_indices.sql`: Creación de la base de datos `TiendaSuplementosDB`, 16 tablas normalizadas en 3FN, restricciones (`PK`, `FK`, `UNIQUE`, `CHECK`, `DEFAULT`) y 4 índices no agrupados.
* `02_vistas.sql`: Vistas reutilizables (`VW_CATALOGO_PRODUCTOS`, `VW_VENTAS_VALIDAS`, `VW_INVENTARIO_CRITICO`).
* `03_sp_operativos.sql`: Procedimientos almacenados transaccionales y CRUD (`SP_COMPRA_PROCESAR`, `SP_PEDIDO_CAMBIAR_ESTADO`, gestión de carrito, catálogos, inventario y reseñas).
* `04_triggers.sql`: Triggers de auditoría multi-fila en `PRODUCTOS` (`TR_PRODUCTOS_AUDITORIA`) y validación de compra entregada antes de reseñar (`TR_RESENAS_VALIDAR_COMPRA`).
* `05_carga.sql`: Carga reproducible de datos ficticios mediante SP (10 marcas, 10 categorías, 50 productos, 20 clientes, 5 promociones, 30 pedidos distribuidos en varios meses dejando septiembre sin ventas, y 20 reseñas).
* `06_sp_reportes_analitica.sql`: Implementación de los 10 reportes comerciales (`SP_REPORTE_R1` a `R10`) y las 5 extracciones analíticas (`SP_ANALITICA_A1` a `A5`).
* `07_pruebas.sql`: Casos de prueba integrales, validación de errores controlados (`TRY/CATCH` y `THROW`) y ejecución de todos los reportes y extracciones.
* `app.py`: Aplicación web en Python (Streamlit + `pyodbc`) conectada a SQL Server para consultar catálogo, simular carrito/compra y gestionar pedidos.
* `Dashboard.pbix`: Informe en Power BI Desktop conectado en modo **Importar** mediante `EXEC dbo.SP_REPORTE_R4_EVOLUCION_MENSUAL @Anio = 2026`.
* `config.example.ini`: Archivo de ejemplo con parámetros de conexión sin credenciales reales.

---

## 3. Cómo Reconstruir la Base de Datos y Ejecutar Pruebas
1. Abrir **SQL Server Management Studio (SSMS)** y conectarse a la instancia local (`localhost`).
2. Ejecutar los scripts `.sql` en estricto orden numérico:
   1. `01_esquema_indices.sql`
   2. `02_vistas.sql`
   3. `03_sp_operativos.sql`
   4. `04_triggers.sql`
   5. `05_carga.sql`
   6. `06_sp_reportes_analitica.sql`
   7. `07_pruebas.sql`
3. Verificar en la pestaña *Messages* que todos los bloques finalicen con `Commands completed successfully` y que `SP_ANALITICA_A5_CALIDAD_DATOS` reporte `0` incidencias.

---

## 4. Cómo Conectar los Clientes (Python y Power BI)

### Aplicación en Python (Streamlit)
1. Abrir una terminal en la carpeta del proyecto e instalar dependencias:
   ```powershell
   pip install streamlit pyodbc pandas
