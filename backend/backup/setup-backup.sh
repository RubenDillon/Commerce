#!/bin/bash
# ============================================================================
# Script: setup-backup.sh
# Descripción: Configuración de backup automático con cron
# Versión: 1.0.0
# Fecha: 2026-06-25
# ============================================================================

set -e

echo "============================================================================"
echo "Configuración de Backup Automático"
echo "============================================================================"
echo ""

# Verificar que se ejecuta como root
if [ "$EUID" -ne 0 ]; then 
    echo "ERROR: Este script debe ejecutarse como root"
    exit 1
fi

# Obtener directorio del script
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
BACKUP_SCRIPT="${SCRIPT_DIR}/backup-database.sh"

# Verificar que existe el script de backup
if [ ! -f "$BACKUP_SCRIPT" ]; then
    echo "ERROR: No se encontró el script de backup: $BACKUP_SCRIPT"
    exit 1
fi

# Dar permisos de ejecución
chmod +x "$BACKUP_SCRIPT"
chmod +x "${SCRIPT_DIR}/restore-database.sh"

echo "Configurando backup automático..."
echo ""
echo "Opciones de frecuencia:"
echo "  1. Diario a las 02:00 AM"
echo "  2. Cada 12 horas (02:00 AM y 02:00 PM)"
echo "  3. Cada 6 horas"
echo "  4. Personalizado"
echo ""
read -p "Seleccione una opción (1-4): " OPTION

case $OPTION in
    1)
        CRON_SCHEDULE="0 2 * * *"
        DESCRIPTION="Diario a las 02:00 AM"
        ;;
    2)
        CRON_SCHEDULE="0 2,14 * * *"
        DESCRIPTION="Cada 12 horas (02:00 AM y 02:00 PM)"
        ;;
    3)
        CRON_SCHEDULE="0 */6 * * *"
        DESCRIPTION="Cada 6 horas"
        ;;
    4)
        echo ""
        echo "Formato cron: minuto hora día mes día_semana"
        echo "Ejemplo: 0 2 * * * (diario a las 2 AM)"
        read -p "Ingrese el schedule cron: " CRON_SCHEDULE
        DESCRIPTION="Personalizado: $CRON_SCHEDULE"
        ;;
    *)
        echo "ERROR: Opción inválida"
        exit 1
        ;;
esac

echo ""
echo "Configurando cron job..."

# Crear entrada en crontab
CRON_ENTRY="$CRON_SCHEDULE $BACKUP_SCRIPT >> /var/log/mysql/backup.log 2>&1"

# Verificar si ya existe una entrada similar
if crontab -l 2>/dev/null | grep -q "$BACKUP_SCRIPT"; then
    echo "ADVERTENCIA: Ya existe una entrada de backup en crontab"
    read -p "¿Desea reemplazarla? (s/n): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Ss]$ ]]; then
        # Eliminar entrada existente
        crontab -l 2>/dev/null | grep -v "$BACKUP_SCRIPT" | crontab -
        echo "Entrada anterior eliminada"
    else
        echo "Operación cancelada"
        exit 0
    fi
fi

# Agregar nueva entrada
(crontab -l 2>/dev/null; echo "$CRON_ENTRY") | crontab -

echo "✓ Cron job configurado"
echo ""

# Crear directorio de logs si no existe
mkdir -p /var/log/mysql
touch /var/log/mysql/backup.log
chown mysql:mysql /var/log/mysql/backup.log

# Configurar logrotate para logs de backup
echo "Configurando rotación de logs..."
cat > /etc/logrotate.d/mysql-backup <<EOF
/var/log/mysql/backup.log {
    daily
    rotate 30
    compress
    delaycompress
    missingok
    notifempty
    create 0640 mysql mysql
}
EOF

echo "✓ Rotación de logs configurada"
echo ""

# Probar backup
echo "¿Desea ejecutar un backup de prueba ahora?"
read -p "(s/n): " -n 1 -r
echo
if [[ $REPLY =~ ^[Ss]$ ]]; then
    echo ""
    echo "Ejecutando backup de prueba..."
    "$BACKUP_SCRIPT"
    
    if [ $? -eq 0 ]; then
        echo ""
        echo "✓ Backup de prueba exitoso"
    else
        echo ""
        echo "ERROR: Fallo el backup de prueba"
        exit 1
    fi
fi

echo ""
echo "============================================================================"
echo "✓ Configuración de backup completada"
echo "============================================================================"
echo ""
echo "Configuración:"
echo "  - Frecuencia: $DESCRIPTION"
echo "  - Schedule cron: $CRON_SCHEDULE"
echo "  - Script: $BACKUP_SCRIPT"
echo "  - Log: /var/log/mysql/backup.log"
echo "  - Directorio de backups: /var/backups/mysql/ecommerce_db"
echo "  - Retención: 30 días"
echo ""
echo "Comandos útiles:"
echo "  - Ver crontab: crontab -l"
echo "  - Ver log: tail -f /var/log/mysql/backup.log"
echo "  - Backup manual: $BACKUP_SCRIPT"
echo "  - Restaurar: ${SCRIPT_DIR}/restore-database.sh"
echo ""
echo "============================================================================"

# Made with Bob
