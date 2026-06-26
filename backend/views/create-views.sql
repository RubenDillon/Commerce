-- ============================================================================
-- Script: create-views.sql
-- Descripción: Creación de vistas para consultas y reportes
-- Base de Datos: ecommerce_db
-- Versión: 1.0.0
-- Fecha: 2026-06-25
-- ============================================================================

USE ecommerce_db;

-- Eliminar vistas si existen
DROP VIEW IF EXISTS v_productos_disponibles;
DROP VIEW IF EXISTS v_ordenes_completas;
DROP VIEW IF EXISTS v_clientes_activos;
DROP VIEW IF EXISTS v_ventas_por_categoria;
DROP VIEW IF EXISTS v_productos_bajo_stock;
DROP VIEW IF EXISTS v_top_productos_vendidos;

-- ============================================================================
-- VISTA: Productos disponibles (con stock)
-- ============================================================================
CREATE VIEW v_productos_disponibles AS
SELECT 
    p.IdProducto,
    p.Nombre,
    p.SKU,
    p.IdTipo,
    c.Nombre as Categoria,
    p.Stock,
    p.Foto,
    p.Valor_costo,
    p.Valor_venta,
    ROUND(((p.Valor_venta - p.Valor_costo) / p.Valor_venta * 100), 2) as Margen_Porcentaje,
    (p.Stock * p.Valor_venta) as Valor_Inventario,
    CASE 
        WHEN p.Stock > 50 THEN 'Alto'
        WHEN p.Stock > 10 THEN 'Medio'
        ELSE 'Bajo'
    END as Nivel_Stock
FROM Productos p
JOIN Clases c ON p.IdTipo = c.IdTipo
WHERE p.Stock > 0;

-- ============================================================================
-- VISTA: Órdenes completas con detalles
-- ============================================================================
CREATE VIEW v_ordenes_completas AS
SELECT 
    o.IdOrden,
    o.IdCliente,
    c.Nombre as NombreCliente,
    c.Email as EmailCliente,
    ci.Ciudad,
    pa.Nombre as Pais,
    o.Fecha,
    COUNT(DISTINCT i.IdProducto) as TotalItems,
    SUM(i.Cantidad) as TotalProductos,
    SUM(i.Cantidad * i.PrecioVenta) as Total,
    DATE(o.Fecha) as FechaOrden,
    YEAR(o.Fecha) as Anio,
    MONTH(o.Fecha) as Mes,
    DAY(o.Fecha) as Dia
FROM Ordenes o
JOIN Clientes c ON o.IdCliente = c.IdCliente
JOIN Ciudades ci ON c.IdCiudad = ci.IdCiudad
JOIN Pais pa ON c.IdPais = pa.IdPais
LEFT JOIN Items i ON o.IdOrden = i.IdOrden
GROUP BY o.IdOrden;

-- ============================================================================
-- VISTA: Clientes activos (con órdenes)
-- ============================================================================
CREATE VIEW v_clientes_activos AS
SELECT 
    c.IdCliente,
    c.Nombre,
    c.Email,
    c.Telefono,
    ci.Ciudad,
    pa.Nombre as Pais,
    COUNT(DISTINCT o.IdOrden) as TotalOrdenes,
    SUM(i.Cantidad) as TotalProductosComprados,
    SUM(i.Cantidad * i.PrecioVenta) as TotalGastado,
    MAX(o.Fecha) as UltimaCompra,
    DATEDIFF(CURRENT_DATE, MAX(o.Fecha)) as DiasDesdeUltimaCompra
FROM Clientes c
JOIN Ciudades ci ON c.IdCiudad = ci.IdCiudad
JOIN Pais pa ON c.IdPais = pa.IdPais
JOIN Ordenes o ON c.IdCliente = o.IdCliente
JOIN Items i ON o.IdOrden = i.IdOrden
GROUP BY c.IdCliente
HAVING TotalOrdenes > 0;

-- ============================================================================
-- VISTA: Ventas por categoría
-- ============================================================================
CREATE VIEW v_ventas_por_categoria AS
SELECT 
    cl.IdTipo,
    cl.Nombre as Categoria,
    COUNT(DISTINCT o.IdOrden) as TotalOrdenes,
    COUNT(DISTINCT o.IdCliente) as ClientesUnicos,
    SUM(i.Cantidad) as ProductosVendidos,
    SUM(i.Cantidad * i.PrecioVenta) as TotalVentas,
    AVG(i.PrecioVenta) as PrecioPromedio,
    SUM(i.Cantidad * (i.PrecioVenta - p.Valor_costo)) as GananciaTotal,
    ROUND(AVG((i.PrecioVenta - p.Valor_costo) / i.PrecioVenta * 100), 2) as MargenPromedio
FROM Clases cl
LEFT JOIN Productos p ON cl.IdTipo = p.IdTipo
LEFT JOIN Items i ON p.IdProducto = i.IdProducto
LEFT JOIN Ordenes o ON i.IdOrden = o.IdOrden
GROUP BY cl.IdTipo, cl.Nombre;

-- ============================================================================
-- VISTA: Productos con bajo stock (menos de 20 unidades)
-- ============================================================================
CREATE VIEW v_productos_bajo_stock AS
SELECT 
    p.IdProducto,
    p.Nombre,
    p.SKU,
    c.Nombre as Categoria,
    p.Stock,
    p.Valor_venta,
    COALESCE(SUM(i.Cantidad), 0) as VentasUltimos30Dias,
    CASE 
        WHEN p.Stock = 0 THEN 'Sin Stock'
        WHEN p.Stock < 10 THEN 'Crítico'
        ELSE 'Bajo'
    END as Estado
FROM Productos p
JOIN Clases c ON p.IdTipo = c.IdTipo
LEFT JOIN Items i ON p.IdProducto = i.IdProducto
LEFT JOIN Ordenes o ON i.IdOrden = o.IdOrden AND o.Fecha >= DATE_SUB(CURRENT_DATE, INTERVAL 30 DAY)
WHERE p.Stock < 20
GROUP BY p.IdProducto
ORDER BY p.Stock ASC, VentasUltimos30Dias DESC;

-- ============================================================================
-- VISTA: Top productos más vendidos
-- ============================================================================
CREATE VIEW v_top_productos_vendidos AS
SELECT 
    p.IdProducto,
    p.Nombre,
    p.SKU,
    c.Nombre as Categoria,
    p.Stock,
    p.Valor_venta,
    COUNT(DISTINCT i.IdOrden) as NumeroOrdenes,
    SUM(i.Cantidad) as TotalVendido,
    SUM(i.Cantidad * i.PrecioVenta) as TotalIngresos,
    SUM(i.Cantidad * (i.PrecioVenta - p.Valor_costo)) as TotalGanancia,
    ROUND(AVG(i.PrecioVenta), 2) as PrecioPromedioVenta
FROM Productos p
JOIN Clases c ON p.IdTipo = c.IdTipo
JOIN Items i ON p.IdProducto = i.IdProducto
JOIN Ordenes o ON i.IdOrden = o.IdOrden
GROUP BY p.IdProducto
ORDER BY TotalVendido DESC;

-- ============================================================================
-- Verificación de vistas creadas
-- ============================================================================
SELECT 'Vistas creadas exitosamente' AS Status;

-- Mostrar todas las vistas
SHOW FULL TABLES WHERE Table_type = 'VIEW';

-- Información de cada vista
SELECT 
    TABLE_NAME as Vista,
    TABLE_COMMENT as Descripcion
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'ecommerce_db'
AND TABLE_TYPE = 'VIEW'
ORDER BY TABLE_NAME;

-- Probar vistas con conteo de registros
SELECT 'v_productos_disponibles' as Vista, COUNT(*) as Registros FROM v_productos_disponibles
UNION ALL
SELECT 'v_ordenes_completas', COUNT(*) FROM v_ordenes_completas
UNION ALL
SELECT 'v_clientes_activos', COUNT(*) FROM v_clientes_activos
UNION ALL
SELECT 'v_ventas_por_categoria', COUNT(*) FROM v_ventas_por_categoria
UNION ALL
SELECT 'v_productos_bajo_stock', COUNT(*) FROM v_productos_bajo_stock
UNION ALL
SELECT 'v_top_productos_vendidos', COUNT(*) FROM v_top_productos_vendidos;

-- Made with Bob
