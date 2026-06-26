-- ============================================================================
-- Script: sp-ordenes.sql
-- Descripción: Stored procedures para gestión de órdenes
-- Base de Datos: ecommerce_db
-- Versión: 1.0.0
-- Fecha: 2026-06-25
-- ============================================================================

USE ecommerce_db;

-- Eliminar procedures si existen
DROP PROCEDURE IF EXISTS sp_crear_orden;
DROP PROCEDURE IF EXISTS sp_agregar_item;
DROP PROCEDURE IF EXISTS sp_obtener_orden;
DROP PROCEDURE IF EXISTS sp_listar_ordenes_cliente;
DROP PROCEDURE IF EXISTS sp_calcular_total_orden;

DELIMITER //

-- ============================================================================
-- PROCEDURE: Crear nueva orden
-- ============================================================================
CREATE PROCEDURE sp_crear_orden(
    IN p_idCliente INT,
    OUT p_idOrden INT,
    OUT p_mensaje VARCHAR(255)
)
BEGIN
    DECLARE v_existe_cliente INT DEFAULT 0;
    
    -- Verificar que el cliente existe
    SELECT COUNT(*) INTO v_existe_cliente
    FROM Clientes
    WHERE IdCliente = p_idCliente;
    
    IF v_existe_cliente = 0 THEN
        SET p_mensaje = 'Error: El cliente no existe';
        SET p_idOrden = -1;
    ELSE
        -- Crear orden
        INSERT INTO Ordenes (IdCliente, Fecha)
        VALUES (p_idCliente, CURRENT_TIMESTAMP);
        
        SET p_idOrden = LAST_INSERT_ID();
        SET p_mensaje = 'Orden creada exitosamente';
    END IF;
END//

-- ============================================================================
-- PROCEDURE: Agregar item a orden
-- ============================================================================
CREATE PROCEDURE sp_agregar_item(
    IN p_idOrden INT,
    IN p_idProducto INT,
    IN p_cantidad INT,
    OUT p_mensaje VARCHAR(255)
)
BEGIN
    DECLARE v_existe_orden INT DEFAULT 0;
    DECLARE v_existe_producto INT DEFAULT 0;
    DECLARE v_stock_actual INT;
    DECLARE v_precio_venta DECIMAL(10,2);
    DECLARE v_nombre_producto VARCHAR(50);
    
    START TRANSACTION;
    
    -- Verificar que la orden existe
    SELECT COUNT(*) INTO v_existe_orden
    FROM Ordenes
    WHERE IdOrden = p_idOrden;
    
    IF v_existe_orden = 0 THEN
        SET p_mensaje = 'Error: La orden no existe';
        ROLLBACK;
    ELSE
        -- Verificar que el producto existe y obtener datos
        SELECT COUNT(*), Stock, Valor_venta, Nombre 
        INTO v_existe_producto, v_stock_actual, v_precio_venta, v_nombre_producto
        FROM Productos
        WHERE IdProducto = p_idProducto;
        
        IF v_existe_producto = 0 THEN
            SET p_mensaje = 'Error: El producto no existe';
            ROLLBACK;
        ELSEIF p_cantidad <= 0 THEN
            SET p_mensaje = 'Error: La cantidad debe ser mayor que cero';
            ROLLBACK;
        ELSEIF v_stock_actual < p_cantidad THEN
            SET p_mensaje = CONCAT('Error: Stock insuficiente. Disponible: ', v_stock_actual, ', Solicitado: ', p_cantidad);
            ROLLBACK;
        ELSE
            -- Verificar si el producto ya está en la orden
            IF EXISTS (SELECT 1 FROM Items WHERE IdOrden = p_idOrden AND IdProducto = p_idProducto) THEN
                SET p_mensaje = 'Error: El producto ya está en la orden';
                ROLLBACK;
            ELSE
                -- Agregar item (el trigger actualizará el stock automáticamente)
                INSERT INTO Items (IdOrden, IdProducto, Cantidad, PrecioVenta)
                VALUES (p_idOrden, p_idProducto, p_cantidad, v_precio_venta);
                
                SET p_mensaje = CONCAT('Item agregado exitosamente. Producto: ', v_nombre_producto);
                COMMIT;
            END IF;
        END IF;
    END IF;
END//

-- ============================================================================
-- PROCEDURE: Obtener orden completa con items
-- ============================================================================
CREATE PROCEDURE sp_obtener_orden(
    IN p_idOrden INT
)
BEGIN
    -- Información de la orden
    SELECT 
        o.IdOrden,
        o.IdCliente,
        c.Nombre as NombreCliente,
        c.Email,
        o.Fecha,
        COUNT(i.IdProducto) as TotalItems,
        SUM(i.Cantidad) as TotalProductos,
        SUM(i.Cantidad * i.PrecioVenta) as Total
    FROM Ordenes o
    JOIN Clientes c ON o.IdCliente = c.IdCliente
    LEFT JOIN Items i ON o.IdOrden = i.IdOrden
    WHERE o.IdOrden = p_idOrden
    GROUP BY o.IdOrden;
    
    -- Detalle de items
    SELECT 
        i.IdProducto,
        p.Nombre as Producto,
        p.SKU,
        i.Cantidad,
        i.PrecioVenta,
        (i.Cantidad * i.PrecioVenta) as Subtotal
    FROM Items i
    JOIN Productos p ON i.IdProducto = p.IdProducto
    WHERE i.IdOrden = p_idOrden
    ORDER BY p.Nombre;
END//

-- ============================================================================
-- PROCEDURE: Listar órdenes de un cliente
-- ============================================================================
CREATE PROCEDURE sp_listar_ordenes_cliente(
    IN p_idCliente INT,
    IN p_limite INT,
    IN p_offset INT
)
BEGIN
    SELECT 
        o.IdOrden,
        o.Fecha,
        COUNT(i.IdProducto) as TotalItems,
        SUM(i.Cantidad) as TotalProductos,
        SUM(i.Cantidad * i.PrecioVenta) as Total
    FROM Ordenes o
    LEFT JOIN Items i ON o.IdOrden = i.IdOrden
    WHERE o.IdCliente = p_idCliente
    GROUP BY o.IdOrden
    ORDER BY o.Fecha DESC
    LIMIT p_limite OFFSET p_offset;
END//

-- ============================================================================
-- PROCEDURE: Calcular total de una orden
-- ============================================================================
CREATE PROCEDURE sp_calcular_total_orden(
    IN p_idOrden INT,
    OUT p_total DECIMAL(10,2),
    OUT p_mensaje VARCHAR(255)
)
BEGIN
    DECLARE v_existe INT DEFAULT 0;
    
    -- Verificar que la orden existe
    SELECT COUNT(*) INTO v_existe
    FROM Ordenes
    WHERE IdOrden = p_idOrden;
    
    IF v_existe = 0 THEN
        SET p_mensaje = 'Error: La orden no existe';
        SET p_total = 0;
    ELSE
        -- Calcular total
        SELECT COALESCE(SUM(Cantidad * PrecioVenta), 0) INTO p_total
        FROM Items
        WHERE IdOrden = p_idOrden;
        
        SET p_mensaje = 'Total calculado exitosamente';
    END IF;
END//

DELIMITER ;

-- ============================================================================
-- Verificación de procedures creados
-- ============================================================================
SELECT 'Stored procedures de órdenes creados exitosamente' AS Status;

SHOW PROCEDURE STATUS WHERE Db = 'ecommerce_db' AND Name LIKE 'sp_%orden%';
SHOW PROCEDURE STATUS WHERE Db = 'ecommerce_db' AND Name LIKE 'sp_%item%';

-- Made with Bob
