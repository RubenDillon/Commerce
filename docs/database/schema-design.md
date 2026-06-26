# Diseño del Esquema de Base de Datos

## Base de Datos: ecommerce_db

### Descripción General

Sistema de base de datos relacional para gestión de e-commerce con soporte para:
- Gestión de clientes multinacionales
- Catálogo de productos con categorización
- Sistema de órdenes de compra
- Integridad referencial completa
- Validaciones de negocio

---

## Diagrama Entidad-Relación (ER)

```mermaid
erDiagram
    PAIS ||--o{ CIUDADES : contiene
    PAIS ||--o{ CLIENTES : reside
    CIUDADES ||--o{ CLIENTES : ubicado_en
    CLASES ||--o{ PRODUCTOS : categoriza
    CLIENTES ||--o{ ORDENES : realiza
    ORDENES ||--o{ ITEMS : contiene
    PRODUCTOS ||--o{ ITEMS : incluido_en

    PAIS {
        int IdPais PK "AUTO_INCREMENT"
        varchar(50) Nombre "NOT NULL"
    }

    CIUDADES {
        int IdCiudad PK "AUTO_INCREMENT"
        int IdPais FK "NOT NULL"
        varchar(50) Ciudad "NOT NULL"
    }

    CLIENTES {
        int IdCliente PK "AUTO_INCREMENT"
        varchar(50) Nombre "NOT NULL"
        varchar(50) Direccion
        int IdCiudad FK "NOT NULL"
        int IdPais FK "NOT NULL"
        varchar(20) Telefono
        varchar(50) Email "UNIQUE"
    }

    CLASES {
        int IdTipo PK "AUTO_INCREMENT"
        varchar(50) Nombre "NOT NULL UNIQUE"
    }

    PRODUCTOS {
        int IdProducto PK "AUTO_INCREMENT"
        varchar(50) Nombre "NOT NULL"
        int SKU "UNIQUE NOT NULL"
        int IdTipo FK "NOT NULL"
        int Stock "DEFAULT 0"
        varchar(500) Foto "URL"
        decimal(10,2) Valor_costo
        decimal(10,2) Valor_venta
    }

    ORDENES {
        int IdOrden PK "AUTO_INCREMENT"
        int IdCliente FK "NOT NULL"
        timestamp Fecha "DEFAULT CURRENT_TIMESTAMP"
    }

    ITEMS {
        int IdOrden PK,FK
        int IdProducto PK,FK
        int Cantidad "NOT NULL"
        decimal(10,2) PrecioVenta "NOT NULL"
    }
```

---

## Tablas del Sistema

### 1. PAIS

**Propósito**: Almacenar países disponibles en el sistema

| Campo | Tipo | Restricciones | Descripción |
|-------|------|---------------|-------------|
| IdPais | INT | PK, AUTO_INCREMENT | Identificador único del país |
| Nombre | VARCHAR(50) | NOT NULL, UNIQUE | Nombre del país |

**Índices**:
- PRIMARY KEY: `IdPais`
- UNIQUE INDEX: `Nombre`

**Datos Iniciales**: 5 países (Argentina, Chile, Uruguay, Paraguay, Brasil)

---

### 2. CIUDADES

**Propósito**: Almacenar ciudades por país

| Campo | Tipo | Restricciones | Descripción |
|-------|------|---------------|-------------|
| IdCiudad | INT | PK, AUTO_INCREMENT | Identificador único de ciudad |
| IdPais | INT | FK, NOT NULL | Referencia a país |
| Ciudad | VARCHAR(50) | NOT NULL | Nombre de la ciudad |

**Índices**:
- PRIMARY KEY: `IdCiudad`
- FOREIGN KEY: `IdPais` → `PAIS(IdPais)`
- INDEX: `idx_ciudad_pais` en `(IdPais, Ciudad)`

**Restricciones**:
- No se puede eliminar si existen clientes asociados
- `IdPais` debe existir en tabla PAIS

**Datos Iniciales**: 50 ciudades (10 por país)

---

### 3. CLIENTES

**Propósito**: Almacenar información de clientes

| Campo | Tipo | Restricciones | Descripción |
|-------|------|---------------|-------------|
| IdCliente | INT | PK, AUTO_INCREMENT | Identificador único del cliente |
| Nombre | VARCHAR(50) | NOT NULL | Nombre completo del cliente |
| Direccion | VARCHAR(50) | NULL | Dirección física |
| IdCiudad | INT | FK, NOT NULL | Ciudad del cliente |
| IdPais | INT | FK, NOT NULL | País del cliente |
| Telefono | VARCHAR(20) | NULL | Número de teléfono |
| Email | VARCHAR(50) | UNIQUE | Correo electrónico |

**Índices**:
- PRIMARY KEY: `IdCliente`
- FOREIGN KEY: `IdCiudad` → `CIUDADES(IdCiudad)`
- FOREIGN KEY: `IdPais` → `PAIS(IdPais)`
- UNIQUE INDEX: `Email`
- INDEX: `idx_cliente_pais` en `IdPais`
- INDEX: `idx_cliente_ciudad` en `IdCiudad`

**Restricciones**:
- `IdPais` e `IdCiudad` deben ser validados antes de inserción
- `IdCiudad` debe pertenecer al `IdPais` especificado
- Email debe ser único si se proporciona

---

### 4. CLASES

**Propósito**: Categorías/tipos de productos

| Campo | Tipo | Restricciones | Descripción |
|-------|------|---------------|-------------|
| IdTipo | INT | PK, AUTO_INCREMENT | Identificador único del tipo |
| Nombre | VARCHAR(50) | NOT NULL, UNIQUE | Nombre de la categoría |

**Índices**:
- PRIMARY KEY: `IdTipo`
- UNIQUE INDEX: `Nombre`

**Restricciones**:
- No se puede eliminar si existen productos asociados

**Datos Iniciales**: 20 categorías de productos

---

### 5. PRODUCTOS

**Propósito**: Catálogo de productos disponibles

| Campo | Tipo | Restricciones | Descripción |
|-------|------|---------------|-------------|
| IdProducto | INT | PK, AUTO_INCREMENT | Identificador único del producto |
| Nombre | VARCHAR(50) | NOT NULL | Nombre del producto |
| SKU | INT | UNIQUE, NOT NULL | Código único del producto |
| IdTipo | INT | FK, NOT NULL | Categoría del producto |
| Stock | INT | DEFAULT 0 | Cantidad disponible |
| Foto | VARCHAR(500) | NULL | URL de imagen del producto |
| Valor_costo | DECIMAL(10,2) | NOT NULL | Costo de adquisición |
| Valor_venta | DECIMAL(10,2) | NOT NULL | Precio de venta |

**Índices**:
- PRIMARY KEY: `IdProducto`
- UNIQUE INDEX: `SKU`
- FOREIGN KEY: `IdTipo` → `CLASES(IdTipo)`
- INDEX: `idx_producto_tipo` en `IdTipo`
- INDEX: `idx_producto_stock` en `Stock`

**Restricciones**:
- `Valor_venta` debe ser mayor que `Valor_costo`
- `Stock` no puede ser negativo
- `SKU` debe ser único

**Datos Iniciales**: 50 productos con imágenes y precios

---

### 6. ORDENES

**Propósito**: Órdenes de compra de clientes

| Campo | Tipo | Restricciones | Descripción |
|-------|------|---------------|-------------|
| IdOrden | INT | PK, AUTO_INCREMENT | Identificador único de orden |
| IdCliente | INT | FK, NOT NULL | Cliente que realiza la orden |
| Fecha | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP | Fecha y hora de la orden |

**Índices**:
- PRIMARY KEY: `IdOrden`
- FOREIGN KEY: `IdCliente` → `CLIENTES(IdCliente)`
- INDEX: `idx_orden_cliente` en `IdCliente`
- INDEX: `idx_orden_fecha` en `Fecha`

**Restricciones**:
- `IdCliente` debe existir en tabla CLIENTES
- Una orden debe tener al menos un item

---

### 7. ITEMS

**Propósito**: Detalle de productos en cada orden

| Campo | Tipo | Restricciones | Descripción |
|-------|------|---------------|-------------|
| IdOrden | INT | PK, FK | Referencia a orden |
| IdProducto | INT | PK, FK | Referencia a producto |
| Cantidad | INT | NOT NULL | Cantidad de productos |
| PrecioVenta | DECIMAL(10,2) | NOT NULL | Precio al momento de venta |

**Índices**:
- PRIMARY KEY: `(IdOrden, IdProducto)`
- FOREIGN KEY: `IdOrden` → `ORDENES(IdOrden)`
- FOREIGN KEY: `IdProducto` → `PRODUCTOS(IdProducto)`
- INDEX: `idx_items_producto` en `IdProducto`

**Restricciones**:
- `Cantidad` debe ser mayor que 0
- `PrecioVenta` debe ser mayor que 0
- Al insertar, verificar stock disponible
- Al insertar, actualizar stock del producto

---

## Reglas de Integridad Referencial

### Restricciones ON DELETE

1. **PAIS → CIUDADES**: `RESTRICT`
   - No se puede eliminar un país si tiene ciudades asociadas

2. **PAIS → CLIENTES**: `RESTRICT`
   - No se puede eliminar un país si tiene clientes asociados

3. **CIUDADES → CLIENTES**: `RESTRICT`
   - No se puede eliminar una ciudad si tiene clientes asociados

4. **CLASES → PRODUCTOS**: `RESTRICT`
   - No se puede eliminar una clase si tiene productos asociados

5. **CLIENTES → ORDENES**: `RESTRICT`
   - No se puede eliminar un cliente si tiene órdenes asociadas

6. **ORDENES → ITEMS**: `CASCADE`
   - Al eliminar una orden, se eliminan sus items

7. **PRODUCTOS → ITEMS**: `RESTRICT`
   - No se puede eliminar un producto si está en items de órdenes

### Restricciones ON UPDATE

Todas las claves foráneas tienen `ON UPDATE CASCADE` para permitir actualizaciones en cascada de IDs.

---

## Triggers y Validaciones

### 1. Validación de Ciudad-País

**Trigger**: `trg_validate_cliente_ciudad_pais`
- **Evento**: BEFORE INSERT, BEFORE UPDATE en CLIENTES
- **Propósito**: Validar que `IdCiudad` pertenezca al `IdPais` especificado

### 2. Validación de Stock

**Trigger**: `trg_validate_stock`
- **Evento**: BEFORE INSERT, BEFORE UPDATE en ITEMS
- **Propósito**: Verificar que hay stock suficiente antes de crear un item

### 3. Actualización de Stock

**Trigger**: `trg_update_stock`
- **Evento**: AFTER INSERT en ITEMS
- **Propósito**: Decrementar el stock del producto

### 4. Validación de Precios

**Trigger**: `trg_validate_precios`
- **Evento**: BEFORE INSERT, BEFORE UPDATE en PRODUCTOS
- **Propósito**: Validar que `Valor_venta` > `Valor_costo`

---

## Consideraciones de Performance

### Índices Estratégicos

1. **Búsquedas por País/Ciudad**: Índices en claves foráneas
2. **Búsquedas de Productos**: Índice en SKU y IdTipo
3. **Consultas de Órdenes**: Índices en IdCliente y Fecha
4. **Stock de Productos**: Índice en campo Stock

### Optimizaciones

- Uso de `DECIMAL` para valores monetarios (precisión)
- `TIMESTAMP` para fechas (eficiencia)
- Índices compuestos para consultas frecuentes
- Constraints a nivel de base de datos (integridad)

---

## Estrategia de Backup

1. **Backup Completo**: Diario a las 02:00 AM
2. **Backup Incremental**: Cada 6 horas
3. **Retención**: 30 días
4. **Ubicación**: `/var/backups/mysql/ecommerce_db/`

---

## Seguridad

### Usuarios de Base de Datos

1. **ecommerce_admin**: Acceso completo (DDL + DML)
2. **ecommerce_app**: Solo DML (INSERT, UPDATE, SELECT)
3. **ecommerce_readonly**: Solo SELECT

### Permisos por Tabla

- Aplicación middleware: Solo stored procedures
- Reportes: Vistas de solo lectura
- Administración: Acceso completo

---

## Versionado del Esquema

- **Versión Actual**: 1.0.0
- **Fecha**: 2026-06-25
- **Cambios**: Esquema inicial

---

## Próximos Pasos

1. Implementar stored procedures para operaciones complejas
2. Crear vistas para reportes comunes
3. Configurar replicación para alta disponibilidad
4. Implementar auditoría de cambios
5. Optimizar consultas frecuentes