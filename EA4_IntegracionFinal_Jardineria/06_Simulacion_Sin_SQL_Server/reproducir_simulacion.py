# Reproduce la base SQLite de demostración incluida en el ZIP.
# La base ya está creada; este archivo documenta la tecnología utilizada.
import sqlite3
con = sqlite3.connect("Jardineria_SIMULACION.sqlite")
for tabla in ["staging_detalle_pedido", "dim_cliente", "dim_producto", "fact_ventas"]:
    print(tabla, con.execute(f"SELECT COUNT(*) FROM {tabla}").fetchone()[0])
print("Importe total", con.execute("SELECT ROUND(SUM(importe_linea),2) FROM fact_ventas").fetchone()[0])
con.close()
