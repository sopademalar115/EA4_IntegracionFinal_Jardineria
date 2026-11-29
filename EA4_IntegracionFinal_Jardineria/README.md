# EA4 — Integración final Jardinería

Proyecto organizado con informes EA2/EA3, scripts T-SQL originales y una simulación didáctica ejecutable sin SQL Server.

## Estructura
- `01_Informes`: informes de EA2 y EA3.
- `02_Modelo_y_Documentacion`: modelo estrella y granularidad.
- `03_SQL_EA2_Staging`: scripts T-SQL originales de Staging.
- `04_SQL_EA3_DataMart`: extracción, creación, carga, validación, backup y análisis T-SQL originales.
- `05_Calidad_Datos`: notas de pruebas.
- `06_Simulacion_Sin_SQL_Server`: SQLite, CSV y paneles ilustrativos con datos ficticios.
- `07_Evidencias_Codigo`: capturas de código de los archivos EA3 originales; no son capturas de resultados.

## Importante para la entrega
La simulación se ejecutó con SQLite/Python, **no en Microsoft SQL Server**. Por tanto, no se afirma que los scripts T-SQL hayan sido ejecutados. No se incluyen respaldos `.bak` reales. Las capturas de la simulación están rotuladas como simuladas.

## Orden T-SQL si posteriormente se dispone de SQL Server
1. Base origen `jardineria` disponible y cargada.
2. `03_SQL_EA2_Staging/01_Crear_Staging.sql`
3. `03_SQL_EA2_Staging/02_Migrar_Datos.sql`
4. `03_SQL_EA2_Staging/03_Validar_Migracion.sql`
5. `04_SQL_EA3_DataMart/01_Extraccion_Staging.sql`
6. `04_SQL_EA3_DataMart/02_Crear_DataMart.sql`
7. `04_SQL_EA3_DataMart/03_Transformar_Cargar_DataMart.sql`
8. `04_SQL_EA3_DataMart/04_Validar_DataMart.sql` y `06_Analisis_DataMart.sql`
9. Scripts de backup tras ajustar las rutas y permisos.
