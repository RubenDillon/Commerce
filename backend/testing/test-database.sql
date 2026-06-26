-- ============================================================================
-- Script: test-database.sql
-- Descripción: Script de testing y validación de la base de datos
-- Base de Datos: ecommerce_db
-- Versión: 1.0.0
-- Fecha: 2026-06-25
-- ============================================================================

USE ecommerce_db;

SELECT '============================================================================' AS '';
SELECT 'INICIO DE PRUEBAS DE BASE DE DATOS' AS '';
SELECT '============================================================================' AS '';
SELECT '' AS '';

-- ============================================================================
-- TEST 1: Verificar existencia de tablas
-- ============================================================================
SELECT '============================================================================' AS '';
SELECT 'TEST 1: Verificación de Tablas' AS '';
SELECT '============================================================================' AS '';

SELECT 
    TABLE_NAME as Tabla,
    TABLE_ROWS as Filas_Aprox,
    ROUND((DATA_LENGTH + INDEX_LENGTH) / 1024 / 1024, 2) as 'Tamaño_MB'
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'ecommerce_db'
AND TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;

SELECT 
    CASE 
        WHEN COUNT(*) = 7 THEN '✓ PASS: 7 tablas encontradas'
        ELSE CONCAT('✗ FAIL: Se esperaban 7 tablas, se encontraron ', COUNT(*))
    END AS Resultado
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'ecommerce_db'
AND TABLE_TYPE = 'BASE TABLE';

SELECT '' AS '';

-- ============================================================================
-- TEST 2: Verificar datos iniciales
-- ============================================================================
SELECT '============================================================================' AS '';
SELECT 'TEST 2: Verificación de Datos Iniciales' AS '';
SELECT '============================================================================' AS '';

SELECT 
    'Pais' as Tabla,
    COUNT(*) as Registros,
    CASE WHEN COUNT(*) = 5 THEN '✓ PASS' ELSE '✗ FAIL' END as Estado
FROM Pais
UNION ALL
SELECT 
    'Ciudades',
    COUNT(*),
    CASE WHEN COUNT(*) = 50 THEN '✓ PASS' ELSE '✗ FAIL' END
FROM Ciudades
UNION ALL
SELECT 
    'Clases',
    COUNT(*),
    CASE WHEN COUNT(*) = 20 THEN '✓ PASS' ELSE '✗ FAIL' END
FROM Clases
UNION ALL
SELECT 
    'Productos',
    COUNT(*),
    CASE WHEN COUNT(*) = 50 THEN '✓ PASS' ELSE '✗ FAIL' END
FROM Productos;

SELECT '' AS '';

-- ============================================================================
-- TEST 3: Verificar constraints y foreign keys
-- ============================================================================
SELECT '============================================================================' AS '';
SELECT 'TEST 3: Verificación de Foreign Keys' AS '';
SELECT '============================================================================' AS '';

SELECT 
    TABLE_NAME as Tabla,
    CONSTRAINT_NAME as Constraint,
    REFERENCED_TABLE_NAME as 'Tabla_Referenciada'
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'ecommerce_db'
AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME;

SELECT 
    CASE 
        WHEN COUNT(*) >= 7 THEN '✓ PASS: Foreign keys configurados'
        ELSE '✗ FAIL: Faltan foreign keys'
    END AS Resultado
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'ecommerce_db'
AND REFERENCED_TABLE_NAME IS NOT NULL;

SELECT '' AS '';

-- ============================================================================
-- TEST 4: Verificar triggers
-- ============================================================================
SELECT '============================================================================' AS '';
SELECT 'TEST 4: Verificación de Triggers' AS '';
SELECT '============================================================================' AS '';

SELECT 
    TRIGGER_NAME as Trigger,
    EVENT_MANIPULATION as Evento,
    EVENT_OBJECT_TABLE as Tabla,
    ACTION_TIMING as Timing
FROM information_schema.TRIGGERS
WHERE TRIGGER_SCHEMA = 'ecommerce_db'
ORDER BY EVENT_OBJECT_TABLE, ACTION_TIMING;

SELECT 
    CASE 
        WHEN COUNT(*) >= 4 THEN '✓ PASS: Triggers configurados'
        ELSE '✗ FAIL: Faltan triggers'
    END AS Resultado
FROM information_schema.TRIGGERS
WHERE TRIGGER_SCHEMA = 'ecommerce_db';

SELECT '' AS '';

-- ============================================================================
-- TEST 5: Verificar stored procedures
-- ============================================================================
SELECT '============================================================================' AS '';
SELECT 'TEST 5: Verificación de Stored Procedures' AS '';
SELECT '============================================================================' AS '';

SELECT 
    ROUTINE_NAME as Procedure,
    ROUTINE_TYPE as Tipo
FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA = 'ecommerce_db'
ORDER BY ROUTINE_NAME;

SELECT 
    CASE 
        WHEN COUNT(*) >= 10 THEN '✓ PASS: Stored procedures configurados'
        ELSE CONCAT('✗ FAIL: Se esperaban al menos 10, se encontraron ', COUNT(*))
    END AS Resultado
FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA = 'ecommerce_db';

SELECT '' AS '';

-- ============================================================================
-- TEST 6: Verificar vistas
-- ============================================================================
SELECT '============================================================================' AS '';
SELECT 'TEST 6: Verificación de Vistas' AS '';
SELECT '============================================================================' AS '';

SELECT 
    TABLE_NAME as Vista
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'ecommerce_db'
AND TABLE_TYPE = 'VIEW'
ORDER BY TABLE_NAME;

SELECT 
    CASE 
        WHEN COUNT(*) >= 6 THEN '✓ PASS: Vistas configuradas'
        ELSE CONCAT('✗ FAIL: Se esperaban al menos 6, se encontraron ', COUNT(*))
    END AS Resultado
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'ecommerce_db'
AND TABLE_TYPE = 'VIEW';

SELECT '' AS '';

-- ============================================================================
-- TEST 7: Verificar índices
-- ============================================================================
SELECT '============================================================================' AS '';
SELECT 'TEST 7: Verificación de Índices' AS '';
SELECT '============================================================================' AS '';

SELECT 
    TABLE_NAME as Tabla,
    COUNT(DISTINCT INDEX_NAME) as Total_Indices
FROM information_schema.STATISTICS
WHERE TABLE_SCHEMA = 'ecommerce_db'
GROUP BY TABLE_NAME
ORDER BY TABLE_NAME;

SELECT '' AS '';

-- ============================================================================
-- TEST 8: Probar trigger de validación ciudad-país
-- ============================================================================
SELECT '============================================================================' AS '';
SELECT 'TEST 8: Prueba de Trigger de Validación Ciudad-País' AS '';
SELECT '============================================================================' AS '';

-- Intentar insertar cliente con ciudad que no pertenece al país
SET @test_result = 'FAIL';

-- Crear handler para capturar error
BEGIN
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
    BEGIN
        SET @test_result = 'PASS';
    END;
    
    -- Intentar insertar (debe fallar)
    INSERT INTO Clientes (Nombre, Direccion, IdCiudad, IdPais, Email)
    VALUES ('Test Cliente', 'Test Dir', 1, 2, 'test@test.com');
    
    -- Si llegamos aquí, el trigger no funcionó
    DELETE FROM Clientes WHERE Email = 'test@test.com';
END;

SELECT 
    CASE 
        WHEN @test_result = 'PASS' THEN '✓ PASS: Trigger de validación funciona correctamente'
        ELSE '✗ FAIL: Trigger de validación no funciona'
    END AS Resultado;

SELECT '' AS '';

-- ============================================================================
-- TEST 9: Verificar integridad de datos
-- ============================================================================
SELECT '============================================================================' AS '';
SELECT 'TEST 9: Verificación de Integridad de Datos' AS '';
SELECT '============================================================================' AS '';

-- Verificar que todas las ciudades tienen país válido
SELECT 
    CASE 
        WHEN COUNT(*) = 0 THEN '✓ PASS: Todas las ciudades tienen país válido'
        ELSE CONCAT('✗ FAIL: ', COUNT(*), ' ciudades sin país válido')
    END AS 'Ciudades-País'
FROM Ciudades c
LEFT JOIN Pais p ON c.IdPais = p.IdPais
WHERE p.IdPais IS NULL;

-- Verificar que todos los productos tienen clase válida
SELECT 
    CASE 
        WHEN COUNT(*) = 0 THEN '✓ PASS: Todos los productos tienen clase válida'
        ELSE CONCAT('✗ FAIL: ', COUNT(*), ' productos sin clase válida')
    END AS 'Productos-Clases'
FROM Productos pr
LEFT JOIN Clases cl ON pr.IdTipo = cl.IdTipo
WHERE cl.IdTipo IS NULL;

-- Verificar que todos los productos tienen precios válidos
SELECT 
    CASE 
        WHEN COUNT(*) = 0 THEN '✓ PASS: Todos los productos tienen precios válidos'
        ELSE CONCAT('✗ FAIL: ', COUNT(*), ' productos con precios inválidos')
    END AS 'Precios-Productos'
FROM Productos
WHERE Valor_venta <= Valor_costo OR Valor_venta <= 0 OR Valor_costo <= 0;

SELECT '' AS '';

-- ============================================================================
-- TEST 10: Verificar stock de productos
-- ============================================================================
SELECT '============================================================================' AS '';
SELECT 'TEST 10: Verificación de Stock' AS '';
SELECT '============================================================================' AS '';

SELECT 
    COUNT(*) as 'Productos_Con_Stock',
    SUM(Stock) as 'Stock_Total',
    AVG(Stock) as 'Stock_Promedio',
    MIN(Stock) as 'Stock_Minimo',
    MAX(Stock) as 'Stock_Maximo'
FROM Productos;

SELECT 
    CASE 
        WHEN COUNT(*) = 0 THEN '✓ PASS: No hay productos con stock negativo'
        ELSE CONCAT('✗ FAIL: ', COUNT(*), ' productos con stock negativo')
    END AS Resultado
FROM Productos
WHERE Stock < 0;

SELECT '' AS '';

-- ============================================================================
-- RESUMEN DE PRUEBAS
-- ============================================================================
SELECT '============================================================================' AS '';
SELECT 'RESUMEN DE PRUEBAS' AS '';
SELECT '============================================================================' AS '';

SELECT 
    'Tablas' as Componente,
    (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = 'ecommerce_db' AND TABLE_TYPE = 'BASE TABLE') as Total,
    7 as Esperado,
    CASE WHEN (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = 'ecommerce_db' AND TABLE_TYPE = 'BASE TABLE') = 7 THEN '✓' ELSE '✗' END as Estado
UNION ALL
SELECT 
    'Países',
    (SELECT COUNT(*) FROM Pais),
    5,
    CASE WHEN (SELECT COUNT(*) FROM Pais) = 5 THEN '✓' ELSE '✗' END
UNION ALL
SELECT 
    'Ciudades',
    (SELECT COUNT(*) FROM Ciudades),
    50,
    CASE WHEN (SELECT COUNT(*) FROM Ciudades) = 50 THEN '✓' ELSE '✗' END
UNION ALL
SELECT 
    'Categorías',
    (SELECT COUNT(*) FROM Clases),
    20,
    CASE WHEN (SELECT COUNT(*) FROM Clases) = 20 THEN '✓' ELSE '✗' END
UNION ALL
SELECT 
    'Productos',
    (SELECT COUNT(*) FROM Productos),
    50,
    CASE WHEN (SELECT COUNT(*) FROM Productos) = 50 THEN '✓' ELSE '✗' END
UNION ALL
SELECT 
    'Foreign Keys',
    (SELECT COUNT(*) FROM information_schema.KEY_COLUMN_USAGE WHERE TABLE_SCHEMA = 'ecommerce_db' AND REFERENCED_TABLE_NAME IS NOT NULL),
    7,
    CASE WHEN (SELECT COUNT(*) FROM information_schema.KEY_COLUMN_USAGE WHERE TABLE_SCHEMA = 'ecommerce_db' AND REFERENCED_TABLE_NAME IS NOT NULL) >= 7 THEN '✓' ELSE '✗' END
UNION ALL
SELECT 
    'Triggers',
    (SELECT COUNT(*) FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA = 'ecommerce_db'),
    4,
    CASE WHEN (SELECT COUNT(*) FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA = 'ecommerce_db') >= 4 THEN '✓' ELSE '✗' END
UNION ALL
SELECT 
    'Stored Procedures',
    (SELECT COUNT(*) FROM information_schema.ROUTINES WHERE ROUTINE_SCHEMA = 'ecommerce_db'),
    10,
    CASE WHEN (SELECT COUNT(*) FROM information_schema.ROUTINES WHERE ROUTINE_SCHEMA = 'ecommerce_db') >= 10 THEN '✓' ELSE '✗' END
UNION ALL
SELECT 
    'Vistas',
    (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = 'ecommerce_db' AND TABLE_TYPE = 'VIEW'),
    6,
    CASE WHEN (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = 'ecommerce_db' AND TABLE_TYPE = 'VIEW') >= 6 THEN '✓' ELSE '✗' END;

SELECT '' AS '';
SELECT '============================================================================' AS '';
SELECT 'FIN DE PRUEBAS' AS '';
SELECT '============================================================================' AS '';

-- Made with Bob
