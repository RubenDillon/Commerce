-- ============================================================================
-- Script: 02-insert-ciudades.sql
-- Descripción: Inserción de 50 ciudades (10 por país)
-- Base de Datos: ecommerce_db
-- Versión: 1.0.0
-- Fecha: 2026-06-25
-- ============================================================================

USE ecommerce_db;

-- Limpiar tabla si tiene datos
DELETE FROM Ciudades;

-- Reiniciar auto_increment
ALTER TABLE Ciudades AUTO_INCREMENT = 1;

-- ============================================================================
-- Inserción de ciudades por país
-- ============================================================================

-- Argentina (IdPais = 1) - 10 ciudades
INSERT INTO Ciudades (IdPais, Ciudad) VALUES
(1, 'Buenos Aires'),
(1, 'Córdoba'),
(1, 'Rosario'),
(1, 'Mendoza'),
(1, 'La Plata'),
(1, 'San Miguel de Tucumán'),
(1, 'Mar del Plata'),
(1, 'Salta'),
(1, 'Santa Fe'),
(1, 'San Juan');

-- Chile (IdPais = 2) - 10 ciudades
INSERT INTO Ciudades (IdPais, Ciudad) VALUES
(2, 'Santiago'),
(2, 'Valparaíso'),
(2, 'Concepción'),
(2, 'La Serena'),
(2, 'Antofagasta'),
(2, 'Temuco'),
(2, 'Rancagua'),
(2, 'Talca'),
(2, 'Arica'),
(2, 'Puerto Montt');

-- Uruguay (IdPais = 3) - 10 ciudades
INSERT INTO Ciudades (IdPais, Ciudad) VALUES
(3, 'Montevideo'),
(3, 'Salto'),
(3, 'Paysandú'),
(3, 'Las Piedras'),
(3, 'Rivera'),
(3, 'Maldonado'),
(3, 'Tacuarembó'),
(3, 'Melo'),
(3, 'Mercedes'),
(3, 'Artigas');

-- Paraguay (IdPais = 4) - 10 ciudades
INSERT INTO Ciudades (IdPais, Ciudad) VALUES
(4, 'Asunción'),
(4, 'Ciudad del Este'),
(4, 'San Lorenzo'),
(4, 'Luque'),
(4, 'Capiatá'),
(4, 'Lambaré'),
(4, 'Fernando de la Mora'),
(4, 'Limpio'),
(4, 'Ñemby'),
(4, 'Encarnación');

-- Brasil (IdPais = 5) - 10 ciudades
INSERT INTO Ciudades (IdPais, Ciudad) VALUES
(5, 'São Paulo'),
(5, 'Rio de Janeiro'),
(5, 'Brasília'),
(5, 'Salvador'),
(5, 'Fortaleza'),
(5, 'Belo Horizonte'),
(5, 'Manaus'),
(5, 'Curitiba'),
(5, 'Recife'),
(5, 'Porto Alegre');

-- ============================================================================
-- Verificación de datos insertados
-- ============================================================================
SELECT 'Ciudades insertadas exitosamente' AS Status;

-- Mostrar ciudades por país
SELECT 
    p.Nombre as País,
    c.Ciudad,
    c.IdCiudad
FROM Ciudades c
JOIN Pais p ON c.IdPais = p.IdPais
ORDER BY p.Nombre, c.Ciudad;

-- Contar ciudades por país
SELECT 
    p.Nombre as País,
    COUNT(*) as 'Total Ciudades'
FROM Ciudades c
JOIN Pais p ON c.IdPais = p.IdPais
GROUP BY p.IdPais, p.Nombre
ORDER BY p.Nombre;

SELECT COUNT(*) as 'Total Ciudades' FROM Ciudades;

-- Made with Bob
