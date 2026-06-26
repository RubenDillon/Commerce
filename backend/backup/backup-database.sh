#!/bin/bash
# ============================================================================
# Script: backup-database.sh
# Descripción: Backup automático de la base de datos
# Versión: 1.0.0
# Fecha: 2026-06-25
# ============================================================================

set -e

# Configuración
DB_NAME="ecommerce_db"
DB_USER="ecommerce_admin"
BACKUP_DIR="/var/backups/mysql/ecommerce_db"
RETENTION_DAYS=30
DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_FILE="${BACKUP_DIR}/ecommerce_db_${DATE}.sql"
LOG_FILE="/var/log/mysql/backup.log"

# Función de logging
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

log "============================================================================"
log "Iniciando backup de base de datos"
log "============================================================================"

# Verificar que el directorio de backup existe
if [ ! -d "$BACKUP_DIR" ]; then
    log "Creando directorio de backup: $BACKUP_DIR"
    mkdir -p "$BACKUP_DIR"
    chown mysql:mysql "$BACKUP_DIR"
    chmod 750 "$BACKUP_DIR"
fi

# Verificar que MySQL está corriendo
if ! systemctl is-active --quiet mysqld; then
    log "ERROR: MySQL no está corriendo"
    exit 1
fi

# Realizar backup
log "Creando backup: $BACKUP_FILE"
mysqldump -u "$DB_USER" \
    --single-transaction \
    --routines \
    --triggers \
    --events \
    --hex-blob \
    --opt \
    "$DB_NAME" > "$BACKUP_FILE"

if [ $? -eq 0 ]; then
    log "✓ Backup creado exitosamente"
    
    # Comprimir backup
    log "Comprimiendo backup..."
    gzip "$BACKUP_FILE"
    BACKUP_FILE="${BACKUP_FILE}.gz"
    
    if [ $? -eq 0 ]; then
        log "✓ Backup comprimido: $BACKUP_FILE"
        
        # Calcular tamaño
        SIZE=$(du -h "$BACKUP_FILE" | cut -f1)
        log "Tamaño del backup: $SIZE"
        
        # Crear checksum
        log "Generando checksum..."
        md5sum "$BACKUP_FILE" > "${BACKUP_FILE}.md5"
        log "✓ Checksum creado: ${BACKUP_FILE}.md5"
        
        # Verificar integridad
        log "Verificando integridad..."
        if md5sum -c "${BACKUP_FILE}.md5" > /dev/null 2>&1; then
            log "✓ Integridad verificada"
        else
            log "ERROR: Fallo en verificación de integridad"
            exit 1
        fi
    else
        log "ERROR: Fallo al comprimir backup"
        exit 1
    fi
else
    log "ERROR: Fallo al crear backup"
    exit 1
fi

# Limpiar backups antiguos
log "Limpiando backups antiguos (más de $RETENTION_DAYS días)..."
DELETED=$(find "$BACKUP_DIR" -name "ecommerce_db_*.sql.gz" -mtime +$RETENTION_DAYS -delete -print | wc -l)
if [ "$DELETED" -gt 0 ]; then
    log "✓ Eliminados $DELETED backups antiguos"
else
    log "No hay backups antiguos para eliminar"
fi

# Limpiar checksums antiguos
find "$BACKUP_DIR" -name "*.md5" -mtime +$RETENTION_DAYS -delete

# Estadísticas
TOTAL_BACKUPS=$(ls -1 "$BACKUP_DIR"/ecommerce_db_*.sql.gz 2>/dev/null | wc -l)
TOTAL_SIZE=$(du -sh "$BACKUP_DIR" | cut -f1)

log "============================================================================"
log "Backup completado exitosamente"
log "============================================================================"
log "Estadísticas:"
log "  - Archivo: $BACKUP_FILE"
log "  - Tamaño: $SIZE"
log "  - Total de backups: $TOTAL_BACKUPS"
log "  - Espacio total usado: $TOTAL_SIZE"
log "============================================================================"

exit 0

# Made with Bob
