/*
EA2 - Creación de base de datos Staging_Jardineria
Motor: Microsoft SQL Server
Ejecutar después de tener creada y cargada la base de datos jardineria.
*/
IF DB_ID('Staging_Jardineria') IS NULL
    CREATE DATABASE Staging_Jardineria;
GO
USE Staging_Jardineria;
GO

IF OBJECT_ID('dbo.oficina', 'U') IS NOT NULL DROP TABLE dbo.[oficina];
SELECT TOP (0) s.[ID_oficina], s.[Descripcion], s.[ciudad], s.[pais], s.[region], s.[codigo_postal], s.[telefono], s.[linea_direccion1], s.[linea_direccion2],
       CAST(NULL AS datetime2(0)) AS FechaCarga
INTO dbo.[oficina]
FROM jardineria.dbo.[oficina] AS s;
GO

IF OBJECT_ID('dbo.empleado', 'U') IS NOT NULL DROP TABLE dbo.[empleado];
SELECT TOP (0) s.[ID_empleado], s.[nombre], s.[apellido1], s.[apellido2], s.[extension], s.[email], s.[ID_oficina], s.[ID_jefe], s.[puesto],
       CAST(NULL AS datetime2(0)) AS FechaCarga
INTO dbo.[empleado]
FROM jardineria.dbo.[empleado] AS s;
GO

IF OBJECT_ID('dbo.Categoria_producto', 'U') IS NOT NULL DROP TABLE dbo.[Categoria_producto];
SELECT TOP (0) s.[Id_Categoria], s.[Desc_Categoria], s.[descripcion_texto], s.[descripcion_html], s.[imagen],
       CAST(NULL AS datetime2(0)) AS FechaCarga
INTO dbo.[Categoria_producto]
FROM jardineria.dbo.[Categoria_producto] AS s;
GO

IF OBJECT_ID('dbo.cliente', 'U') IS NOT NULL DROP TABLE dbo.[cliente];
SELECT TOP (0) s.[ID_cliente], s.[nombre_cliente], s.[nombre_contacto], s.[apellido_contacto], s.[telefono], s.[fax], s.[linea_direccion1], s.[linea_direccion2], s.[ciudad], s.[region], s.[pais], s.[codigo_postal], s.[ID_empleado_rep_ventas], s.[limite_credito],
       CAST(NULL AS datetime2(0)) AS FechaCarga
INTO dbo.[cliente]
FROM jardineria.dbo.[cliente] AS s;
GO

IF OBJECT_ID('dbo.pedido', 'U') IS NOT NULL DROP TABLE dbo.[pedido];
SELECT TOP (0) s.[ID_pedido], s.[fecha_pedido], s.[fecha_esperada], s.[fecha_entrega], s.[estado], s.[comentarios], s.[ID_cliente],
       CAST(NULL AS datetime2(0)) AS FechaCarga
INTO dbo.[pedido]
FROM jardineria.dbo.[pedido] AS s;
GO

IF OBJECT_ID('dbo.producto', 'U') IS NOT NULL DROP TABLE dbo.[producto];
SELECT TOP (0) s.[ID_producto], s.[nombre], s.[Categoria], s.[dimensiones], s.[proveedor], s.[descripcion], s.[cantidad_en_stock], s.[precio_venta], s.[precio_proveedor],
       CAST(NULL AS datetime2(0)) AS FechaCarga
INTO dbo.[producto]
FROM jardineria.dbo.[producto] AS s;
GO

IF OBJECT_ID('dbo.detalle_pedido', 'U') IS NOT NULL DROP TABLE dbo.[detalle_pedido];
SELECT TOP (0) s.[ID_pedido], s.[ID_producto], s.[cantidad], s.[precio_unidad], s.[numero_linea],
       CAST(NULL AS datetime2(0)) AS FechaCarga
INTO dbo.[detalle_pedido]
FROM jardineria.dbo.[detalle_pedido] AS s;
GO

IF OBJECT_ID('dbo.pago', 'U') IS NOT NULL DROP TABLE dbo.[pago];
SELECT TOP (0) s.[ID_cliente], s.[forma_pago], s.[id_transaccion], s.[fecha_pago], s.[total],
       CAST(NULL AS datetime2(0)) AS FechaCarga
INTO dbo.[pago]
FROM jardineria.dbo.[pago] AS s;
GO
