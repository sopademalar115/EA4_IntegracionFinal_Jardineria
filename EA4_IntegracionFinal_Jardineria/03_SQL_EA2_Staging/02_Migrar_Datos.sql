/*
EA2 - Migración de Jardinería hacia Staging_Jardineria
Se conserva la estructura de las ocho tablas y se agrega FechaCarga.
Ejecutar después de 01_Crear_Staging.sql.
*/
USE Staging_Jardineria;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.[oficina] ([ID_oficina], [Descripcion], [ciudad], [pais], [region], [codigo_postal], [telefono], [linea_direccion1], [linea_direccion2], [FechaCarga])
    SELECT s.[ID_oficina], s.[Descripcion], s.[ciudad], s.[pais], s.[region], s.[codigo_postal], s.[telefono], s.[linea_direccion1], s.[linea_direccion2], SYSDATETIME()
    FROM jardineria.dbo.[oficina] AS s;

    INSERT INTO dbo.[empleado] ([ID_empleado], [nombre], [apellido1], [apellido2], [extension], [email], [ID_oficina], [ID_jefe], [puesto], [FechaCarga])
    SELECT s.[ID_empleado], s.[nombre], s.[apellido1], s.[apellido2], s.[extension], s.[email], s.[ID_oficina], s.[ID_jefe], s.[puesto], SYSDATETIME()
    FROM jardineria.dbo.[empleado] AS s;

    INSERT INTO dbo.[Categoria_producto] ([Id_Categoria], [Desc_Categoria], [descripcion_texto], [descripcion_html], [imagen], [FechaCarga])
    SELECT s.[Id_Categoria], s.[Desc_Categoria], s.[descripcion_texto], s.[descripcion_html], s.[imagen], SYSDATETIME()
    FROM jardineria.dbo.[Categoria_producto] AS s;

    INSERT INTO dbo.[cliente] ([ID_cliente], [nombre_cliente], [nombre_contacto], [apellido_contacto], [telefono], [fax], [linea_direccion1], [linea_direccion2], [ciudad], [region], [pais], [codigo_postal], [ID_empleado_rep_ventas], [limite_credito], [FechaCarga])
    SELECT s.[ID_cliente], s.[nombre_cliente], s.[nombre_contacto], s.[apellido_contacto], s.[telefono], s.[fax], s.[linea_direccion1], s.[linea_direccion2], s.[ciudad], s.[region], s.[pais], s.[codigo_postal], s.[ID_empleado_rep_ventas], s.[limite_credito], SYSDATETIME()
    FROM jardineria.dbo.[cliente] AS s;

    INSERT INTO dbo.[pedido] ([ID_pedido], [fecha_pedido], [fecha_esperada], [fecha_entrega], [estado], [comentarios], [ID_cliente], [FechaCarga])
    SELECT s.[ID_pedido], s.[fecha_pedido], s.[fecha_esperada], s.[fecha_entrega], s.[estado], s.[comentarios], s.[ID_cliente], SYSDATETIME()
    FROM jardineria.dbo.[pedido] AS s;

    INSERT INTO dbo.[producto] ([ID_producto], [nombre], [Categoria], [dimensiones], [proveedor], [descripcion], [cantidad_en_stock], [precio_venta], [precio_proveedor], [FechaCarga])
    SELECT s.[ID_producto], s.[nombre], s.[Categoria], s.[dimensiones], s.[proveedor], s.[descripcion], s.[cantidad_en_stock], s.[precio_venta], s.[precio_proveedor], SYSDATETIME()
    FROM jardineria.dbo.[producto] AS s;

    INSERT INTO dbo.[detalle_pedido] ([ID_pedido], [ID_producto], [cantidad], [precio_unidad], [numero_linea], [FechaCarga])
    SELECT s.[ID_pedido], s.[ID_producto], s.[cantidad], s.[precio_unidad], s.[numero_linea], SYSDATETIME()
    FROM jardineria.dbo.[detalle_pedido] AS s;

    INSERT INTO dbo.[pago] ([ID_cliente], [forma_pago], [id_transaccion], [fecha_pago], [total], [FechaCarga])
    SELECT s.[ID_cliente], s.[forma_pago], s.[id_transaccion], s.[fecha_pago], s.[total], SYSDATETIME()
    FROM jardineria.dbo.[pago] AS s;

    COMMIT TRANSACTION;
    PRINT 'Migración terminada correctamente.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
