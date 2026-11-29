/* EA3 - TRANSFORMACION Y CARGA
   Requiere: Jardineria y Staging_Jardineria cargadas; ejecutar antes 02_Crear_DataMart.sql.
   Estrategia: recarga completa controlada (hechos y dimensiones), conservando las claves sustitutas.
*/
USE DataMart_Jardineria;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRY
    BEGIN TRANSACTION;
 
    -- La tabla de hechos se elimina primero por sus claves foráneas.
    DELETE FROM dbo.FACT_VENTAS;
    DELETE FROM dbo.DIM_ESTADO_PEDIDO;
    DELETE FROM dbo.DIM_VENDEDOR;
    DELETE FROM dbo.DIM_PRODUCTO;
    DELETE FROM dbo.DIM_CLIENTE;
    DELETE FROM dbo.DIM_FECHA;
 
    -- Dimensión de fechas: incluye las tres fechas del pedido y una fila desconocida.
    INSERT dbo.DIM_FECHA (FechaKey, Fecha, Dia, Mes, NombreMes, Trimestre, Anio)
    VALUES (19000101, '19000101', 1, 1, 'Desconocido', 1, 1900);
 
    ;WITH Fechas AS (
        SELECT CAST(fecha_pedido AS DATE) AS Fecha FROM Staging_Jardineria.dbo.pedido WHERE fecha_pedido IS NOT NULL
        UNION SELECT CAST(fecha_esperada AS DATE) FROM Staging_Jardineria.dbo.pedido WHERE fecha_esperada IS NOT NULL
        UNION SELECT CAST(fecha_entrega AS DATE) FROM Staging_Jardineria.dbo.pedido WHERE fecha_entrega IS NOT NULL
    ), Rango AS (
        SELECT MIN(Fecha) AS FechaMin, MAX(Fecha) AS FechaMax FROM Fechas
    ), Calendario AS (
        SELECT FechaMin AS Fecha FROM Rango WHERE FechaMin IS NOT NULL
        UNION ALL
        SELECT DATEADD(DAY,1,c.Fecha) FROM Calendario c CROSS JOIN Rango r WHERE c.Fecha < r.FechaMax
    )
    INSERT dbo.DIM_FECHA (FechaKey, Fecha, Dia, Mes, NombreMes, Trimestre, Anio)
    SELECT CONVERT(INT, CONVERT(CHAR(8), Fecha, 112)), Fecha,
           DAY(Fecha), MONTH(Fecha),
           CASE MONTH(Fecha)
             WHEN 1 THEN 'Enero' WHEN 2 THEN 'Febrero' WHEN 3 THEN 'Marzo'
             WHEN 4 THEN 'Abril' WHEN 5 THEN 'Mayo' WHEN 6 THEN 'Junio'
             WHEN 7 THEN 'Julio' WHEN 8 THEN 'Agosto' WHEN 9 THEN 'Septiembre'
             WHEN 10 THEN 'Octubre' WHEN 11 THEN 'Noviembre' ELSE 'Diciembre' END,
           DATEPART(QUARTER,Fecha), YEAR(Fecha)
    FROM Calendario
    WHERE CONVERT(INT, CONVERT(CHAR(8), Fecha, 112)) <> 19000101
    OPTION (MAXRECURSION 0);
 
    -- Miembros desconocidos con clave sustituta 0.
    SET IDENTITY_INSERT dbo.DIM_CLIENTE ON;
    INSERT dbo.DIM_CLIENTE (ClienteKey, IdClienteOrigen, NombreCliente, NombreContacto, ApellidoContacto, Ciudad, Region, Pais, CodigoPostal)
    VALUES (0, -1, 'Cliente desconocido', NULL, NULL, 'Desconocido', NULL, NULL, NULL);
    SET IDENTITY_INSERT dbo.DIM_CLIENTE OFF;
 
    INSERT dbo.DIM_CLIENTE (IdClienteOrigen, NombreCliente, NombreContacto, ApellidoContacto, Ciudad, Region, Pais, CodigoPostal)
    SELECT c.ID_cliente, LEFT(LTRIM(RTRIM(COALESCE(c.nombre_cliente,'Sin nombre'))),100),
           NULLIF(LEFT(LTRIM(RTRIM(c.nombre_contacto)),60),''),
           NULLIF(LEFT(LTRIM(RTRIM(c.apellido_contacto)),60),''),
           NULLIF(LEFT(LTRIM(RTRIM(c.ciudad)),50),''), NULLIF(LEFT(LTRIM(RTRIM(c.region)),50),''),
           NULLIF(LEFT(LTRIM(RTRIM(c.pais)),50),''), NULLIF(LEFT(LTRIM(RTRIM(c.codigo_postal)),10),'')
    FROM Staging_Jardineria.dbo.cliente c;
 
    SET IDENTITY_INSERT dbo.DIM_PRODUCTO ON;
    INSERT dbo.DIM_PRODUCTO (ProductoKey, IdProductoOrigen, CodigoProducto, NombreProducto, Categoria, Proveedor, Dimensiones, PrecioVentaActual)
    VALUES (0, -1, NULL, 'Producto desconocido', 'Sin categoría', NULL, NULL, NULL);
    SET IDENTITY_INSERT dbo.DIM_PRODUCTO OFF;
 
    /* En el modelo de origen Categoria es un identificador INT relacionado con
       Categoria_producto.Id_Categoria. Se conserva la categoría descriptiva por JOIN.
       TRY_CONVERT permite detectar valores no numéricos sin detener la consulta. */
    INSERT dbo.DIM_PRODUCTO (IdProductoOrigen, CodigoProducto, NombreProducto, Categoria, Proveedor, Dimensiones, PrecioVentaActual)
    SELECT p.ID_producto, LEFT(CONVERT(VARCHAR(15),p.ID_producto),15),
           LEFT(LTRIM(RTRIM(COALESCE(p.nombre,'Sin nombre'))),70),
           LEFT(COALESCE(cp.Desc_Categoria,'Sin categoría'),50),
           NULLIF(LEFT(LTRIM(RTRIM(p.proveedor)),50),''),
           NULLIF(LEFT(LTRIM(RTRIM(p.dimensiones)),25),''),
           TRY_CONVERT(DECIMAL(15,2),p.precio_venta)
    FROM Staging_Jardineria.dbo.producto p
    LEFT JOIN Staging_Jardineria.dbo.Categoria_producto cp
      ON cp.Id_Categoria = TRY_CONVERT(INT,p.Categoria);
 
    SET IDENTITY_INSERT dbo.DIM_VENDEDOR ON;
    INSERT dbo.DIM_VENDEDOR (VendedorKey, IdEmpleadoOrigen, NombreCompleto, Puesto, Oficina, CiudadOficina, PaisOficina, RegionOficina)
    VALUES (0, -1, 'Vendedor desconocido', NULL, NULL, 'Desconocido', NULL, NULL);
    SET IDENTITY_INSERT dbo.DIM_VENDEDOR OFF;
 
    INSERT dbo.DIM_VENDEDOR (IdEmpleadoOrigen, NombreCompleto, Puesto, Oficina, CiudadOficina, PaisOficina, RegionOficina)
    SELECT DISTINCT e.ID_empleado,
           LEFT(LTRIM(RTRIM(CONCAT(COALESCE(e.nombre,''),' ',COALESCE(e.apellido1,''),' ',COALESCE(e.apellido2,'')))),152),
           LEFT(e.puesto,50), LEFT(CONVERT(VARCHAR(10),o.ID_oficina),10),
           LEFT(o.ciudad,30), LEFT(o.pais,50), LEFT(o.region,50)
    FROM Staging_Jardineria.dbo.empleado e
    LEFT JOIN Staging_Jardineria.dbo.oficina o ON o.ID_oficina=e.ID_oficina
    WHERE EXISTS (SELECT 1 FROM Staging_Jardineria.dbo.cliente c WHERE c.ID_empleado_rep_ventas=e.ID_empleado);
 
    SET IDENTITY_INSERT dbo.DIM_ESTADO_PEDIDO ON;
    INSERT dbo.DIM_ESTADO_PEDIDO (EstadoPedidoKey, Estado) VALUES (0,'Desconocido');
    SET IDENTITY_INSERT dbo.DIM_ESTADO_PEDIDO OFF;
 
    INSERT dbo.DIM_ESTADO_PEDIDO (Estado)
    SELECT DISTINCT LEFT(LTRIM(RTRIM(COALESCE(estado,'Desconocido'))),15)
    FROM Staging_Jardineria.dbo.pedido
    WHERE NULLIF(LTRIM(RTRIM(estado)),'') IS NOT NULL;
 
    -- Hechos: una fila por cada detalle de pedido. Pagos no se mezclan con ventas:
    -- el origen no contiene ID_pedido en pago, según el análisis del modelo estrella.
    INSERT dbo.FACT_VENTAS
       (FechaPedidoKey, FechaEsperadaKey, FechaEntregaKey, ClienteKey, ProductoKey, VendedorKey,
        EstadoPedidoKey, IdPedidoOrigen, NumeroLinea, Cantidad, PrecioUnidad, ImporteLinea)
    SELECT
       COALESCE(fp.FechaKey,19000101), COALESCE(fe.FechaKey,19000101), fd.FechaKey,
       COALESCE(dc.ClienteKey,0), COALESCE(dp.ProductoKey,0), COALESCE(dv.VendedorKey,0),
       COALESCE(de.EstadoPedidoKey,0), pe.ID_pedido, det.numero_linea,
       COALESCE(det.cantidad,0), COALESCE(TRY_CONVERT(DECIMAL(15,2),det.precio_unidad),0),
       CONVERT(DECIMAL(17,2),COALESCE(det.cantidad,0) * COALESCE(TRY_CONVERT(DECIMAL(15,2),det.precio_unidad),0))
    FROM Staging_Jardineria.dbo.detalle_pedido det
    INNER JOIN Staging_Jardineria.dbo.pedido pe ON pe.ID_pedido=det.ID_pedido
    LEFT JOIN Staging_Jardineria.dbo.cliente c ON c.ID_cliente=pe.ID_cliente
    LEFT JOIN dbo.DIM_CLIENTE dc ON dc.IdClienteOrigen=c.ID_cliente
    LEFT JOIN dbo.DIM_PRODUCTO dp ON dp.IdProductoOrigen=det.ID_producto
    LEFT JOIN dbo.DIM_VENDEDOR dv ON dv.IdEmpleadoOrigen=c.ID_empleado_rep_ventas
    LEFT JOIN dbo.DIM_ESTADO_PEDIDO de ON de.Estado=LEFT(LTRIM(RTRIM(COALESCE(pe.estado,'Desconocido'))),15)
    LEFT JOIN dbo.DIM_FECHA fp ON fp.Fecha=CAST(pe.fecha_pedido AS DATE)
    LEFT JOIN dbo.DIM_FECHA fe ON fe.Fecha=CAST(pe.fecha_esperada AS DATE)
    LEFT JOIN dbo.DIM_FECHA fd ON fd.Fecha=CAST(pe.fecha_entrega AS DATE);
 
    COMMIT;
    PRINT 'Transformación y carga del Data Mart finalizadas.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    THROW;
END CATCH;
GO
