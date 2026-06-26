#!/bin/bash
# ============================================================================
# Script: restore-database.sh
# Descripción: Restauración de backup de base de datos
# Versión: 1.0.0
# Fecha: 2026-06-25
# ============================================================================

set -e

# Configuración
DB_NAME="ecommerce_db"
DB_USER="ecommerce_admin"
BACKUP_DIR="/var/backups/mysql/ecommerce_db"
LOG_FILE="/var/log/mysql/restore.log"

# Función de logging
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

echo "============================================================================"
echo "Restauración de Base de Datos E-Commerce"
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

# Listar backups disponibles
echo "Backups disponibles:"
echo ""
ls -lh "$BACKUP_DIR"/ecommerce_db_*.sql.gz 2>/dev/null | awk '{print NR". "$9" ("$5")"}'

if [ $? -ne 0 ] || [ $(ls -1 "$BACKUP_DIR"/ecommerce_db_*.sql.gz 2>/dev/null | wc -l) -eq 0 ]; then
    echo "ERROR: No hay backups disponibles"
    exit 1
fi

echo ""
read -p "Ingrese el número del backup a restaurar (o 'q' para salir): " BACKUP_NUM

if [ "$BACKUP_NUM" = "q" ]; then
    echo "Operación cancelada"
    exit 0
fi

# Obtener archivo de backup seleccionado
BACKUP_FILE=$(ls -1 "$BACKUP_DIR"/ecommerce_db_*.sql.gz 2>/dev/null | sed -n "${BACKUP_NUM}p")

if [ -z "$BACKUP_FILE" ]; then
    echo "ERROR: Selección inválida"
    exit 1
fi

echo ""
echo "Backup seleccionado: $BACKUP_FILE"
echo ""

# Verificar checksum si existe
if [ -f "${BACKUP_FILE}.md5" ]; then
    echo "Verificando integridad del backup..."
    if md5sum -c "${BACKUP_FILE}.md5" > /dev/null 2>&1; then
        echo "✓ Integridad verificada"
    else
        echo "ERROR: Fallo en verificación de integridad"
        read -p "¿Desea continuar de todos modos? (s/n): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Ss]$ ]]; then
            exit 1
        fi
    fi
else
    echo "ADVERTENCIA: No se encontró archivo de checksum"
fi

# Advertencia
echo ""
echo "============================================================================"
echo "ADVERTENCIA: Esta operación sobrescribirá la base de datos actual"
echo "============================================================================"
echo ""
read -p "¿Está seguro de que desea continuar? (escriba 'SI' para confirmar): " CONFIRM

if [ "$CONFIRM" != "SI" ]; then
    echo "Operación cancelada"
    exit 0
fi

# Solicitar contraseña
echo ""
read -sp "Ingrese la contraseña de $DB_USER: " DB_PASSWORD
echo ""
echo ""

# Verificar credenciales
if ! mysql -u "$DB_USER" -p"$DB_PASSWORD" -e "SELECT 1" 2>/dev/null; then
    echo "ERROR: Credenciales incorrectas"
    exit 1
fi

log "============================================================================"
log "Iniciando restauración de base de datos"
log "============================================================================"
log "Backup: $BACKUP_FILE"

# Crear backup de seguridad antes de restaurar
SAFETY_BACKUP="${BACKUP_DIR}/pre_restore_$(date +%Y%m%d_%H%M%S).sql.gz"
log "Creando backup de seguridad: $SAFETY_BACKUP"
mysqldump -u "$DB_USER" -p"$DB_PASSWORD" \
    --single-transaction \
    --routines \
    --triggers \
    --events \
    "$DB_NAME" | gzip > "$SAFETY_BACKUP"

if [ $? -eq 0 ]; then
    log "✓ Backup de seguridad creado"
else
    log "ERROR: Fallo al crear backup de seguridad"
    exit 1
fi

# Descomprimir backup
log "Descomprimiendo backup..."
TEMP_FILE="/tmp/restore_${DB_NAME}_$(date +%Y%m%d_%H%M%S).sql"
gunzip -c "$BACKUP_FILE" > "$TEMP_FILE"

if [ $? -eq 0 ]; then
    log "✓ Backup descomprimido"
else
    log "ERROR: Fallo al descomprimir backup"
    rm -f "$TEMP_FILE"
    exit 1
fi

# Restaurar base de datos
log "Restaurando base de datos..."
mysql -u "$DB_USER" -p"$DB_PASSWORD" "$DB_NAME" < "$TEMP_FILE"

if [ $? -eq 0 ]; then
    log "✓ Base de datos restaurada exitosamente"
    
    # Limpiar archivo temporal
    rm -f "$TEMP_FILE"
    
    # Verificar restauración
    log "Verificando restauración..."
    TABLE_COUNT=$(mysql -u "$DB_USER" -p"$DB_PASSWORD" "$DB_NAME" -sN -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = '$DB_NAME'")
    log "Tablas restauradas: $TABLE_COUNT"
    
    log "============================================================================"
    log "✓ Restauración completada exitosamente"
    log "============================================================================"
    log "Backup de seguridad guardado en: $SAFETY_BACKUP"
    log "============================================================================"
    
    echo ""
    echo "============================================================================"
    echo "✓ RESTAURACIÓN COMPLETADA EXITOSAMENTE"
    echo "============================================================================"
    echo ""
    echo "Detalles:"
    echo "  - Backup restaurado: $BACKUP_FILE"
    echo "  - Tablas: $TABLE_COUNT"
    echo "  - Backup de seguridad: $SAFETY_BACKUP"
    echo ""
    echo "============================================================================"
else
    log "ERROR: Fallo al restaurar base de datos"
    rm -f "$TEMP_FILE"
    
    echo ""
    echo "ERROR: La restauración falló"
    echo "El backup de seguridad está disponible en: $SAFETY_BACKUP"
    exit 1
fi

exit 0

# Made with Bob
