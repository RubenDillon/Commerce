#!/bin/bash
# ============================================================================
# Script: 04-setup-complete.sh
# Descripción: Instalación completa del esquema y datos iniciales
# Versión: 1.0.0
# Fecha: 2026-06-25
# ============================================================================

set -e

echo "============================================================================"
echo "Instalación Completa del Sistema E-Commerce"
echo "============================================================================"
echo ""

# Verificar que se ejecuta como root
if [ "$EUID" -ne 0 ]; then 
    echo "ERROR: Este script debe ejecutarse como root"
    exit 1
fi

# Verificar que MySQL está corriendo
if ! systemctl is-active --quiet mysqld; then
    echo "ERROR: MySQL no está corriendo"
    exit 1
fi

# Verificar que existe la base de datos
if ! mysql -u root -e "USE ecommerce_db" 2>/dev/null; then
    echo "ERROR: La base de datos ecommerce_db no existe"
    echo "Ejecute primero: ./03-create-database.sh"
    exit 1
fi

# Obtener directorio base
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
BASE_DIR="$(dirname "$SCRIPT_DIR")"

echo "Directorio base: $BASE_DIR"
echo ""

# Solicitar contraseña de admin
read -sp "Ingrese la contraseña de ecommerce_admin: " ADMIN_PASSWORD
echo ""
echo ""

# Verificar credenciales
if ! mysql -u ecommerce_admin -p"${ADMIN_PASSWORD}" -e "SELECT 1" 2>/dev/null; then
    echo "ERROR: Credenciales incorrectas"
    exit 1
fi

echo "============================================================================"
echo "Paso 1: Creando esquema de base de datos"
echo "============================================================================"
echo ""

echo "1.1 Creando tablas..."
mysql -u ecommerce_admin -p"${ADMIN_PASSWORD}" ecommerce_db < "${BASE_DIR}/schema/01-create-tables.sql"
echo "✓ Tablas creadas"

echo ""
echo "1.2 Creando constraints..."
mysql -u ecommerce_admin -p"${ADMIN_PASSWORD}" ecommerce_db < "${BASE_DIR}/schema/02-create-constraints.sql"
echo "✓ Constraints creados"

echo ""
echo "1.3 Creando índices..."
mysql -u ecommerce_admin -p"${ADMIN_PASSWORD}" ecommerce_db < "${BASE_DIR}/schema/03-create-indexes.sql"
echo "✓ Índices creados"

echo ""
echo "1.4 Creando triggers..."
mysql -u ecommerce_admin -p"${ADMIN_PASSWORD}" ecommerce_db < "${BASE_DIR}/schema/04-create-triggers.sql"
echo "✓ Triggers creados"

echo ""
echo "============================================================================"
echo "Paso 2: Cargando datos iniciales"
echo "============================================================================"
echo ""

echo "2.1 Insertando países..."
mysql -u ecommerce_admin -p"${ADMIN_PASSWORD}" ecommerce_db < "${BASE_DIR}/data/01-insert-paises.sql"
echo "✓ 5 países insertados"

echo ""
echo "2.2 Insertando ciudades..."
mysql -u ecommerce_admin -p"${ADMIN_PASSWORD}" ecommerce_db < "${BASE_DIR}/data/02-insert-ciudades.sql"
echo "✓ 50 ciudades insertadas"

echo ""
echo "2.3 Insertando categorías de productos..."
mysql -u ecommerce_admin -p"${ADMIN_PASSWORD}" ecommerce_db < "${BASE_DIR}/data/03-insert-clases.sql"
echo "✓ 20 categorías insertadas"

echo ""
echo "2.4 Insertando productos..."
mysql -u ecommerce_admin -p"${ADMIN_PASSWORD}" ecommerce_db < "${BASE_DIR}/data/04-insert-productos.sql"
echo "✓ 50 productos insertados"

echo ""
echo "============================================================================"
echo "Paso 3: Creando stored procedures"
echo "============================================================================"
echo ""

echo "3.1 Procedures de clientes..."
mysql -u ecommerce_admin -p"${ADMIN_PASSWORD}" ecommerce_db < "${BASE_DIR}/procedures/sp-clientes.sql"
echo "✓ Procedures de clientes creados"

echo ""
echo "3.2 Procedures de productos..."
mysql -u ecommerce_admin -p"${ADMIN_PASSWORD}" ecommerce_db < "${BASE_DIR}/procedures/sp-productos.sql"
echo "✓ Procedures de productos creados"

echo ""
echo "3.3 Procedures de órdenes..."
mysql -u ecommerce_admin -p"${ADMIN_PASSWORD}" ecommerce_db < "${BASE_DIR}/procedures/sp-ordenes.sql"
echo "✓ Procedures de órdenes creados"

echo ""
echo "============================================================================"
echo "Paso 4: Creando vistas"
echo "============================================================================"
echo ""

mysql -u ecommerce_admin -p"${ADMIN_PASSWORD}" ecommerce_db < "${BASE_DIR}/views/create-views.sql"
echo "✓ Vistas creadas"

echo ""
echo "============================================================================"
echo "Paso 5: Verificando instalación"
echo "============================================================================"
echo ""

# Verificar tablas
echo "Verificando tablas..."
TABLE_COUNT=$(mysql -u ecommerce_admin -p"${ADMIN_PASSWORD}" ecommerce_db -sN -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = 'ecommerce_db' AND table_type = 'BASE TABLE'")
echo "✓ Tablas creadas: $TABLE_COUNT"

# Verificar datos
echo ""
echo "Verificando datos iniciales..."
PAIS_COUNT=$(mysql -u ecommerce_admin -p"${ADMIN_PASSWORD}" ecommerce_db -sN -e "SELECT COUNT(*) FROM Pais")
CIUDAD_COUNT=$(mysql -u ecommerce_admin -p"${ADMIN_PASSWORD}" ecommerce_db -sN -e "SELECT COUNT(*) FROM Ciudades")
CLASE_COUNT=$(mysql -u ecommerce_admin -p"${ADMIN_PASSWORD}" ecommerce_db -sN -e "SELECT COUNT(*) FROM Clases")
PRODUCTO_COUNT=$(mysql -u ecommerce_admin -p"${ADMIN_PASSWORD}" ecommerce_db -sN -e "SELECT COUNT(*) FROM Productos")

echo "  - Países: $PAIS_COUNT"
echo "  - Ciudades: $CIUDAD_COUNT"
echo "  - Categorías: $CLASE_COUNT"
echo "  - Productos: $PRODUCTO_COUNT"

# Verificar procedures
echo ""
echo "Verificando stored procedures..."
PROC_COUNT=$(mysql -u ecommerce_admin -p"${ADMIN_PASSWORD}" ecommerce_db -sN -e "SELECT COUNT(*) FROM information_schema.routines WHERE routine_schema = 'ecommerce_db' AND routine_type = 'PROCEDURE'")
echo "✓ Stored procedures: $PROC_COUNT"

# Verificar vistas
echo ""
echo "Verificando vistas..."
VIEW_COUNT=$(mysql -u ecommerce_admin -p"${ADMIN_PASSWORD}" ecommerce_db -sN -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = 'ecommerce_db' AND table_type = 'VIEW'")
echo "✓ Vistas: $VIEW_COUNT"

# Verificar triggers
echo ""
echo "Verificando triggers..."
TRIGGER_COUNT=$(mysql -u ecommerce_admin -p"${ADMIN_PASSWORD}" ecommerce_db -sN -e "SELECT COUNT(*) FROM information_schema.triggers WHERE trigger_schema = 'ecommerce_db'")
echo "✓ Triggers: $TRIGGER_COUNT"

echo ""
echo "============================================================================"
echo "✓ INSTALACIÓN COMPLETADA EXITOSAMENTE"
echo "============================================================================"
echo ""
echo "Resumen de la instalación:"
echo "  - Base de datos: ecommerce_db"
echo "  - Tablas: $TABLE_COUNT"
echo "  - Países: $PAIS_COUNT"
echo "  - Ciudades: $CIUDAD_COUNT"
echo "  - Categorías: $CLASE_COUNT"
echo "  - Productos: $PRODUCTO_COUNT"
echo "  - Stored Procedures: $PROC_COUNT"
echo "  - Vistas: $VIEW_COUNT"
echo "  - Triggers: $TRIGGER_COUNT"
echo ""
echo "El sistema está listo para usar!"
echo ""
echo "Próximos pasos:"
echo "  1. Configurar backup automático: cd ../backup && ./setup-backup.sh"
echo "  2. Ejecutar pruebas: mysql -u ecommerce_admin -p ecommerce_db < ../testing/test-database.sql"
echo "  3. Proceder con instalación del Middleware: scp -r middleware/ root@10.241.128.140:/tmp/ && ssh root@10.241.128.140 'cd /tmp/middleware/scripts && chmod +x *.sh && ./install-middleware.sh'"
echo ""
echo "============================================================================"

# Made with Bob
