-- ============================================================================
-- Script: 01-insert-paises.sql
-- Descripción: Inserción de datos iniciales de países
-- Base de Datos: ecommerce_db
-- Versión: 1.0.0
-- Fecha: 2026-06-25
-- ============================================================================

USE ecommerce_db;

-- Limpiar tabla si tiene datos
DELETE FROM Pais;

-- Reiniciar auto_increment
ALTER TABLE Pais AUTO_INCREMENT = 1;

-- ============================================================================
-- Inserción de 5 países
-- ============================================================================

INSERT INTO Pais (Nombre) VALUES
('Argentina'),
('Chile'),
('Uruguay'),
('Paraguay'),
('Brasil');

-- ============================================================================
-- Verificación de datos insertados
-- ============================================================================
SELECT 'Países insertados exitosamente' AS Status;

SELECT 
    IdPais,
    Nombre
FROM Pais
ORDER BY IdPais;

SELECT COUNT(*) as 'Total Países' FROM Pais;

-- Made with Bob
