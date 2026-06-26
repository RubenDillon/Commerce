# Diccionario de Datos - Sistema E-Commerce

## Base de Datos: ecommerce_db

---

## Tabla: Pais

**Descripción**: Almacena los países disponibles en el sistema para ubicación de clientes.

| Campo | Tipo de Dato | Longitud | Nulo | Clave | Default | Descripción |
|-------|--------------|----------|------|-------|---------|-------------|
| IdPais | INT | - | NO | PK | AUTO_INCREMENT | Identificador único del país |
| Nombre | VARCHAR | 50 | NO | UNIQUE | - | Nombre del país |

**Índices**:
- PRIMARY KEY: `IdPais`
- UNIQUE INDEX: `idx_pais_nombre` en `Nombre`

**Constraints**:
- No se puede eliminar si tiene registros relacionados en `Ciudades` o `Clientes`

**Datos de Ejemplo**:
```sql
IdPais | Nombre
-------|----------
1      | Argentina
2      | Chile
3      | Uruguay
```

---

## Tabla: Ciudades

**Descripción**: Almacena las ciudades disponibles por país.

| Campo | Tipo de Dato | Longitud | Nulo | Clave | Default | Descripción |
|-------|--------------|----------|------|-------|---------|-------------|
| IdCiudad | INT | - | NO | PK | AUTO_INCREMENT | Identificador único de la ciudad |
| IdPais | INT | - | NO | FK | - | Referencia al país al que pertenece |
| Ciudad | VARCHAR | 50 | NO | - | - | Nombre de la ciudad |

**Índices**:
- PRIMARY KEY: `IdCiudad`
- FOREIGN KEY: `fk_ciudad_pais` en `IdPais` → `Pais(IdPais)`
- INDEX: `idx_ciudad_pais` en `(IdPais, Ciudad)`

**Constraints**:
- `IdPais` debe existir en tabla `Pais`
- No se puede eliminar si tiene registros relacionados en `Clientes`
- ON DELETE RESTRICT, ON UPDATE CASCADE

**Datos de Ejemplo**:
```sql
IdCiudad | IdPais | Ciudad
---------|--------|---------------
1        | 1      | Buenos Aires
2        | 1      | Córdoba
3        | 2      | Santiago
```

---

## Tabla: Clientes

**Descripción**: Almacena información de los clientes registrados en el sistema.

| Campo | Tipo de Dato | Longitud | Nulo | Clave | Default | Descripción |
|-------|--------------|----------|------|-------|---------|-------------|
| IdCliente | INT | - | NO | PK | AUTO_INCREMENT | Identificador único del cliente |
| Nombre | VARCHAR | 50 | NO | - | - | Nombre completo del cliente |
| Direccion | VARCHAR | 50 | SI | - | NULL | Dirección física del cliente |
| IdCiudad | INT | - | NO | FK | - | Ciudad donde reside el cliente |
| IdPais | INT | - | NO | FK | - | País donde reside el cliente |
| Telefono | VARCHAR | 20 | SI | - | NULL | Número de teléfono de contacto |
| Email | VARCHAR | 50 | SI | UNIQUE | NULL | Correo electrónico (único si se proporciona) |

**Índices**:
- PRIMARY KEY: `IdCliente`
- FOREIGN KEY: `fk_cliente_ciudad` en `IdCiudad` → `Ciudades(IdCiudad)`
- FOREIGN KEY: `fk_cliente_pais` en `IdPais` → `Pais(IdPais)`
- UNIQUE INDEX: `idx_cliente_email` en `Email`
- INDEX: `idx_cliente_pais` en `IdPais`
- INDEX: `idx_cliente_ciudad` en `IdCiudad`

**Constraints**:
- `IdPais` debe existir en tabla `Pais`
- `IdCiudad` debe existir en tabla `Ciudades`
- `IdCiudad` debe pertenecer al `IdPais` especificado (validado por trigger)
- `Email` debe ser único si se proporciona
- No se puede eliminar si tiene registros relacionados en `Ordenes`
- ON DELETE RESTRICT, ON UPDATE CASCADE

**Triggers**:
- `trg_validate_cliente_ciudad_pais` (BEFORE INSERT, BEFORE UPDATE): Valida que la ciudad pertenezca al país

**Datos de Ejemplo**:
```sql
IdCliente | Nombre      | Direccion           | IdCiudad | IdPais | Telefono         | Email
----------|-------------|---------------------|----------|--------|------------------|----------------------
1         | Juan Pérez  | Av. Corrientes 1234 | 1        | 1      | +54 11 1234-5678 | juan.perez@email.com
```

**Validaciones**:
- Email debe tener formato válido (validado en aplicación)
- Teléfono debe tener formato válido (validado en aplicación)

---

## Tabla: Clases

**Descripción**: Almacena las categorías o tipos de productos disponibles.

| Campo | Tipo de Dato | Longitud | Nulo | Clave | Default | Descripción |
|-------|--------------|----------|------|-------|---------|-------------|
| IdTipo | INT | - | NO | PK | AUTO_INCREMENT | Identificador único de la categoría |
| Nombre | VARCHAR | 50 | NO | UNIQUE | - | Nombre de la categoría |

**Índices**:
- PRIMARY KEY: `IdTipo`
- UNIQUE INDEX: `idx_clase_nombre` en `Nombre`

**Constraints**:
- `Nombre` debe ser único
- No se puede eliminar si tiene registros relacionados en `Productos`

**Datos de Ejemplo**:
```sql
IdTipo | Nombre
-------|------------------
1      | Electrónicos
2      | Indumentaria
3      | Electrodomésticos
```

---

## Tabla: Productos

**Descripción**: Almacena el catálogo de productos disponibles para la venta.

| Campo | Tipo de Dato | Longitud | Nulo | Clave | Default | Descripción |
|-------|--------------|----------|------|-------|---------|-------------|
| IdProducto | INT | - | NO | PK | AUTO_INCREMENT | Identificador único del producto |
| Nombre | VARCHAR | 50 | NO | - | - | Nombre del producto |
| SKU | INT | - | NO | UNIQUE | - | Código único del producto (Stock Keeping Unit) |
| IdTipo | INT | - | NO | FK | - | Categoría del producto |
| Stock | INT | - | NO | - | 0 | Cantidad disponible en inventario |
| Foto | VARCHAR | 500 | SI | - | NULL | URL de la imagen del producto |
| Valor_costo | DECIMAL | 10,2 | NO | - | - | Costo de adquisición del producto |
| Valor_venta | DECIMAL | 10,2 | NO | - | - | Precio de venta al público |

**Índices**:
- PRIMARY KEY: `IdProducto`
- UNIQUE INDEX: `idx_producto_sku` en `SKU`
- FOREIGN KEY: `fk_producto_tipo` en `IdTipo` → `Clases(IdTipo)`
- INDEX: `idx_producto_tipo` en `IdTipo`
- INDEX: `idx_producto_stock` en `Stock`

**Constraints**:
- `SKU` debe ser único
- `IdTipo` debe existir en tabla `Clases`
- `Valor_venta` debe ser mayor que `Valor_costo` (validado por trigger)
- `Stock` no puede ser negativo (validado por trigger)
- No se puede eliminar si tiene registros relacionados en `Items`
- ON DELETE RESTRICT, ON UPDATE CASCADE

**Triggers**:
- `trg_validate_precios` (BEFORE INSERT, BEFORE UPDATE): Valida que Valor_venta > Valor_costo
- `trg_validate_stock_negativo` (BEFORE INSERT, BEFORE UPDATE): Valida que Stock >= 0

**Datos de Ejemplo**:
```sql
IdProducto | Nombre         | SKU    | IdTipo | Stock | Foto                          | Valor_costo | Valor_venta
-----------|----------------|--------|--------|-------|-------------------------------|-------------|-------------
1          | PlayStation 5  | 100001 | 1      | 50    | https://example.com/ps5.jpg   | 350000.00   | 500000.00
2          | Zapatillas Nike| 200001 | 2      | 100   | https://example.com/nike.jpg  | 35000.00    | 50000.00
```

**Cálculos Derivados**:
- Margen de ganancia: `((Valor_venta - Valor_costo) / Valor_venta) * 100`
- Valor total en stock: `Stock * Valor_venta`

---

## Tabla: Ordenes

**Descripción**: Almacena las órdenes de compra realizadas por los clientes.

| Campo | Tipo de Dato | Longitud | Nulo | Clave | Default | Descripción |
|-------|--------------|----------|------|-------|---------|-------------|
| IdOrden | INT | - | NO | PK | AUTO_INCREMENT | Identificador único de la orden |
| IdCliente | INT | - | NO | FK | - | Cliente que realizó la orden |
| Fecha | TIMESTAMP | - | NO | - | CURRENT_TIMESTAMP | Fecha y hora de creación de la orden |

**Índices**:
- PRIMARY KEY: `IdOrden`
- FOREIGN KEY: `fk_orden_cliente` en `IdCliente` → `Clientes(IdCliente)`
- INDEX: `idx_orden_cliente` en `IdCliente`
- INDEX: `idx_orden_fecha` en `Fecha`

**Constraints**:
- `IdCliente` debe existir en tabla `Clientes`
- Una orden debe tener al menos un item (validado en aplicación)
- ON DELETE RESTRICT, ON UPDATE CASCADE

**Datos de Ejemplo**:
```sql
IdOrden | IdCliente | Fecha
--------|-----------|---------------------
1       | 1         | 2026-06-25 20:30:00
2       | 1         | 2026-06-20 15:20:00
```

**Cálculos Derivados**:
- Total de la orden: `SUM(Items.Cantidad * Items.PrecioVenta)` para todos los items de la orden
- Cantidad de items: `COUNT(*)` de items relacionados

---

## Tabla: Items

**Descripción**: Almacena el detalle de productos incluidos en cada orden.

| Campo | Tipo de Dato | Longitud | Nulo | Clave | Default | Descripción |
|-------|--------------|----------|------|-------|---------|-------------|
| IdOrden | INT | - | NO | PK, FK | - | Referencia a la orden |
| IdProducto | INT | - | NO | PK, FK | - | Referencia al producto |
| Cantidad | INT | - | NO | - | - | Cantidad de unidades del producto |
| PrecioVenta | DECIMAL | 10,2 | NO | - | - | Precio unitario al momento de la venta |

**Índices**:
- PRIMARY KEY: `(IdOrden, IdProducto)` (clave compuesta)
- FOREIGN KEY: `fk_item_orden` en `IdOrden` → `Ordenes(IdOrden)`
- FOREIGN KEY: `fk_item_producto` en `IdProducto` → `Productos(IdProducto)`
- INDEX: `idx_items_producto` en `IdProducto`

**Constraints**:
- `IdOrden` debe existir en tabla `Ordenes`
- `IdProducto` debe existir en tabla `Productos`
- `Cantidad` debe ser mayor que 0 (validado por trigger)
- `PrecioVenta` debe ser mayor que 0 (validado por trigger)
- Debe haber stock suficiente en `Productos` (validado por trigger)
- ON DELETE CASCADE para `IdOrden` (al eliminar orden, se eliminan sus items)
- ON DELETE RESTRICT para `IdProducto` (no se puede eliminar producto si está en items)
- ON UPDATE CASCADE

**Triggers**:
- `trg_validate_stock` (BEFORE INSERT): Valida que hay stock suficiente
- `trg_update_stock` (AFTER INSERT): Actualiza el stock del producto
- `trg_validate_cantidad` (BEFORE INSERT, BEFORE UPDATE): Valida que Cantidad > 0
- `trg_validate_precio` (BEFORE INSERT, BEFORE UPDATE): Valida que PrecioVenta > 0

**Datos de Ejemplo**:
```sql
IdOrden | IdProducto | Cantidad | PrecioVenta
--------|------------|----------|-------------
1       | 1          | 2        | 500000.00
1       | 5          | 1        | 350000.00
2       | 2          | 3        | 50000.00
```

**Cálculos Derivados**:
- Subtotal del item: `Cantidad * PrecioVenta`

**Notas Importantes**:
- El `PrecioVenta` se captura al momento de crear el item, no se actualiza si cambia el precio del producto
- Al insertar un item, el stock del producto se reduce automáticamente
- No se permite modificar items una vez creados (inmutabilidad de órdenes)

---

## Relaciones entre Tablas

### Diagrama de Relaciones

```
Pais (1) ──────────── (N) Ciudades
  │                         │
  │                         │
  └────────── (N) Clientes (N) ──┘
                    │
                    │
                    (1)
                    │
                 Ordenes (1) ────── (N) Items
                                         │
                                         │
                                        (N)
                                         │
Clases (1) ────── (N) Productos ────────┘
```

### Descripción de Relaciones

1. **Pais → Ciudades** (1:N)
   - Un país puede tener muchas ciudades
   - Una ciudad pertenece a un solo país
   - Constraint: ON DELETE RESTRICT

2. **Pais → Clientes** (1:N)
   - Un país puede tener muchos clientes
   - Un cliente pertenece a un solo país
   - Constraint: ON DELETE RESTRICT

3. **Ciudades → Clientes** (1:N)
   - Una ciudad puede tener muchos clientes
   - Un cliente pertenece a una sola ciudad
   - Constraint: ON DELETE RESTRICT
   - Validación adicional: La ciudad debe pertenecer al país del cliente

4. **Clases → Productos** (1:N)
   - Una clase puede tener muchos productos
   - Un producto pertenece a una sola clase
   - Constraint: ON DELETE RESTRICT

5. **Clientes → Ordenes** (1:N)
   - Un cliente puede tener muchas órdenes
   - Una orden pertenece a un solo cliente
   - Constraint: ON DELETE RESTRICT

6. **Ordenes → Items** (1:N)
   - Una orden puede tener muchos items
   - Un item pertenece a una sola orden
   - Constraint: ON DELETE CASCADE

7. **Productos → Items** (1:N)
   - Un producto puede estar en muchos items
   - Un item referencia a un solo producto
   - Constraint: ON DELETE RESTRICT

---

## Tipos de Datos Utilizados

| Tipo | Uso | Rango/Características |
|------|-----|----------------------|
| INT | IDs, cantidades, SKU | -2,147,483,648 a 2,147,483,647 |
| VARCHAR(n) | Textos variables | Hasta n caracteres |
| DECIMAL(10,2) | Valores monetarios | Precisión de 10 dígitos, 2 decimales |
| TIMESTAMP | Fechas y horas | '1970-01-01 00:00:01' UTC a '2038-01-19 03:14:07' UTC |

---

## Convenciones de Nomenclatura

### Tablas
- Nombres en singular o plural según contexto
- Primera letra mayúscula
- Ejemplos: `Pais`, `Clientes`, `Productos`

### Campos
- CamelCase con primera letra mayúscula
- IDs con prefijo "Id"
- Ejemplos: `IdCliente`, `Nombre`, `Valor_costo`

### Índices
- Prefijo según tipo: `idx_` para índices normales, `fk_` para foreign keys
- Nombre descriptivo del campo o relación
- Ejemplos: `idx_cliente_email`, `fk_orden_cliente`

### Triggers
- Prefijo `trg_`
- Nombre descriptivo de la acción
- Ejemplos: `trg_validate_stock`, `trg_update_stock`

---

## Valores por Defecto

| Tabla | Campo | Valor Default | Razón |
|-------|-------|---------------|-------|
| Productos | Stock | 0 | Productos nuevos sin inventario inicial |
| Ordenes | Fecha | CURRENT_TIMESTAMP | Captura automática de fecha/hora |

---

## Campos Calculados y Derivados

Estos campos no se almacenan en la base de datos pero se calculan en consultas:

| Campo Calculado | Fórmula | Tabla Base |
|-----------------|---------|------------|
| Margen | `((Valor_venta - Valor_costo) / Valor_venta) * 100` | Productos |
| Subtotal Item | `Cantidad * PrecioVenta` | Items |
| Total Orden | `SUM(Items.Cantidad * Items.PrecioVenta)` | Ordenes + Items |
| Valor Stock | `Stock * Valor_venta` | Productos |

---

## Auditoría y Trazabilidad

### Campos de Auditoría (Recomendados para Futuro)

Para mejorar la trazabilidad, se recomienda agregar en futuras versiones:

```sql
FechaCreacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
FechaModificacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
UsuarioCreacion VARCHAR(50)
UsuarioModificacion VARCHAR(50)
```

---

## Consideraciones de Performance

### Índices Estratégicos

Los índices están diseñados para optimizar:
1. Búsquedas por email de cliente
2. Consultas de productos por categoría
3. Consultas de órdenes por cliente
4. Consultas de órdenes por fecha
5. Verificación de stock disponible

### Tamaño Estimado de Datos

| Tabla | Registros Iniciales | Crecimiento Estimado | Tamaño Aprox. |
|-------|---------------------|----------------------|---------------|
| Pais | 5 | Bajo | < 1 KB |
| Ciudades | 50 | Bajo | < 10 KB |
| Clientes | 0 | Alto | Variable |
| Clases | 20 | Bajo | < 5 KB |
| Productos | 50 | Medio | ~50 KB |
| Ordenes | 0 | Alto | Variable |
| Items | 0 | Muy Alto | Variable |

---

## Mantenimiento

### Tareas Periódicas Recomendadas

1. **Diario**:
   - Backup completo de base de datos
   - Verificación de integridad

2. **Semanal**:
   - Análisis de queries lentas
   - Optimización de índices

3. **Mensual**:
   - Limpieza de datos obsoletos
   - Análisis de crecimiento de tablas
   - Revisión de performance

---

## Versión del Diccionario

- **Versión**: 1.0.0
- **Fecha**: 2026-06-25
- **Última Actualización**: Creación inicial
- **Próxima Revisión**: Después de implementación de Parte 2 (Middleware)