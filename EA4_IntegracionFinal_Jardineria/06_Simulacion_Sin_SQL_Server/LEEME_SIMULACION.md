# Simulación del proceso ETL sin SQL Server

**Aviso:** esta demostración fue ejecutada localmente con SQLite y Python, no con Microsoft SQL Server. Los registros son ficticios y no provienen de la base oficial Jardinería. Las imágenes están marcadas como simulación.

## Qué incluye
- `Jardineria_SIMULACION.sqlite`: base de datos reproducible de muestra.
- `datos/*.csv`: dimensiones, tabla de hechos y resumen.
- `evidencias/*.png`: paneles ilustrativos generados a partir de la simulación.
- `RESULTADO_SIMULACION.txt`: métricas obtenidas en esta ejecución local.

## Resultado calculado
- Filas de detalle/factura: 7
- Importe total: $285.70
- Diferencias de cálculo: 0
- Referencias huérfanas: 0
- Duplicados pedido-línea: 0

## Reproducibilidad
Abrir el archivo SQLite con DB Browser for SQLite o ejecutar el script Python de demostración. No equivale a ejecutar los scripts T-SQL de las carpetas EA2/EA3.
