-- ============================================================================
-- Script: 01-create-tables.sql
-- Descripción: Creación de todas las tablas del sistema e-commerce
-- Base de Datos: ecommerce_db
-- Versión: 1.0.0
-- Fecha: 2026-06-25
-- ============================================================================

USE ecommerce_db;

-- Eliminar tablas si existen (en orden inverso por dependencias)
DROP TABLE IF EXISTS Items;
DROP TABLE IF EXISTS Ordenes;
DROP TABLE IF EXISTS Productos;
DROP TABLE IF EXISTS Clientes;
DROP TABLE IF EXISTS Ciudades;
DROP TABLE IF EXISTS Clases;
DROP TABLE IF EXISTS Pais;

-- ============================================================================
-- Tabla: Pais
-- Descripción: Almacena los países disponibles en el sistema
-- ============================================================================
CREATE TABLE Pais (
    IdPais INT AUTO_INCREMENT,
    Nombre VARCHAR(50) NOT NULL,
    PRIMARY KEY (IdPais)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Tabla de países disponibles en el sistema';

-- ============================================================================
-- Tabla: Ciudades
-- Descripción: Almacena las ciudades por país
-- ============================================================================
CREATE TABLE Ciudades (
    IdCiudad INT AUTO_INCREMENT,
    IdPais INT NOT NULL,
    Ciudad VARCHAR(50) NOT NULL,
    PRIMARY KEY (IdCiudad)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Tabla de ciudades por país';

-- ============================================================================
-- Tabla: Clientes
-- Descripción: Almacena información de los clientes
-- ============================================================================
CREATE TABLE Clientes (
    IdCliente INT AUTO_INCREMENT,
    Nombre VARCHAR(50) NOT NULL,
    Direccion VARCHAR(50),
    IdCiudad INT NOT NULL,
    IdPais INT NOT NULL,
    Telefono VARCHAR(20),
    Email VARCHAR(50),
    PRIMARY KEY (IdCliente)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Tabla de clientes del sistema';

-- ============================================================================
-- Tabla: Clases
-- Descripción: Almacena las categorías/tipos de productos
-- ============================================================================
CREATE TABLE Clases (
    IdTipo INT AUTO_INCREMENT,
    Nombre VARCHAR(50) NOT NULL,
    PRIMARY KEY (IdTipo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Tabla de categorías de productos';

-- ============================================================================
-- Tabla: Productos
-- Descripción: Almacena el catálogo de productos
-- ============================================================================
CREATE TABLE Productos (
    IdProducto INT AUTO_INCREMENT,
    Nombre VARCHAR(50) NOT NULL,
    SKU INT NOT NULL,
    IdTipo INT NOT NULL,
    Stock INT NOT NULL DEFAULT 0,
    Foto VARCHAR(500),
    Valor_costo DECIMAL(10,2) NOT NULL,
    Valor_venta DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (IdProducto)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Tabla de productos disponibles para venta';

-- ============================================================================
-- Tabla: Ordenes
-- Descripción: Almacena las órdenes de compra
-- ============================================================================
CREATE TABLE Ordenes (
    IdOrden INT AUTO_INCREMENT,
    IdCliente INT NOT NULL,
    Fecha TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (IdOrden)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Tabla de órdenes de compra';

-- ============================================================================
-- Tabla: Items
-- Descripción: Almacena el detalle de productos en cada orden
-- ============================================================================
CREATE TABLE Items (
    IdOrden INT NOT NULL,
    IdProducto INT NOT NULL,
    Cantidad INT NOT NULL,
    PrecioVenta DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (IdOrden, IdProducto)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Tabla de items/detalle de órdenes';

-- ============================================================================
-- Verificación de creación de tablas
-- ============================================================================
SELECT 'Tablas creadas exitosamente' AS Status;
SHOW TABLES;

-- Made with Bob
