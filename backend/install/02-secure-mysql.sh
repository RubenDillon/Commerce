#!/bin/bash
# ============================================================================
# Script: 02-secure-mysql.sh
# Descripción: Configuración de seguridad de MySQL
# Versión: 1.0.0
# Fecha: 2026-06-25
# ============================================================================

set -e

echo "============================================================================"
echo "Configuración de Seguridad de MySQL"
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
    echo "Ejecute primero: ./01-install-mysql.sh"
    exit 1
fi

# Solicitar contraseña de root
echo "Configuración de contraseña de root para MySQL"
echo ""
read -sp "Ingrese la nueva contraseña de root para MySQL: " MYSQL_ROOT_PASSWORD
echo ""
read -sp "Confirme la contraseña: " MYSQL_ROOT_PASSWORD_CONFIRM
echo ""

if [ "$MYSQL_ROOT_PASSWORD" != "$MYSQL_ROOT_PASSWORD_CONFIRM" ]; then
    echo "ERROR: Las contraseñas no coinciden"
    exit 1
fi

if [ -z "$MYSQL_ROOT_PASSWORD" ]; then
    echo "ERROR: La contraseña no puede estar vacía"
    exit 1
fi

echo ""
echo "Aplicando configuración de seguridad..."

# Configurar contraseña de root y seguridad
mysql -u root <<EOF
-- Establecer contraseña de root
ALTER USER 'root'@'localhost' IDENTIFIED BY '${MYSQL_ROOT_PASSWORD}';

-- Eliminar usuarios anónimos
DELETE FROM mysql.user WHERE User='';

-- Deshabilitar login remoto de root
DELETE FROM mysql.user WHERE User='root' AND Host NOT IN ('localhost', '127.0.0.1', '::1');

-- Eliminar base de datos de prueba
DROP DATABASE IF EXISTS test;
DELETE FROM mysql.db WHERE Db='test' OR Db='test\\_%';

-- Aplicar cambios
FLUSH PRIVILEGES;
EOF

# Guardar contraseña en archivo de configuración (solo para root)
echo ""
echo "Creando archivo de configuración..."
cat > /root/.my.cnf <<EOF
[client]
user=root
password=${MYSQL_ROOT_PASSWORD}
EOF

chmod 600 /root/.my.cnf

# Configurar firewall
echo ""
echo "Configurando firewall..."
firewall-cmd --permanent --add-port=3306/tcp
firewall-cmd --reload

echo ""
echo "Configurando SELinux..."
setsebool -P mysql_connect_any 1

# Copiar configuración de MySQL
echo ""
echo "Aplicando configuración de MySQL..."
cat > /etc/my.cnf.d/ecommerce.cnf <<'EOF'
[mysqld]
# Configuración de red
bind-address=0.0.0.0
port=3306

# Configuración de caracteres
character-set-server=utf8mb4
collation-server=utf8mb4_unicode_ci

# Configuración de performance
max_connections=150
innodb_buffer_pool_size=1G
innodb_log_file_size=256M

# Configuración de logs
general_log=0
slow_query_log=1
slow_query_log_file=/var/log/mysql/slow-query.log
long_query_time=2

# Configuración de seguridad
local_infile=0

[client]
default-character-set=utf8mb4
EOF

# Reiniciar MySQL para aplicar cambios
echo ""
echo "Reiniciando MySQL..."
systemctl restart mysqld

# Verificar que MySQL está corriendo
if ! systemctl is-active --quiet mysqld; then
    echo "ERROR: MySQL no se reinició correctamente"
    systemctl status mysqld
    exit 1
fi

echo ""
echo "============================================================================"
echo "✓ Configuración de seguridad completada"
echo "============================================================================"
echo ""
echo "Configuración aplicada:"
echo "  - Contraseña de root establecida"
echo "  - Usuarios anónimos eliminados"
echo "  - Login remoto de root deshabilitado"
echo "  - Base de datos de prueba eliminada"
echo "  - Firewall configurado (puerto 3306)"
echo "  - SELinux configurado"
echo "  - Archivo de configuración creado: /root/.my.cnf"
echo ""
echo "IMPORTANTE: Guarde la contraseña de root en un lugar seguro"
echo ""
echo "Próximo paso:"
echo "  Ejecutar: ./03-create-database.sh"
echo ""
echo "============================================================================"

# Made with Bob
