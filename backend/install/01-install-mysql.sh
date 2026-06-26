#!/bin/bash
# ============================================================================
# Script: 01-install-mysql.sh
# Descripción: Instalación automatizada de MySQL en Red Hat Enterprise Linux 9
# Versión: 1.0.0
# Fecha: 2026-06-25
# ============================================================================

set -e  # Salir si hay algún error

echo "============================================================================"
echo "Instalación de MySQL en Red Hat Enterprise Linux 9"
echo "Servidor: 10.241.128.141"
echo "============================================================================"
echo ""

# Verificar que se ejecuta como root
if [ "$EUID" -ne 0 ]; then 
    echo "ERROR: Este script debe ejecutarse como root"
    exit 1
fi

# Verificar versión de RHEL
echo "Verificando versión de Red Hat Enterprise Linux..."
if ! grep -q "Red Hat Enterprise Linux release 9" /etc/redhat-release; then
    echo "ADVERTENCIA: Este script está diseñado para RHEL 9"
    read -p "¿Desea continuar de todos modos? (s/n): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Ss]$ ]]; then
        exit 1
    fi
fi

# Actualizar sistema
echo ""
echo "Paso 1: Actualizando el sistema..."
dnf update -y

# Verificar si MySQL ya está instalado
if command -v mysql &> /dev/null; then
    echo ""
    echo "ADVERTENCIA: MySQL ya está instalado"
    mysql --version
    read -p "¿Desea reinstalar? (s/n): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Ss]$ ]]; then
        echo "Instalación cancelada"
        exit 0
    fi
    echo "Deteniendo MySQL existente..."
    systemctl stop mysqld || true
fi

# Habilitar módulo MySQL 8.0
echo ""
echo "Paso 2: Habilitando módulo MySQL 8.0..."
dnf module reset mysql -y
dnf module enable mysql:8.0 -y

# Instalar MySQL Server
echo ""
echo "Paso 3: Instalando MySQL Server..."
dnf install mysql-server -y

# Verificar instalación
echo ""
echo "Paso 4: Verificando instalación..."
if ! command -v mysql &> /dev/null; then
    echo "ERROR: MySQL no se instaló correctamente"
    exit 1
fi

mysql --version

# Iniciar servicio MySQL
echo ""
echo "Paso 5: Iniciando servicio MySQL..."
systemctl start mysqld
systemctl enable mysqld

# Verificar estado del servicio
echo ""
echo "Paso 6: Verificando estado del servicio..."
if systemctl is-active --quiet mysqld; then
    echo "✓ MySQL está corriendo correctamente"
else
    echo "ERROR: MySQL no está corriendo"
    systemctl status mysqld
    exit 1
fi

# Crear directorio de logs
echo ""
echo "Paso 7: Creando directorios necesarios..."
mkdir -p /var/log/mysql
chown mysql:mysql /var/log/mysql
chmod 750 /var/log/mysql

# Crear directorio de backups
mkdir -p /var/backups/mysql/ecommerce_db
chown mysql:mysql /var/backups/mysql
chmod 750 /var/backups/mysql

echo ""
echo "============================================================================"
echo "✓ MySQL instalado exitosamente"
echo "============================================================================"
echo ""
echo "Información:"
echo "  - Versión: $(mysql --version)"
echo "  - Estado: $(systemctl is-active mysqld)"
echo "  - Puerto: 3306"
echo ""
echo "Próximos pasos:"
echo "  1. Ejecutar: ./02-secure-mysql.sh"
echo "  2. Ejecutar: ./03-create-database.sh"
echo ""
echo "============================================================================"

# Made with Bob
