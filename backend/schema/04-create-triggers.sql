-- ============================================================================
-- Script: 04-create-triggers.sql
-- Descripción: Creación de triggers para validaciones automáticas
-- Base de Datos: ecommerce_db
-- Versión: 1.0.0
-- Fecha: 2026-06-25
-- ============================================================================

USE ecommerce_db;

-- Eliminar triggers si existen
DROP TRIGGER IF EXISTS trg_validate_cliente_ciudad_pais;
DROP TRIGGER IF EXISTS trg_validate_cliente_ciudad_pais_update;
DROP TRIGGER IF EXISTS trg_validate_stock;
DROP TRIGGER IF EXISTS trg_update_stock;
DROP TRIGGER IF EXISTS trg_validate_precios_insert;
DROP TRIGGER IF EXISTS trg_validate_precios_update;

DELIMITER //

-- ============================================================================
-- TRIGGER: Validar que ciudad pertenezca al país (INSERT)
-- ============================================================================
CREATE TRIGGER trg_validate_cliente_ciudad_pais
BEFORE INSERT ON Clientes
FOR EACH ROW
BEGIN
    DECLARE v_pais_ciudad INT;
    
    -- Obtener el IdPais de la ciudad seleccionada
    SELECT IdPais INTO v_pais_ciudad
    FROM Ciudades
    WHERE IdCiudad = NEW.IdCiudad;
    
    -- Validar que coincida con el IdPais del cliente
    IF v_pais_ciudad != NEW.IdPais THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: La ciudad seleccionada no pertenece al país especificado';
    END IF;
END//

-- ============================================================================
-- TRIGGER: Validar que ciudad pertenezca al país (UPDATE)
-- ============================================================================
CREATE TRIGGER trg_validate_cliente_ciudad_pais_update
BEFORE UPDATE ON Clientes
FOR EACH ROW
BEGIN
    DECLARE v_pais_ciudad INT;
    
    -- Obtener el IdPais de la ciudad seleccionada
    SELECT IdPais INTO v_pais_ciudad
    FROM Ciudades
    WHERE IdCiudad = NEW.IdCiudad;
    
    -- Validar que coincida con el IdPais del cliente
    IF v_pais_ciudad != NEW.IdPais THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: La ciudad seleccionada no pertenece al país especificado';
    END IF;
END//

-- ============================================================================
-- TRIGGER: Validar stock disponible antes de crear item
-- ============================================================================
CREATE TRIGGER trg_validate_stock
BEFORE INSERT ON Items
FOR EACH ROW
BEGIN
    DECLARE v_stock_actual INT;
    DECLARE v_nombre_producto VARCHAR(50);
    
    -- Obtener stock actual del producto
    SELECT Stock, Nombre INTO v_stock_actual, v_nombre_producto
    FROM Productos
    WHERE IdProducto = NEW.IdProducto;
    
    -- Validar que hay stock suficiente
    IF v_stock_actual < NEW.Cantidad THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = CONCAT('Error: Stock insuficiente para el producto "', 
                                  v_nombre_producto, 
                                  '". Disponible: ', v_stock_actual, 
                                  ', Solicitado: ', NEW.Cantidad);
    END IF;
END//

-- ============================================================================
-- TRIGGER: Actualizar stock después de crear item
-- ============================================================================
CREATE TRIGGER trg_update_stock
AFTER INSERT ON Items
FOR EACH ROW
BEGIN
    -- Decrementar el stock del producto
    UPDATE Productos
    SET Stock = Stock - NEW.Cantidad
    WHERE IdProducto = NEW.IdProducto;
END//

-- ============================================================================
-- TRIGGER: Validar precios del producto (INSERT)
-- ============================================================================
CREATE TRIGGER trg_validate_precios_insert
BEFORE INSERT ON Productos
FOR EACH ROW
BEGIN
    -- Validar que Valor_venta sea mayor que Valor_costo
    IF NEW.Valor_venta <= NEW.Valor_costo THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: El precio de venta debe ser mayor que el costo';
    END IF;
    
    -- Validar que los precios sean positivos
    IF NEW.Valor_costo <= 0 OR NEW.Valor_venta <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: Los precios deben ser mayores que cero';
    END IF;
END//

-- ============================================================================
-- TRIGGER: Validar precios del producto (UPDATE)
-- ============================================================================
CREATE TRIGGER trg_validate_precios_update
BEFORE UPDATE ON Productos
FOR EACH ROW
BEGIN
    -- Validar que Valor_venta sea mayor que Valor_costo
    IF NEW.Valor_venta <= NEW.Valor_costo THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: El precio de venta debe ser mayor que el costo';
    END IF;
    
    -- Validar que los precios sean positivos
    IF NEW.Valor_costo <= 0 OR NEW.Valor_venta <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: Los precios deben ser mayores que cero';
    END IF;
END//

DELIMITER ;

-- ============================================================================
-- Verificación de triggers creados
-- ============================================================================
SELECT 'Triggers creados exitosamente' AS Status;

-- Mostrar todos los triggers
SELECT 
    TRIGGER_NAME,
    EVENT_MANIPULATION,
    EVENT_OBJECT_TABLE,
    ACTION_TIMING
FROM information_schema.TRIGGERS
WHERE TRIGGER_SCHEMA = 'ecommerce_db'
ORDER BY EVENT_OBJECT_TABLE, ACTION_TIMING, EVENT_MANIPULATION;

-- Made with Bob
