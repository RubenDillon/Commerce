#!/bin/bash
# ============================================================================
# Script: 01-install-mysql.sh
# Descripción: Instalación automatizada de MySQL en Red Hat Enterprise Linux 9
#              Incluye instalación del agente Instana para observabilidad.
# Versión: 1.1.0
# Fecha: 2026-06-25
# ============================================================================

set -e  # Salir si hay algún error

# ── Instana configuration ──────────────────────────────────────────────────
INSTANA_AGENT_KEY="${INSTANA_AGENT_KEY:-REPLACE_WITH_YOUR_AGENT_KEY}"
INSTANA_BACKEND_HOST="${INSTANA_BACKEND_HOST:-ingress-red-saas.instana.io}"
INSTANA_BACKEND_PORT="${INSTANA_BACKEND_PORT:-443}"
# ──────────────────────────────────────────────────────────────────────────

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

# ── Paso 8: Instalar agente Instana ─────────────────────────────────────────
echo ""
echo "Paso 8: Instalando agente Instana..."

if [ "$INSTANA_AGENT_KEY" = "REPLACE_WITH_YOUR_AGENT_KEY" ]; then
    echo "⚠ INSTANA_AGENT_KEY no configurada — omitiendo instalación del agente."
    echo "  Exporte INSTANA_AGENT_KEY=<clave> y re-ejecute para instalar el agente."
else
    cat > /etc/yum.repos.d/instana-agent.repo << 'REPOEOF'
[instana-agent]
name=Instana Agent
baseurl=https://packages.instana.io/agent/rpm/generic/x86_64/
enabled=1
gpgcheck=1
repo_gpgcheck=1
gpgkey=https://packages.instana.io/Instana.gpg
REPOEOF

    dnf install -y instana-agent-dynamic || {
        echo "  Instalación RPM falló — usando instalador web..."
        curl -o /tmp/instana-setup.sh \
            "https://setup.instana.io/agent?accept=true&type=dynamic&key=${INSTANA_AGENT_KEY}&host=${INSTANA_BACKEND_HOST}&port=${INSTANA_BACKEND_PORT}&zone=ecommerce-backend" \
            && bash /tmp/instana-setup.sh
    }

    # Configurar el sensor MySQL de Instana
    mkdir -p /opt/instana/agent/etc/instana
    cat > /opt/instana/agent/etc/instana/configuration.yaml << 'CONFIGEOF'
# Instana agent configuration — backend (MySQL) tier
com.instana.plugin.mysql:
  user: 'ecommerce_readonly'
  password: ''          # completar con la contraseña del usuario ecommerce_readonly
  host: 'localhost'
  port: 3306
  databases:
    - ecommerce

com.instana.plugin.host:
  tags:
    - ecommerce
    - backend
    - mysql
CONFIGEOF

    systemctl enable instana-agent
    systemctl start  instana-agent

    if systemctl is-active --quiet instana-agent; then
        echo "✓ Agente Instana instalado y corriendo"
        echo "  IMPORTANTE: editar /opt/instana/agent/etc/instana/configuration.yaml"
        echo "  y completar la contraseña del usuario ecommerce_readonly."
    else
        echo "ERROR: El agente Instana no inició — revisar: journalctl -u instana-agent -n 50"
    fi
fi
# ────────────────────────────────────────────────────────────────────────────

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
echo "Observabilidad (Instana):"
echo "  - Estado agente : systemctl status instana-agent"
echo "  - Logs agente   : journalctl -u instana-agent -f"
echo "  - Config MySQL  : /opt/instana/agent/etc/instana/configuration.yaml"
echo ""
echo "============================================================================"

# Made with Bob
