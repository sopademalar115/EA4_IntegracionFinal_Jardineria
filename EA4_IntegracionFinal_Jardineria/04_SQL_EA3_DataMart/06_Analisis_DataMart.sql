/* EA3 - ANALISIS DEL DATA MART
   Ejecutar después de 03_Transformar_Cargar_DataMart.sql.
   Los resultados dependen de los datos realmente cargados.
*/
USE DataMart_Jardineria;
GO
SET NOCOUNT ON;

-- 1. Producto más vendido por unidades.
-- Para considerar solo pedidos entregados, descomentar:
-- WHERE ep.Estado = 'Entregado'
SELECT TOP (1) WITH TIES
    p.IdProductoOrigen,
    p.NombreProducto,
    p.Categoria,
    SUM(v.Cantidad) AS UnidadesVendidas,
    SUM(v.ImporteLinea) AS ImporteTotal
FROM dbo.FACT_VENTAS AS v
INNER JOIN dbo.DIM_PRODUCTO AS p
    ON p.ProductoKey = v.ProductoKey
INNER JOIN dbo.DIM_ESTADO_PEDIDO AS ep
    ON ep.EstadoPedidoKey = v.EstadoPedidoKey
GROUP BY p.IdProductoOrigen, p.NombreProducto, p.Categoria
ORDER BY SUM(v.Cantidad) DESC;
GO

-- 2. Producto con mayor importe acumulado.
SELECT TOP (1) WITH TIES
    p.IdProductoOrigen,
    p.NombreProducto,
    p.Categoria,
    SUM(v.Cantidad) AS UnidadesVendidas,
    SUM(v.ImporteLinea) AS ImporteTotal
FROM dbo.FACT_VENTAS AS v
INNER JOIN dbo.DIM_PRODUCTO AS p
    ON p.ProductoKey = v.ProductoKey
GROUP BY p.IdProductoOrigen, p.NombreProducto, p.Categoria
ORDER BY SUM(v.ImporteLinea) DESC;
GO

-- 3. Ventas por categoría y año.
SELECT p.Categoria, f.Anio,
       SUM(v.Cantidad) AS Unidades,
       SUM(v.ImporteLinea) AS ImporteTotal
FROM dbo.FACT_VENTAS AS v
INNER JOIN dbo.DIM_PRODUCTO AS p ON p.ProductoKey = v.ProductoKey
INNER JOIN dbo.DIM_FECHA AS f ON f.FechaKey = v.FechaPedidoKey
GROUP BY p.Categoria, f.Anio
ORDER BY f.Anio, ImporteTotal DESC;
GO

-- 4. Evolución mensual de las ventas.
SELECT f.Anio, f.Mes, f.NombreMes,
       SUM(v.Cantidad) AS Unidades,
       SUM(v.ImporteLinea) AS ImporteTotal
FROM dbo.FACT_VENTAS AS v
INNER JOIN dbo.DIM_FECHA AS f ON f.FechaKey = v.FechaPedidoKey
GROUP BY f.Anio, f.Mes, f.NombreMes
ORDER BY f.Anio, f.Mes;
GO

-- 5. Clientes con mayor importe acumulado.
SELECT TOP (10)
       c.IdClienteOrigen, c.NombreCliente,
       SUM(v.ImporteLinea) AS ImporteTotal,
       SUM(v.Cantidad) AS Unidades
FROM dbo.FACT_VENTAS AS v
INNER JOIN dbo.DIM_CLIENTE AS c ON c.ClienteKey = v.ClienteKey
GROUP BY c.IdClienteOrigen, c.NombreCliente
ORDER BY ImporteTotal DESC;
GO

-- 6. Ventas por representante comercial.
SELECT d.IdEmpleadoOrigen, d.NombreCompleto,
       SUM(v.ImporteLinea) AS ImporteTotal,
       SUM(v.Cantidad) AS Unidades
FROM dbo.FACT_VENTAS AS v
INNER JOIN dbo.DIM_VENDEDOR AS d ON d.VendedorKey = v.VendedorKey
GROUP BY d.IdEmpleadoOrigen, d.NombreCompleto
ORDER BY ImporteTotal DESC;
GO

-- 7. Distribución de líneas por estado del pedido.
SELECT e.Estado,
       COUNT(*) AS NumeroLineas,
       SUM(v.Cantidad) AS Unidades,
       SUM(v.ImporteLinea) AS ImporteTotal
FROM dbo.FACT_VENTAS AS v
INNER JOIN dbo.DIM_ESTADO_PEDIDO AS e ON e.EstadoPedidoKey = v.EstadoPedidoKey
GROUP BY e.Estado
ORDER BY NumeroLineas DESC;
GO
