#!/bin/bash
# ============================================================================
# Script: 03-create-database.sh
# Descripción: Creación de base de datos y usuarios
# Versión: 1.0.0
# Fecha: 2026-06-25
# ============================================================================

set -e

echo "============================================================================"
echo "Creación de Base de Datos E-Commerce"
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

# Verificar que existe archivo de configuración
if [ ! -f /root/.my.cnf ]; then
    echo "ERROR: No se encontró archivo de configuración de MySQL"
    echo "Ejecute primero: ./02-secure-mysql.sh"
    exit 1
fi

echo "Paso 1: Creando base de datos ecommerce_db..."
mysql -u root <<EOF
-- Crear base de datos
CREATE DATABASE IF NOT EXISTS ecommerce_db 
CHARACTER SET utf8mb4 
COLLATE utf8mb4_unicode_ci;

-- Verificar creación
SHOW DATABASES LIKE 'ecommerce_db';
EOF

echo "✓ Base de datos creada"
echo ""

# Solicitar contraseñas para usuarios
echo "Paso 2: Configuración de usuarios de base de datos"
echo ""
echo "Se crearán 3 usuarios:"
echo "  1. ecommerce_admin - Acceso completo (DDL + DML)"
echo "  2. ecommerce_app - Solo DML para aplicación"
echo "  3. ecommerce_readonly - Solo lectura"
echo ""

read -sp "Contraseña para ecommerce_admin: " ADMIN_PASSWORD
echo ""
read -sp "Contraseña para ecommerce_app: " APP_PASSWORD
echo ""
read -sp "Contraseña para ecommerce_readonly: " READONLY_PASSWORD
echo ""

if [ -z "$ADMIN_PASSWORD" ] || [ -z "$APP_PASSWORD" ] || [ -z "$READONLY_PASSWORD" ]; then
    echo "ERROR: Todas las contraseñas son requeridas"
    exit 1
fi

echo ""
echo "Paso 3: Creando usuarios..."

# Solicitar IP del middleware
echo ""
read -p "Ingrese la IP del servidor middleware (ej: 10.241.128.142): " MIDDLEWARE_IP

if [ -z "$MIDDLEWARE_IP" ]; then
    echo "ADVERTENCIA: No se especificó IP del middleware"
    echo "El usuario ecommerce_app solo podrá conectarse desde localhost"
    MIDDLEWARE_IP="localhost"
fi

mysql -u root <<EOF
-- Eliminar usuarios si existen
DROP USER IF EXISTS 'ecommerce_admin'@'localhost';
DROP USER IF EXISTS 'ecommerce_app'@'${MIDDLEWARE_IP}';
DROP USER IF EXISTS 'ecommerce_app'@'localhost';
DROP USER IF EXISTS 'ecommerce_readonly'@'%';

-- Crear usuario administrador
CREATE USER 'ecommerce_admin'@'localhost' IDENTIFIED BY '${ADMIN_PASSWORD}';
GRANT ALL PRIVILEGES ON ecommerce_db.* TO 'ecommerce_admin'@'localhost';

-- Crear usuario para aplicación
CREATE USER 'ecommerce_app'@'${MIDDLEWARE_IP}' IDENTIFIED BY '${APP_PASSWORD}';
GRANT SELECT, INSERT, UPDATE, DELETE, EXECUTE ON ecommerce_db.* TO 'ecommerce_app'@'${MIDDLEWARE_IP}';

-- Crear usuario de solo lectura
CREATE USER 'ecommerce_readonly'@'%' IDENTIFIED BY '${READONLY_PASSWORD}';
GRANT SELECT ON ecommerce_db.* TO 'ecommerce_readonly'@'%';

-- Aplicar privilegios
FLUSH PRIVILEGES;

-- Verificar usuarios
SELECT user, host FROM mysql.user WHERE user LIKE 'ecommerce%';
EOF

echo "✓ Usuarios creados"
echo ""

# Guardar credenciales en archivo seguro
echo "Paso 4: Guardando credenciales..."
cat > /root/.ecommerce_credentials <<EOF
# Credenciales de Base de Datos E-Commerce
# Fecha: $(date)
# IMPORTANTE: Mantener este archivo seguro

[admin]
user=ecommerce_admin
password=${ADMIN_PASSWORD}
host=localhost

[app]
user=ecommerce_app
password=${APP_PASSWORD}
host=${MIDDLEWARE_IP}

[readonly]
user=ecommerce_readonly
password=${READONLY_PASSWORD}
host=%
EOF

chmod 600 /root/.ecommerce_credentials

echo "✓ Credenciales guardadas en /root/.ecommerce_credentials"
echo ""

# Configurar firewall para IP del middleware
if [ "$MIDDLEWARE_IP" != "localhost" ]; then
    echo "Paso 5: Configurando firewall para middleware..."
    firewall-cmd --permanent --add-rich-rule="rule family='ipv4' source address='${MIDDLEWARE_IP}' port protocol='tcp' port='3306' accept"
    firewall-cmd --reload
    echo "✓ Firewall configurado"
    echo ""
fi

echo "============================================================================"
echo "✓ Base de datos y usuarios creados exitosamente"
echo "============================================================================"
echo ""
echo "Base de Datos:"
echo "  - Nombre: ecommerce_db"
echo "  - Charset: utf8mb4"
echo "  - Collation: utf8mb4_unicode_ci"
echo ""
echo "Usuarios creados:"
echo "  1. ecommerce_admin@localhost - Acceso completo"
echo "  2. ecommerce_app@${MIDDLEWARE_IP} - Acceso de aplicación"
echo "  3. ecommerce_readonly@% - Solo lectura"
echo ""
echo "Credenciales guardadas en: /root/.ecommerce_credentials"
echo ""
echo "Próximos pasos:"
echo "  1. Ejecutar instalación completa: ./04-setup-complete.sh"
echo "  2. O ejecutar SQL manualmente: cd ../schema && mysql -u ecommerce_admin -p ecommerce_db < 01-create-tables.sql"
echo ""
echo "============================================================================"

# Made with Bob
