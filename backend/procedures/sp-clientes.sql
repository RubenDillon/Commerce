-- ============================================================================
-- Script: sp-clientes.sql
-- Descripción: Stored procedures para gestión de clientes
-- Base de Datos: ecommerce_db
-- Versión: 1.0.0
-- Fecha: 2026-06-25
-- ============================================================================

USE ecommerce_db;

-- Eliminar procedures si existen
DROP PROCEDURE IF EXISTS sp_crear_cliente;
DROP PROCEDURE IF EXISTS sp_actualizar_cliente;
DROP PROCEDURE IF EXISTS sp_obtener_cliente;
DROP PROCEDURE IF EXISTS sp_listar_clientes;

DELIMITER //

-- ============================================================================
-- PROCEDURE: Crear nuevo cliente
-- ============================================================================
CREATE PROCEDURE sp_crear_cliente(
    IN p_nombre VARCHAR(50),
    IN p_direccion VARCHAR(50),
    IN p_idCiudad INT,
    IN p_idPais INT,
    IN p_telefono VARCHAR(20),
    IN p_email VARCHAR(50),
    OUT p_idCliente INT,
    OUT p_mensaje VARCHAR(255)
)
BEGIN
    DECLARE v_existe_email INT DEFAULT 0;
    DECLARE v_pais_ciudad INT;
    
    -- Iniciar transacción
    START TRANSACTION;
    
    -- Validar que el email no exista (si se proporciona)
    IF p_email IS NOT NULL AND p_email != '' THEN
        SELECT COUNT(*) INTO v_existe_email
        FROM Clientes
        WHERE Email = p_email;
        
        IF v_existe_email > 0 THEN
            SET p_mensaje = 'Error: El email ya está registrado';
            SET p_idCliente = -1;
            ROLLBACK;
        ELSE
            -- Validar que la ciudad pertenezca al país
            SELECT IdPais INTO v_pais_ciudad
            FROM Ciudades
            WHERE IdCiudad = p_idCiudad;
            
            IF v_pais_ciudad IS NULL THEN
                SET p_mensaje = 'Error: La ciudad no existe';
                SET p_idCliente = -1;
                ROLLBACK;
            ELSEIF v_pais_ciudad != p_idPais THEN
                SET p_mensaje = 'Error: La ciudad no pertenece al país especificado';
                SET p_idCliente = -1;
                ROLLBACK;
            ELSE
                -- Insertar cliente
                INSERT INTO Clientes (Nombre, Direccion, IdCiudad, IdPais, Telefono, Email)
                VALUES (p_nombre, p_direccion, p_idCiudad, p_idPais, p_telefono, p_email);
                
                SET p_idCliente = LAST_INSERT_ID();
                SET p_mensaje = 'Cliente creado exitosamente';
                COMMIT;
            END IF;
        END IF;
    ELSE
        -- Sin email, solo validar ciudad-país
        SELECT IdPais INTO v_pais_ciudad
        FROM Ciudades
        WHERE IdCiudad = p_idCiudad;
        
        IF v_pais_ciudad IS NULL THEN
            SET p_mensaje = 'Error: La ciudad no existe';
            SET p_idCliente = -1;
            ROLLBACK;
        ELSEIF v_pais_ciudad != p_idPais THEN
            SET p_mensaje = 'Error: La ciudad no pertenece al país especificado';
            SET p_idCliente = -1;
            ROLLBACK;
        ELSE
            INSERT INTO Clientes (Nombre, Direccion, IdCiudad, IdPais, Telefono, Email)
            VALUES (p_nombre, p_direccion, p_idCiudad, p_idPais, p_telefono, p_email);
            
            SET p_idCliente = LAST_INSERT_ID();
            SET p_mensaje = 'Cliente creado exitosamente';
            COMMIT;
        END IF;
    END IF;
END//

-- ============================================================================
-- PROCEDURE: Actualizar cliente
-- ============================================================================
CREATE PROCEDURE sp_actualizar_cliente(
    IN p_idCliente INT,
    IN p_nombre VARCHAR(50),
    IN p_direccion VARCHAR(50),
    IN p_idCiudad INT,
    IN p_idPais INT,
    IN p_telefono VARCHAR(20),
    OUT p_mensaje VARCHAR(255)
)
BEGIN
    DECLARE v_existe INT DEFAULT 0;
    DECLARE v_pais_ciudad INT;
    
    -- Verificar que el cliente existe
    SELECT COUNT(*) INTO v_existe
    FROM Clientes
    WHERE IdCliente = p_idCliente;
    
    IF v_existe = 0 THEN
        SET p_mensaje = 'Error: El cliente no existe';
    ELSE
        -- Validar ciudad-país
        SELECT IdPais INTO v_pais_ciudad
        FROM Ciudades
        WHERE IdCiudad = p_idCiudad;
        
        IF v_pais_ciudad IS NULL THEN
            SET p_mensaje = 'Error: La ciudad no existe';
        ELSEIF v_pais_ciudad != p_idPais THEN
            SET p_mensaje = 'Error: La ciudad no pertenece al país especificado';
        ELSE
            -- Actualizar cliente
            UPDATE Clientes
            SET Nombre = p_nombre,
                Direccion = p_direccion,
                IdCiudad = p_idCiudad,
                IdPais = p_idPais,
                Telefono = p_telefono
            WHERE IdCliente = p_idCliente;
            
            SET p_mensaje = 'Cliente actualizado exitosamente';
        END IF;
    END IF;
END//

-- ============================================================================
-- PROCEDURE: Obtener información completa de cliente
-- ============================================================================
CREATE PROCEDURE sp_obtener_cliente(
    IN p_idCliente INT
)
BEGIN
    SELECT 
        c.IdCliente,
        c.Nombre,
        c.Direccion,
        c.IdCiudad,
        ci.Ciudad,
        c.IdPais,
        p.Nombre as Pais,
        c.Telefono,
        c.Email,
        COUNT(DISTINCT o.IdOrden) as TotalOrdenes
    FROM Clientes c
    JOIN Ciudades ci ON c.IdCiudad = ci.IdCiudad
    JOIN Pais p ON c.IdPais = p.IdPais
    LEFT JOIN Ordenes o ON c.IdCliente = o.IdCliente
    WHERE c.IdCliente = p_idCliente
    GROUP BY c.IdCliente;
END//

-- ============================================================================
-- PROCEDURE: Listar clientes con filtros
-- ============================================================================
CREATE PROCEDURE sp_listar_clientes(
    IN p_idPais INT,
    IN p_idCiudad INT,
    IN p_limite INT,
    IN p_offset INT
)
BEGIN
    IF p_idPais IS NULL AND p_idCiudad IS NULL THEN
        -- Sin filtros
        SELECT 
            c.IdCliente,
            c.Nombre,
            c.Email,
            ci.Ciudad,
            p.Nombre as Pais
        FROM Clientes c
        JOIN Ciudades ci ON c.IdCiudad = ci.IdCiudad
        JOIN Pais p ON c.IdPais = p.IdPais
        ORDER BY c.Nombre
        LIMIT p_limite OFFSET p_offset;
    ELSEIF p_idCiudad IS NOT NULL THEN
        -- Filtrar por ciudad
        SELECT 
            c.IdCliente,
            c.Nombre,
            c.Email,
            ci.Ciudad,
            p.Nombre as Pais
        FROM Clientes c
        JOIN Ciudades ci ON c.IdCiudad = ci.IdCiudad
        JOIN Pais p ON c.IdPais = p.IdPais
        WHERE c.IdCiudad = p_idCiudad
        ORDER BY c.Nombre
        LIMIT p_limite OFFSET p_offset;
    ELSE
        -- Filtrar por país
        SELECT 
            c.IdCliente,
            c.Nombre,
            c.Email,
            ci.Ciudad,
            p.Nombre as Pais
        FROM Clientes c
        JOIN Ciudades ci ON c.IdCiudad = ci.IdCiudad
        JOIN Pais p ON c.IdPais = p.IdPais
        WHERE c.IdPais = p_idPais
        ORDER BY c.Nombre
        LIMIT p_limite OFFSET p_offset;
    END IF;
END//

DELIMITER ;

-- ============================================================================
-- Verificación de procedures creados
-- ============================================================================
SELECT 'Stored procedures de clientes creados exitosamente' AS Status;

SHOW PROCEDURE STATUS WHERE Db = 'ecommerce_db' AND Name LIKE 'sp_%cliente%';

-- Made with Bob
