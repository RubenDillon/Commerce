-- ============================================================================
-- Script: 04-insert-productos.sql
-- Descripción: Inserción de 50 productos con imágenes y precios
-- Base de Datos: ecommerce_db
-- Versión: 1.0.0
-- Fecha: 2026-06-25
-- Nota: Precios basados en mercado argentino 2026
--       Valor_costo = Valor_venta - 30%
-- ============================================================================

USE ecommerce_db;

-- Limpiar tabla si tiene datos
DELETE FROM Productos;

-- Reiniciar auto_increment
ALTER TABLE Productos AUTO_INCREMENT = 1;

-- ============================================================================
-- Inserción de 50 productos
-- ============================================================================

-- ELECTRÓNICOS (IdTipo = 1) - 5 productos
INSERT INTO Productos (Nombre, SKU, IdTipo, Stock, Foto, Valor_costo, Valor_venta) VALUES
('PlayStation 5', 100001, 1, 50, 'https://images.unsplash.com/photo-1606813907291-d86efa9b94db', 350000.00, 500000.00),
('Nintendo Switch 2', 100002, 1, 75, 'https://images.unsplash.com/photo-1578303512597-81e6cc155b3e', 245000.00, 350000.00),
('Xbox Series X', 100003, 1, 40, 'https://images.unsplash.com/photo-1621259182978-fbf93132d53d', 315000.00, 450000.00),
('Smart TV Samsung 55"', 100004, 1, 30, 'https://images.unsplash.com/photo-1593359677879-a4bb92f829d1', 420000.00, 600000.00),
('Auriculares Sony WH-1000XM5', 100005, 1, 100, 'https://images.unsplash.com/photo-1546435770-a3e426bf472b', 210000.00, 300000.00);

-- INDUMENTARIA (IdTipo = 2) - 5 productos
INSERT INTO Productos (Nombre, SKU, IdTipo, Stock, Foto, Valor_costo, Valor_venta) VALUES
('Zapatillas Nike Air Max', 200001, 2, 120, 'https://images.unsplash.com/photo-1542291026-7eec264c27ff', 70000.00, 100000.00),
('Zapatillas Adidas Ultraboost', 200002, 2, 100, 'https://images.unsplash.com/photo-1608231387042-66d1773070a5', 84000.00, 120000.00),
('Remera Nike Dri-FIT', 200003, 2, 200, 'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab', 14000.00, 20000.00),
('Jean Levi\'s 501', 200004, 2, 150, 'https://images.unsplash.com/photo-1542272604-787c3835535d', 35000.00, 50000.00),
('Campera The North Face', 200005, 2, 80, 'https://images.unsplash.com/photo-1551028719-00167b16eac5', 140000.00, 200000.00);

-- ELECTRODOMÉSTICOS (IdTipo = 3) - 5 productos
INSERT INTO Productos (Nombre, SKU, IdTipo, Stock, Foto, Valor_costo, Valor_venta) VALUES
('Heladera Samsung No Frost', 300001, 3, 25, 'https://images.unsplash.com/photo-1571175443880-49e1d25b2bc5', 560000.00, 800000.00),
('Lavarropas LG 8kg', 300002, 3, 30, 'https://images.unsplash.com/photo-1626806787461-102c1bfaaea1', 350000.00, 500000.00),
('Microondas Whirlpool', 300003, 3, 50, 'https://images.unsplash.com/photo-1585659722983-3a675dabf23d', 70000.00, 100000.00),
('Aire Acondicionado Split 3000W', 300004, 3, 20, 'https://images.unsplash.com/photo-1631545806609-7e7c0e2e0e0e', 280000.00, 400000.00),
('Aspiradora Robot iRobot', 300005, 3, 40, 'https://images.unsplash.com/photo-1558317374-067fb5f30001', 210000.00, 300000.00);

-- PRODUCTOS DE BELLEZA (IdTipo = 4) - 5 productos
INSERT INTO Productos (Nombre, SKU, IdTipo, Stock, Foto, Valor_costo, Valor_venta) VALUES
('Set Maquillaje MAC', 400001, 4, 60, 'https://images.unsplash.com/photo-1512496015851-a90fb38ba796', 42000.00, 60000.00),
('Perfume Chanel N°5', 400002, 4, 80, 'https://images.unsplash.com/photo-1541643600914-78b084683601', 105000.00, 150000.00),
('Crema Facial La Roche-Posay', 400003, 4, 150, 'https://images.unsplash.com/photo-1556228578-8c89e6adf883', 21000.00, 30000.00),
('Shampoo Kerastase', 400004, 4, 200, 'https://images.unsplash.com/photo-1535585209827-a15fcdbc4c2d', 14000.00, 20000.00),
('Sérum Facial The Ordinary', 400005, 4, 120, 'https://images.unsplash.com/photo-1620916566398-39f1143ab7be', 10500.00, 15000.00);

-- DEPORTES Y FITNESS (IdTipo = 5) - 5 productos
INSERT INTO Productos (Nombre, SKU, IdTipo, Stock, Foto, Valor_costo, Valor_venta) VALUES
('Bicicleta Mountain Bike', 500001, 5, 35, 'https://images.unsplash.com/photo-1576435728678-68d0fbf94e91', 210000.00, 300000.00),
('Cinta de Correr Profesional', 500002, 5, 15, 'https://images.unsplash.com/photo-1538805060514-97d9cc17730c', 420000.00, 600000.00),
('Set Pesas Ajustables 20kg', 500003, 5, 50, 'https://images.unsplash.com/photo-1517836357463-d25dfeac3438', 35000.00, 50000.00),
('Colchoneta Yoga Premium', 500004, 5, 100, 'https://images.unsplash.com/photo-1601925260368-ae2f83cf8b7f', 7000.00, 10000.00),
('Pelota Fútbol Adidas', 500005, 5, 80, 'https://images.unsplash.com/photo-1614632537423-1e6c2e7e0aab', 14000.00, 20000.00);

-- HOGAR Y DECORACIÓN (IdTipo = 6) - 5 productos
INSERT INTO Productos (Nombre, SKU, IdTipo, Stock, Foto, Valor_costo, Valor_venta) VALUES
('Sillón Reclinable Cuero', 600001, 6, 25, 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc', 140000.00, 200000.00),
('Juego de Sábanas King Size', 600002, 6, 100, 'https://images.unsplash.com/photo-1631049307264-da0ec9d70304', 21000.00, 30000.00),
('Lámpara de Pie Moderna', 600003, 6, 60, 'https://images.unsplash.com/photo-1507473885765-e6ed057f782c', 28000.00, 40000.00),
('Alfombra Persa 2x3m', 600004, 6, 40, 'https://images.unsplash.com/photo-1600166898405-da9535204843', 70000.00, 100000.00),
('Espejo Decorativo Grande', 600005, 6, 50, 'https://images.unsplash.com/photo-1618220179428-22790b461013', 35000.00, 50000.00);

-- JUGUETES Y JUEGOS (IdTipo = 7) - 5 productos
INSERT INTO Productos (Nombre, SKU, IdTipo, Stock, Foto, Valor_costo, Valor_venta) VALUES
('LEGO Star Wars Millennium Falcon', 700001, 7, 45, 'https://images.unsplash.com/photo-1587654780291-39c9404d746b', 70000.00, 100000.00),
('Muñeca Barbie Dreamhouse', 700002, 7, 60, 'https://images.unsplash.com/photo-1566576721346-d4a3b4eaeb55', 42000.00, 60000.00),
('Hot Wheels Pista Mega', 700003, 7, 80, 'https://images.unsplash.com/photo-1558060370-d644479cb6f7', 21000.00, 30000.00),
('Puzzle 3D Torre Eiffel', 700004, 7, 100, 'https://images.unsplash.com/photo-1587654780291-39c9404d746b', 14000.00, 20000.00),
('Monopoly Edición Especial', 700005, 7, 70, 'https://images.unsplash.com/photo-1611891487603-3c5c4d1e8e4e', 17500.00, 25000.00);

-- LIBROS Y PAPELERÍA (IdTipo = 8) - 5 productos
INSERT INTO Productos (Nombre, SKU, IdTipo, Stock, Foto, Valor_costo, Valor_venta) VALUES
('Kindle Paperwhite', 800001, 8, 50, 'https://images.unsplash.com/photo-1592496431122-2349e0fbc666', 105000.00, 150000.00),
('Set Moleskine Notebooks', 800002, 8, 120, 'https://images.unsplash.com/photo-1544716278-ca5e3f4abd8c', 21000.00, 30000.00),
('Libro "Cien Años de Soledad"', 800003, 8, 200, 'https://images.unsplash.com/photo-1512820790803-83ca734da794', 7000.00, 10000.00),
('Set Lapiceras Parker', 800004, 8, 100, 'https://images.unsplash.com/photo-1586075010923-2dd4570fb338', 14000.00, 20000.00),
('Agenda 2026 Premium', 800005, 8, 150, 'https://images.unsplash.com/photo-1531346878377-a5be20888e57', 10500.00, 15000.00);

-- COMPUTACIÓN (IdTipo = 18) - 5 productos
INSERT INTO Productos (Nombre, SKU, IdTipo, Stock, Foto, Valor_costo, Valor_venta) VALUES
('MacBook Pro M3 14"', 1800001, 18, 30, 'https://images.unsplash.com/photo-1517336714731-489689fd1ca8', 1400000.00, 2000000.00),
('Monitor LG UltraWide 34"', 1800002, 18, 40, 'https://images.unsplash.com/photo-1527443224154-c4a3942d3acf', 280000.00, 400000.00),
('Teclado Mecánico Logitech', 1800003, 18, 80, 'https://images.unsplash.com/photo-1587829741301-dc798b83add3', 35000.00, 50000.00),
('Mouse Gamer Razer', 1800004, 18, 100, 'https://images.unsplash.com/photo-1527814050087-3793815479db', 21000.00, 30000.00),
('Webcam Logitech 4K', 1800005, 18, 60, 'https://images.unsplash.com/photo-1587825140708-dfaf72ae4b04', 42000.00, 60000.00);

-- CELULARES Y ACCESORIOS (IdTipo = 19) - 5 productos
INSERT INTO Productos (Nombre, SKU, IdTipo, Stock, Foto, Valor_costo, Valor_venta) VALUES
('iPhone 15 Pro Max 256GB', 1900001, 19, 40, 'https://images.unsplash.com/photo-1592286927505-b0c2e0a13e5f', 910000.00, 1300000.00),
('Samsung Galaxy S24 Ultra', 1900002, 19, 50, 'https://images.unsplash.com/photo-1610945415295-d9bbf067e59c', 700000.00, 1000000.00),
('AirPods Pro 2', 1900003, 19, 100, 'https://images.unsplash.com/photo-1606841837239-c5a1a4a07af7', 140000.00, 200000.00),
('Funda Spigen iPhone', 1900004, 19, 200, 'https://images.unsplash.com/photo-1601784551446-20c9e07cdbdb', 7000.00, 10000.00),
('Cargador Inalámbrico Anker', 1900005, 19, 150, 'https://images.unsplash.com/photo-1591290619762-c588f0e8e0f4', 14000.00, 20000.00);

-- ============================================================================
-- Verificación de datos insertados
-- ============================================================================
SELECT 'Productos insertados exitosamente' AS Status;

-- Mostrar productos por categoría
SELECT 
    c.Nombre as Categoría,
    p.Nombre as Producto,
    p.SKU,
    p.Stock,
    CONCAT('$', FORMAT(p.Valor_venta, 2)) as Precio,
    CONCAT(ROUND(((p.Valor_venta - p.Valor_costo) / p.Valor_venta * 100), 1), '%') as Margen
FROM Productos p
JOIN Clases c ON p.IdTipo = c.IdTipo
ORDER BY c.Nombre, p.Nombre;

-- Estadísticas generales
SELECT 
    c.Nombre as Categoría,
    COUNT(*) as 'Total Productos',
    SUM(p.Stock) as 'Stock Total',
    CONCAT('$', FORMAT(AVG(p.Valor_venta), 2)) as 'Precio Promedio'
FROM Productos p
JOIN Clases c ON p.IdTipo = c.IdTipo
GROUP BY c.IdTipo, c.Nombre
ORDER BY c.Nombre;

SELECT COUNT(*) as 'Total Productos' FROM Productos;
SELECT SUM(Stock) as 'Stock Total' FROM Productos;
SELECT CONCAT('$', FORMAT(AVG(Valor_venta), 2)) as 'Precio Promedio' FROM Productos;

-- Made with Bob
