/* EA3 - VALIDACION DE STAGING Y DATA MART */
SET NOCOUNT ON;
 
-- A. Comparación de cantidades entre origen y Staging.
SELECT 'oficina' Tabla,(SELECT COUNT(*) FROM jardineria.dbo.oficina) Origen,(SELECT COUNT(*) FROM Staging_Jardineria.dbo.oficina) Staging
UNION ALL SELECT 'empleado',(SELECT COUNT(*) FROM jardineria.dbo.empleado),(SELECT COUNT(*) FROM Staging_Jardineria.dbo.empleado)
UNION ALL SELECT 'Categoria_producto',(SELECT COUNT(*) FROM jardineria.dbo.Categoria_producto),(SELECT COUNT(*) FROM Staging_Jardineria.dbo.Categoria_producto)
UNION ALL SELECT 'cliente',(SELECT COUNT(*) FROM jardineria.dbo.cliente),(SELECT COUNT(*) FROM Staging_Jardineria.dbo.cliente)
UNION ALL SELECT 'pedido',(SELECT COUNT(*) FROM jardineria.dbo.pedido),(SELECT COUNT(*) FROM Staging_Jardineria.dbo.pedido)
UNION ALL SELECT 'producto',(SELECT COUNT(*) FROM jardineria.dbo.producto),(SELECT COUNT(*) FROM Staging_Jardineria.dbo.producto)
UNION ALL SELECT 'detalle_pedido',(SELECT COUNT(*) FROM jardineria.dbo.detalle_pedido),(SELECT COUNT(*) FROM Staging_Jardineria.dbo.detalle_pedido)
UNION ALL SELECT 'pago',(SELECT COUNT(*) FROM jardineria.dbo.pago),(SELECT COUNT(*) FROM Staging_Jardineria.dbo.pago);
 
-- B. Conteo de dimensiones y hechos.
USE DataMart_Jardineria;
SELECT 'DIM_FECHA' Tabla,COUNT(*) Registros FROM dbo.DIM_FECHA
UNION ALL SELECT 'DIM_CLIENTE',COUNT(*) FROM dbo.DIM_CLIENTE
UNION ALL SELECT 'DIM_PRODUCTO',COUNT(*) FROM dbo.DIM_PRODUCTO
UNION ALL SELECT 'DIM_VENDEDOR',COUNT(*) FROM dbo.DIM_VENDEDOR
UNION ALL SELECT 'DIM_ESTADO_PEDIDO',COUNT(*) FROM dbo.DIM_ESTADO_PEDIDO
UNION ALL SELECT 'FACT_VENTAS',COUNT(*) FROM dbo.FACT_VENTAS;
 
-- C. Comprobación de integridad referencial: cada consulta debe devolver 0.
SELECT 'FechaPedido sin dimensión' Prueba,COUNT(*) Errores FROM dbo.FACT_VENTAS f LEFT JOIN dbo.DIM_FECHA d ON d.FechaKey=f.FechaPedidoKey WHERE d.FechaKey IS NULL
UNION ALL SELECT 'Cliente sin dimensión',COUNT(*) FROM dbo.FACT_VENTAS f LEFT JOIN dbo.DIM_CLIENTE d ON d.ClienteKey=f.ClienteKey WHERE d.ClienteKey IS NULL
UNION ALL SELECT 'Producto sin dimensión',COUNT(*) FROM dbo.FACT_VENTAS f LEFT JOIN dbo.DIM_PRODUCTO d ON d.ProductoKey=f.ProductoKey WHERE d.ProductoKey IS NULL
UNION ALL SELECT 'Vendedor sin dimensión',COUNT(*) FROM dbo.FACT_VENTAS f LEFT JOIN dbo.DIM_VENDEDOR d ON d.VendedorKey=f.VendedorKey WHERE d.VendedorKey IS NULL
UNION ALL SELECT 'Estado sin dimensión',COUNT(*) FROM dbo.FACT_VENTAS f LEFT JOIN dbo.DIM_ESTADO_PEDIDO d ON d.EstadoPedidoKey=f.EstadoPedidoKey WHERE d.EstadoPedidoKey IS NULL;
 
-- D. Recalcular la medida para detectar diferencias.
SELECT COUNT(*) AS LineasConImporteIncorrecto
FROM dbo.FACT_VENTAS
WHERE ImporteLinea <> CONVERT(DECIMAL(17,2),Cantidad * PrecioUnidad);
 
-- E. Indicadores de ejemplo por categoría y año.
SELECT p.Categoria, f.Anio, SUM(v.Cantidad) Unidades, SUM(v.ImporteLinea) ImporteTotal
FROM dbo.FACT_VENTAS v
JOIN dbo.DIM_PRODUCTO p ON p.ProductoKey=v.ProductoKey
JOIN dbo.DIM_FECHA f ON f.FechaKey=v.FechaPedidoKey
GROUP BY p.Categoria,f.Anio
ORDER BY f.Anio,p.Categoria;
GO
