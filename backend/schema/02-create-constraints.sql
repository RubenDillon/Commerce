-- ============================================================================
-- Script: 02-create-constraints.sql
-- Descripción: Creación de constraints, foreign keys y unique indexes
-- Base de Datos: ecommerce_db
-- Versión: 1.0.0
-- Fecha: 2026-06-25
-- ============================================================================

USE ecommerce_db;

-- ============================================================================
-- UNIQUE CONSTRAINTS
-- ============================================================================

-- Pais: Nombre único
ALTER TABLE Pais
    ADD CONSTRAINT uk_pais_nombre UNIQUE (Nombre);

-- Clientes: Email único (si se proporciona)
ALTER TABLE Clientes
    ADD CONSTRAINT uk_cliente_email UNIQUE (Email);

-- Clases: Nombre único
ALTER TABLE Clases
    ADD CONSTRAINT uk_clase_nombre UNIQUE (Nombre);

-- Productos: SKU único
ALTER TABLE Productos
    ADD CONSTRAINT uk_producto_sku UNIQUE (SKU);

-- ============================================================================
-- FOREIGN KEY CONSTRAINTS
-- ============================================================================

-- Ciudades → Pais
ALTER TABLE Ciudades
    ADD CONSTRAINT fk_ciudad_pais 
    FOREIGN KEY (IdPais) 
    REFERENCES Pais(IdPais)
    ON DELETE RESTRICT
    ON UPDATE CASCADE;

-- Clientes → Pais
ALTER TABLE Clientes
    ADD CONSTRAINT fk_cliente_pais 
    FOREIGN KEY (IdPais) 
    REFERENCES Pais(IdPais)
    ON DELETE RESTRICT
    ON UPDATE CASCADE;

-- Clientes → Ciudades
ALTER TABLE Clientes
    ADD CONSTRAINT fk_cliente_ciudad 
    FOREIGN KEY (IdCiudad) 
    REFERENCES Ciudades(IdCiudad)
    ON DELETE RESTRICT
    ON UPDATE CASCADE;

-- Productos → Clases
ALTER TABLE Productos
    ADD CONSTRAINT fk_producto_clase 
    FOREIGN KEY (IdTipo) 
    REFERENCES Clases(IdTipo)
    ON DELETE RESTRICT
    ON UPDATE CASCADE;

-- Ordenes → Clientes
ALTER TABLE Ordenes
    ADD CONSTRAINT fk_orden_cliente 
    FOREIGN KEY (IdCliente) 
    REFERENCES Clientes(IdCliente)
    ON DELETE RESTRICT
    ON UPDATE CASCADE;

-- Items → Ordenes
ALTER TABLE Items
    ADD CONSTRAINT fk_item_orden 
    FOREIGN KEY (IdOrden) 
    REFERENCES Ordenes(IdOrden)
    ON DELETE CASCADE
    ON UPDATE CASCADE;

-- Items → Productos
ALTER TABLE Items
    ADD CONSTRAINT fk_item_producto 
    FOREIGN KEY (IdProducto) 
    REFERENCES Productos(IdProducto)
    ON DELETE RESTRICT
    ON UPDATE CASCADE;

-- ============================================================================
-- CHECK CONSTRAINTS (MySQL 8.0.16+)
-- ============================================================================

-- Productos: Stock no negativo
ALTER TABLE Productos
    ADD CONSTRAINT chk_producto_stock_positivo 
    CHECK (Stock >= 0);

-- Productos: Valor_venta mayor que Valor_costo
ALTER TABLE Productos
    ADD CONSTRAINT chk_producto_precios 
    CHECK (Valor_venta > Valor_costo);

-- Items: Cantidad positiva
ALTER TABLE Items
    ADD CONSTRAINT chk_item_cantidad_positiva 
    CHECK (Cantidad > 0);

-- Items: PrecioVenta positivo
ALTER TABLE Items
    ADD CONSTRAINT chk_item_precio_positivo 
    CHECK (PrecioVenta > 0);

-- ============================================================================
-- Verificación de constraints
-- ============================================================================
SELECT 'Constraints creados exitosamente' AS Status;

-- Mostrar foreign keys
SELECT 
    TABLE_NAME,
    CONSTRAINT_NAME,
    REFERENCED_TABLE_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'ecommerce_db'
AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME;

-- Made with Bob
