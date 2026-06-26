-- ============================================================================
-- Script: 03-insert-clases.sql
-- Descripción: Inserción de 20 categorías de productos
-- Base de Datos: ecommerce_db
-- Versión: 1.0.0
-- Fecha: 2026-06-25
-- ============================================================================

USE ecommerce_db;

-- Limpiar tabla si tiene datos
DELETE FROM Clases;

-- Reiniciar auto_increment
ALTER TABLE Clases AUTO_INCREMENT = 1;

-- ============================================================================
-- Inserción de 20 categorías de productos
-- ============================================================================

INSERT INTO Clases (Nombre) VALUES
('Electrónicos'),
('Indumentaria'),
('Electrodomésticos'),
('Productos de Belleza'),
('Deportes y Fitness'),
('Hogar y Decoración'),
('Juguetes y Juegos'),
('Libros y Papelería'),
('Alimentos y Bebidas'),
('Salud y Cuidado Personal'),
('Automotriz'),
('Mascotas'),
('Bebés y Niños'),
('Jardín y Exterior'),
('Herramientas'),
('Música e Instrumentos'),
('Cámaras y Fotografía'),
('Computación'),
('Celulares y Accesorios'),
('Relojes y Joyería');

-- ============================================================================
-- Verificación de datos insertados
-- ============================================================================
SELECT 'Categorías de productos insertadas exitosamente' AS Status;

SELECT 
    IdTipo,
    Nombre
FROM Clases
ORDER BY IdTipo;

SELECT COUNT(*) as 'Total Categorías' FROM Clases;

-- Made with Bob
