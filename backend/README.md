# E-Commerce Backend - MySQL Database

Backend de base de datos MySQL para el sistema de comercio electrónico.

## 📋 Contenido

Este directorio contiene todos los scripts SQL y de instalación para el backend:

- **schema/** - Scripts de creación de tablas, constraints, índices y triggers
- **data/** - Scripts de inserción de datos iniciales
- **procedures/** - Stored procedures para lógica de negocio
- **views/** - Vistas SQL para consultas comunes
- **install/** - Scripts de instalación de MySQL y base de datos
- **backup/** - Scripts de backup y restauración
- **testing/** - Scripts de prueba y verificación

## 🚀 Instalación

```bash
# En el servidor 10.241.128.141 (RHEL 9)
cd backend/install
chmod +x *.sh

# Paso 1: Instalar MySQL
./01-install-mysql.sh

# Paso 2: Configurar seguridad
./02-secure-mysql.sh

# Paso 3: Crear base de datos y usuarios
./03-create-database.sh

# Paso 4: Cargar esquema, datos y procedures completos
./04-setup-complete.sh
```

## 📊 Base de Datos

- **Nombre**: ecommerce_db
- **Tablas**: 7 (Pais, Ciudades, Clientes, Clases, Productos, Ordenes, Items)
- **Stored Procedures**: 14
- **Triggers**: 6
- **Vistas**: 6

## 💾 Backup

```bash
cd backend/backup
chmod +x *.sh

# Configurar backup automático
./setup-backup.sh

# Backup manual
./backup-database.sh

# Restaurar backup
./restore-database.sh
```

Ver documentación completa en `../docs/database/`
