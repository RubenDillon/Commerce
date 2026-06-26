-- ============================================================================
-- Script: sp-productos.sql
-- Descripción: Stored procedures para gestión de productos
-- Base de Datos: ecommerce_db
-- Versión: 1.0.0
-- Fecha: 2026-06-25
-- ============================================================================

USE ecommerce_db;

-- Eliminar procedures si existen
DROP PROCEDURE IF EXISTS sp_crear_producto;
DROP PROCEDURE IF EXISTS sp_actualizar_producto;
DROP PROCEDURE IF EXISTS sp_actualizar_stock;
DROP PROCEDURE IF EXISTS sp_obtener_producto;
DROP PROCEDURE IF EXISTS sp_listar_productos_disponibles;
DROP PROCEDURE IF EXISTS sp_buscar_productos;

DELIMITER //

-- ============================================================================
-- PROCEDURE: Crear nuevo producto
-- ============================================================================
CREATE PROCEDURE sp_crear_producto(
    IN p_nombre VARCHAR(50),
    IN p_sku INT,
    IN p_idTipo INT,
    IN p_stock INT,
    IN p_foto VARCHAR(500),
    IN p_valorCosto DECIMAL(10,2),
    IN p_valorVenta DECIMAL(10,2),
    OUT p_idProducto INT,
    OUT p_mensaje VARCHAR(255)
)
BEGIN
    DECLARE v_existe_sku INT DEFAULT 0;
    DECLARE v_existe_tipo INT DEFAULT 0;
    
    START TRANSACTION;
    
    -- Validar que el SKU no exista
    SELECT COUNT(*) INTO v_existe_sku
    FROM Productos
    WHERE SKU = p_sku;
    
    IF v_existe_sku > 0 THEN
        SET p_mensaje = 'Error: El SKU ya existe';
        SET p_idProducto = -1;
        ROLLBACK;
    ELSE
        -- Validar que la categoría exista
        SELECT COUNT(*) INTO v_existe_tipo
        FROM Clases
        WHERE IdTipo = p_idTipo;
        
        IF v_existe_tipo = 0 THEN
            SET p_mensaje = 'Error: La categoría no existe';
            SET p_idProducto = -1;
            ROLLBACK;
        ELSEIF p_valorVenta <= p_valorCosto THEN
            SET p_mensaje = 'Error: El precio de venta debe ser mayor que el costo';
            SET p_idProducto = -1;
            ROLLBACK;
        ELSEIF p_stock < 0 THEN
            SET p_mensaje = 'Error: El stock no puede ser negativo';
            SET p_idProducto = -1;
            ROLLBACK;
        ELSE
            -- Insertar producto
            INSERT INTO Productos (Nombre, SKU, IdTipo, Stock, Foto, Valor_costo, Valor_venta)
            VALUES (p_nombre, p_sku, p_idTipo, p_stock, p_foto, p_valorCosto, p_valorVenta);
            
            SET p_idProducto = LAST_INSERT_ID();
            SET p_mensaje = 'Producto creado exitosamente';
            COMMIT;
        END IF;
    END IF;
END//

-- ============================================================================
-- PROCEDURE: Actualizar producto
-- ============================================================================
CREATE PROCEDURE sp_actualizar_producto(
    IN p_idProducto INT,
    IN p_nombre VARCHAR(50),
    IN p_idTipo INT,
    IN p_foto VARCHAR(500),
    IN p_valorCosto DECIMAL(10,2),
    IN p_valorVenta DECIMAL(10,2),
    OUT p_mensaje VARCHAR(255)
)
BEGIN
    DECLARE v_existe INT DEFAULT 0;
    DECLARE v_existe_tipo INT DEFAULT 0;
    
    -- Verificar que el producto existe
    SELECT COUNT(*) INTO v_existe
    FROM Productos
    WHERE IdProducto = p_idProducto;
    
    IF v_existe = 0 THEN
        SET p_mensaje = 'Error: El producto no existe';
    ELSE
        -- Validar que la categoría exista
        SELECT COUNT(*) INTO v_existe_tipo
        FROM Clases
        WHERE IdTipo = p_idTipo;
        
        IF v_existe_tipo = 0 THEN
            SET p_mensaje = 'Error: La categoría no existe';
        ELSEIF p_valorVenta <= p_valorCosto THEN
            SET p_mensaje = 'Error: El precio de venta debe ser mayor que el costo';
        ELSE
            -- Actualizar producto
            UPDATE Productos
            SET Nombre = p_nombre,
                IdTipo = p_idTipo,
                Foto = p_foto,
                Valor_costo = p_valorCosto,
                Valor_venta = p_valorVenta
            WHERE IdProducto = p_idProducto;
            
            SET p_mensaje = 'Producto actualizado exitosamente';
        END IF;
    END IF;
END//

-- ============================================================================
-- PROCEDURE: Actualizar stock de producto
-- ============================================================================
CREATE PROCEDURE sp_actualizar_stock(
    IN p_idProducto INT,
    IN p_nuevoStock INT,
    OUT p_mensaje VARCHAR(255)
)
BEGIN
    DECLARE v_existe INT DEFAULT 0;
    DECLARE v_stock_anterior INT;
    
    -- Verificar que el producto existe
    SELECT COUNT(*), Stock INTO v_existe, v_stock_anterior
    FROM Productos
    WHERE IdProducto = p_idProducto;
    
    IF v_existe = 0 THEN
        SET p_mensaje = 'Error: El producto no existe';
    ELSEIF p_nuevoStock < 0 THEN
        SET p_mensaje = 'Error: El stock no puede ser negativo';
    ELSE
        -- Actualizar stock
        UPDATE Productos
        SET Stock = p_nuevoStock
        WHERE IdProducto = p_idProducto;
        
        SET p_mensaje = CONCAT('Stock actualizado de ', v_stock_anterior, ' a ', p_nuevoStock);
    END IF;
END//

-- ============================================================================
-- PROCEDURE: Obtener información completa de producto
-- ============================================================================
CREATE PROCEDURE sp_obtener_producto(
    IN p_idProducto INT
)
BEGIN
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
        CASE 
            WHEN p.Stock > 50 THEN 'Alto'
            WHEN p.Stock > 10 THEN 'Medio'
            WHEN p.Stock > 0 THEN 'Bajo'
            ELSE 'Sin Stock'
        END as Nivel_Stock
    FROM Productos p
    JOIN Clases c ON p.IdTipo = c.IdTipo
    WHERE p.IdProducto = p_idProducto;
END//

-- ============================================================================
-- PROCEDURE: Listar productos disponibles (con stock)
-- ============================================================================
CREATE PROCEDURE sp_listar_productos_disponibles(
    IN p_idTipo INT,
    IN p_limite INT,
    IN p_offset INT
)
BEGIN
    IF p_idTipo IS NULL THEN
        -- Todos los productos con stock
        SELECT 
            p.IdProducto,
            p.Nombre,
            p.SKU,
            c.Nombre as Categoria,
            p.Stock,
            p.Foto,
            p.Valor_venta as Precio,
            ROUND(((p.Valor_venta - p.Valor_costo) / p.Valor_venta * 100), 2) as Margen
        FROM Productos p
        JOIN Clases c ON p.IdTipo = c.IdTipo
        WHERE p.Stock > 0
        ORDER BY p.Nombre
        LIMIT p_limite OFFSET p_offset;
    ELSE
        -- Productos de una categoría específica con stock
        SELECT 
            p.IdProducto,
            p.Nombre,
            p.SKU,
            c.Nombre as Categoria,
            p.Stock,
            p.Foto,
            p.Valor_venta as Precio,
            ROUND(((p.Valor_venta - p.Valor_costo) / p.Valor_venta * 100), 2) as Margen
        FROM Productos p
        JOIN Clases c ON p.IdTipo = c.IdTipo
        WHERE p.Stock > 0 AND p.IdTipo = p_idTipo
        ORDER BY p.Nombre
        LIMIT p_limite OFFSET p_offset;
    END IF;
END//

-- ============================================================================
-- PROCEDURE: Buscar productos por nombre
-- ============================================================================
CREATE PROCEDURE sp_buscar_productos(
    IN p_busqueda VARCHAR(50),
    IN p_limite INT
)
BEGIN
    SELECT 
        p.IdProducto,
        p.Nombre,
        p.SKU,
        c.Nombre as Categoria,
        p.Stock,
        p.Foto,
        p.Valor_venta as Precio
    FROM Productos p
    JOIN Clases c ON p.IdTipo = c.IdTipo
    WHERE p.Nombre LIKE CONCAT('%', p_busqueda, '%')
    ORDER BY p.Stock DESC, p.Nombre
    LIMIT p_limite;
END//

DELIMITER ;

-- ============================================================================
-- Verificación de procedures creados
-- ============================================================================
SELECT 'Stored procedures de productos creados exitosamente' AS Status;

SHOW PROCEDURE STATUS WHERE Db = 'ecommerce_db' AND Name LIKE 'sp_%producto%';

-- Made with Bob
