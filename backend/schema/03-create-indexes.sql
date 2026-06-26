-- ============================================================================
-- Script: 03-create-indexes.sql
-- Descripción: Creación de índices para optimización de consultas
-- Base de Datos: ecommerce_db
-- Versión: 1.0.0
-- Fecha: 2026-06-25
-- ============================================================================

USE ecommerce_db;

-- ============================================================================
-- ÍNDICES EN TABLA: Pais
-- ============================================================================

-- Índice en Nombre para búsquedas (ya creado como UNIQUE)
-- CREATE INDEX idx_pais_nombre ON Pais(Nombre);

-- ============================================================================
-- ÍNDICES EN TABLA: Ciudades
-- ============================================================================

-- Índice compuesto para búsquedas por país y ciudad
CREATE INDEX idx_ciudad_pais ON Ciudades(IdPais, Ciudad);

-- Índice en nombre de ciudad para búsquedas
CREATE INDEX idx_ciudad_nombre ON Ciudades(Ciudad);

-- ============================================================================
-- ÍNDICES EN TABLA: Clientes
-- ============================================================================

-- Índice en Email para búsquedas (ya creado como UNIQUE)
-- CREATE INDEX idx_cliente_email ON Clientes(Email);

-- Índice en IdPais para filtros por país
CREATE INDEX idx_cliente_pais ON Clientes(IdPais);

-- Índice en IdCiudad para filtros por ciudad
CREATE INDEX idx_cliente_ciudad ON Clientes(IdCiudad);

-- Índice en Nombre para búsquedas de clientes
CREATE INDEX idx_cliente_nombre ON Clientes(Nombre);

-- ============================================================================
-- ÍNDICES EN TABLA: Clases
-- ============================================================================

-- Índice en Nombre (ya creado como UNIQUE)
-- CREATE INDEX idx_clase_nombre ON Clases(Nombre);

-- ============================================================================
-- ÍNDICES EN TABLA: Productos
-- ============================================================================

-- Índice en SKU (ya creado como UNIQUE)
-- CREATE INDEX idx_producto_sku ON Productos(SKU);

-- Índice en IdTipo para filtros por categoría
CREATE INDEX idx_producto_tipo ON Productos(IdTipo);

-- Índice en Stock para consultas de disponibilidad
CREATE INDEX idx_producto_stock ON Productos(Stock);

-- Índice en Nombre para búsquedas de productos
CREATE INDEX idx_producto_nombre ON Productos(Nombre);

-- Índice compuesto para productos disponibles por categoría
CREATE INDEX idx_producto_tipo_stock ON Productos(IdTipo, Stock);

-- ============================================================================
-- ÍNDICES EN TABLA: Ordenes
-- ============================================================================

-- Índice en IdCliente para consultas de órdenes por cliente
CREATE INDEX idx_orden_cliente ON Ordenes(IdCliente);

-- Índice en Fecha para consultas por rango de fechas
CREATE INDEX idx_orden_fecha ON Ordenes(Fecha);

-- Índice compuesto para órdenes de cliente por fecha
CREATE INDEX idx_orden_cliente_fecha ON Ordenes(IdCliente, Fecha DESC);

-- ============================================================================
-- ÍNDICES EN TABLA: Items
-- ============================================================================

-- Índice en IdProducto para consultas de ventas por producto
CREATE INDEX idx_items_producto ON Items(IdProducto);

-- Índice compuesto para análisis de ventas
CREATE INDEX idx_items_orden_producto ON Items(IdOrden, IdProducto);

-- ============================================================================
-- Verificación de índices creados
-- ============================================================================
SELECT 'Índices creados exitosamente' AS Status;

-- Mostrar todos los índices por tabla
SELECT 
    TABLE_NAME,
    INDEX_NAME,
    COLUMN_NAME,
    SEQ_IN_INDEX,
    INDEX_TYPE
FROM information_schema.STATISTICS
WHERE TABLE_SCHEMA = 'ecommerce_db'
ORDER BY TABLE_NAME, INDEX_NAME, SEQ_IN_INDEX;

-- Estadísticas de índices
SELECT 
    TABLE_NAME,
    COUNT(DISTINCT INDEX_NAME) as Total_Indices
FROM information_schema.STATISTICS
WHERE TABLE_SCHEMA = 'ecommerce_db'
GROUP BY TABLE_NAME
ORDER BY TABLE_NAME;

-- Made with Bob
