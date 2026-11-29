/* EA3 - EXTRACCION: Jardineria -> Staging_Jardineria
   Motor: SQL Server. Ejecutar con acceso a ambas bases.
   Actualiza el contenido de Staging; no modifica la base transaccional de origen.
*/
USE Staging_Jardineria;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRY
    BEGIN TRANSACTION;
 
    -- Staging no debe conservar filas de una ejecución anterior.
    DELETE FROM dbo.detalle_pedido;
    DELETE FROM dbo.pago;
    DELETE FROM dbo.pedido;
    DELETE FROM dbo.producto;
    DELETE FROM dbo.cliente;
    DELETE FROM dbo.empleado;
    DELETE FROM dbo.Categoria_producto;
    DELETE FROM dbo.oficina;
 
    -- Se activa IDENTITY_INSERT por precaución: SELECT INTO puede conservar
    -- la propiedad IDENTITY de las columnas originales en algunas tablas.
    SET IDENTITY_INSERT dbo.oficina ON;
    INSERT dbo.oficina (ID_oficina, Descripcion, ciudad, pais, region, codigo_postal, telefono, linea_direccion1, linea_direccion2, FechaCarga)
    SELECT ID_oficina, Descripcion, ciudad, pais, region, codigo_postal, telefono, linea_direccion1, linea_direccion2, SYSDATETIME()
    FROM jardineria.dbo.oficina;
    SET IDENTITY_INSERT dbo.oficina OFF;
 
    SET IDENTITY_INSERT dbo.empleado ON;
    INSERT dbo.empleado (ID_empleado, nombre, apellido1, apellido2, extension, email, ID_oficina, ID_jefe, puesto, FechaCarga)
    SELECT ID_empleado, nombre, apellido1, apellido2, extension, email, ID_oficina, ID_jefe, puesto, SYSDATETIME()
    FROM jardineria.dbo.empleado;
    SET IDENTITY_INSERT dbo.empleado OFF;
 
    SET IDENTITY_INSERT dbo.Categoria_producto ON;
    INSERT dbo.Categoria_producto (Id_Categoria, Desc_Categoria, descripcion_texto, descripcion_html, imagen, FechaCarga)
    SELECT Id_Categoria, Desc_Categoria, descripcion_texto, descripcion_html, imagen, SYSDATETIME()
    FROM jardineria.dbo.Categoria_producto;
    SET IDENTITY_INSERT dbo.Categoria_producto OFF;
 
    SET IDENTITY_INSERT dbo.cliente ON;
    INSERT dbo.cliente (ID_cliente, nombre_cliente, nombre_contacto, apellido_contacto, telefono, fax, linea_direccion1, linea_direccion2, ciudad, region, pais, codigo_postal, ID_empleado_rep_ventas, limite_credito, FechaCarga)
    SELECT ID_cliente, nombre_cliente, nombre_contacto, apellido_contacto, telefono, fax, linea_direccion1, linea_direccion2, ciudad, region, pais, codigo_postal, ID_empleado_rep_ventas, limite_credito, SYSDATETIME()
    FROM jardineria.dbo.cliente;
    SET IDENTITY_INSERT dbo.cliente OFF;
 
    SET IDENTITY_INSERT dbo.pedido ON;
    INSERT dbo.pedido (ID_pedido, fecha_pedido, fecha_esperada, fecha_entrega, estado, comentarios, ID_cliente, FechaCarga)
    SELECT ID_pedido, fecha_pedido, fecha_esperada, fecha_entrega, estado, comentarios, ID_cliente, SYSDATETIME()
    FROM jardineria.dbo.pedido;
    SET IDENTITY_INSERT dbo.pedido OFF;
 
    INSERT dbo.producto (ID_producto, nombre, Categoria, dimensiones, proveedor, descripcion, cantidad_en_stock, precio_venta, precio_proveedor, FechaCarga)
    SELECT ID_producto, nombre, Categoria, dimensiones, proveedor, descripcion, cantidad_en_stock, precio_venta, precio_proveedor, SYSDATETIME()
    FROM jardineria.dbo.producto;
 
    INSERT dbo.detalle_pedido (ID_pedido, ID_producto, cantidad, precio_unidad, numero_linea, FechaCarga)
    SELECT ID_pedido, ID_producto, cantidad, precio_unidad, numero_linea, SYSDATETIME()
    FROM jardineria.dbo.detalle_pedido;
 
    INSERT dbo.pago (ID_cliente, forma_pago, id_transaccion, fecha_pago, total, FechaCarga)
    SELECT ID_cliente, forma_pago, id_transaccion, fecha_pago, total, SYSDATETIME()
    FROM jardineria.dbo.pago;
 
    COMMIT;
    PRINT 'Extracción a Staging finalizada.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    -- Si una tabla no es IDENTITY, el SET IDENTITY_INSERT ON dará error.
    -- En ese caso, quitar los SET ON/OFF de esa tabla y volver a ejecutar.
    THROW;
END CATCH;
GO
