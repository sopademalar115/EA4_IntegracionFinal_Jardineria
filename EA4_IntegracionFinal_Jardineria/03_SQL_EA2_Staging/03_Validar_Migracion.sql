/*
EA2 - Validación de migración
Los conteos de origen se basan en el script entregado. Los conteos de Staging
deben coincidir cuando la base de origen esté correctamente cargada.
*/
USE Staging_Jardineria;
GO
SELECT 'oficina' AS Tabla, (SELECT COUNT(*) FROM jardineria.dbo.oficina) AS Origen,
       (SELECT COUNT(*) FROM dbo.oficina) AS Staging
UNION ALL SELECT 'empleado',(SELECT COUNT(*) FROM jardineria.dbo.empleado),(SELECT COUNT(*) FROM dbo.empleado)
UNION ALL SELECT 'Categoria_producto',(SELECT COUNT(*) FROM jardineria.dbo.Categoria_producto),(SELECT COUNT(*) FROM dbo.Categoria_producto)
UNION ALL SELECT 'cliente',(SELECT COUNT(*) FROM jardineria.dbo.cliente),(SELECT COUNT(*) FROM dbo.cliente)
UNION ALL SELECT 'pedido',(SELECT COUNT(*) FROM jardineria.dbo.pedido),(SELECT COUNT(*) FROM dbo.pedido)
UNION ALL SELECT 'producto',(SELECT COUNT(*) FROM jardineria.dbo.producto),(SELECT COUNT(*) FROM dbo.producto)
UNION ALL SELECT 'detalle_pedido',(SELECT COUNT(*) FROM jardineria.dbo.detalle_pedido),(SELECT COUNT(*) FROM dbo.detalle_pedido)
UNION ALL SELECT 'pago',(SELECT COUNT(*) FROM jardineria.dbo.pago),(SELECT COUNT(*) FROM dbo.pago);
GO

-- Revisión de valores nulos en columnas clave de Staging
SELECT 'oficina' AS Tabla, COUNT(*) AS RegistrosConClaveNula FROM dbo.oficina WHERE ID_oficina IS NULL
UNION ALL SELECT 'empleado', COUNT(*) FROM dbo.empleado WHERE ID_empleado IS NULL
UNION ALL SELECT 'Categoria_producto', COUNT(*) FROM dbo.Categoria_producto WHERE Id_Categoria IS NULL
UNION ALL SELECT 'cliente', COUNT(*) FROM dbo.cliente WHERE ID_cliente IS NULL
UNION ALL SELECT 'pedido', COUNT(*) FROM dbo.pedido WHERE ID_pedido IS NULL
UNION ALL SELECT 'producto', COUNT(*) FROM dbo.producto WHERE ID_producto IS NULL;
GO

-- Registros de detalle sin pedido o producto correspondiente en origen
SELECT d.*
FROM dbo.detalle_pedido d
LEFT JOIN dbo.pedido p ON p.ID_pedido = d.ID_pedido
LEFT JOIN dbo.producto pr ON pr.ID_producto = d.ID_producto
WHERE p.ID_pedido IS NULL OR pr.ID_producto IS NULL;
GO
