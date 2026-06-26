# Diagrama de Clases UML - Sistema E-Commerce

## Modelo de Dominio Completo

```mermaid
classDiagram
    class Pais {
        +int IdPais PK
        +string Nombre
        +getPaises() List~Pais~
        +getPaisById(id) Pais
        +crearPais(nombre) Pais
    }

    class Ciudades {
        +int IdCiudad PK
        +int IdPais FK
        +string Ciudad
        +getCiudadesByPais(idPais) List~Ciudades~
        +getCiudadById(id) Ciudades
        +crearCiudad(idPais, nombre) Ciudades
    }

    class Clientes {
        +int IdCliente PK
        +string Nombre
        +string Direccion
        +int IdCiudad FK
        +int IdPais FK
        +string Telefono
        +string Email
        +crearCliente(datos) Clientes
        +actualizarCliente(id, datos) bool
        +obtenerCliente(id) Clientes
        +validarEmail() bool
        +validarUbicacion() bool
    }

    class Clases {
        +int IdTipo PK
        +string Nombre
        +getClases() List~Clases~
        +getClaseById(id) Clases
        +crearClase(nombre) Clases
    }

    class Productos {
        +int IdProducto PK
        +string Nombre
        +int SKU
        +int IdTipo FK
        +int Stock
        +string Foto
        +decimal Valor_costo
        +decimal Valor_venta
        +getProductos() List~Productos~
        +getProductoById(id) Productos
        +getProductosByCategoria(idTipo) List~Productos~
        +crearProducto(datos) Productos
        +actualizarStock(id, cantidad) bool
        +validarStock(cantidad) bool
        +calcularMargen() decimal
    }

    class Ordenes {
        +int IdOrden PK
        +int IdCliente FK
        +timestamp Fecha
        +crearOrden(idCliente) Ordenes
        +getOrdenById(id) Ordenes
        +getOrdenesByCliente(idCliente) List~Ordenes~
        +calcularTotal() decimal
        +getItems() List~Items~
    }

    class Items {
        +int IdOrden PK,FK
        +int IdProducto PK,FK
        +int Cantidad
        +decimal PrecioVenta
        +agregarItem(idOrden, idProducto, cantidad) Items
        +calcularSubtotal() decimal
        +validarStock() bool
    }

    %% Relaciones
    Pais "1" --> "0..*" Ciudades : contiene
    Pais "1" --> "0..*" Clientes : reside
    Ciudades "1" --> "0..*" Clientes : ubicado_en
    Clases "1" --> "0..*" Productos : categoriza
    Clientes "1" --> "0..*" Ordenes : realiza
    Ordenes "1" --> "1..*" Items : contiene
    Productos "1" --> "0..*" Items : incluido_en
```

---

## Descripción de Clases

### 1. Clase Pais

**Responsabilidad**: Gestionar información de países disponibles en el sistema

**Atributos**:
- `IdPais`: Identificador único (PK, AUTO_INCREMENT)
- `Nombre`: Nombre del país (VARCHAR 50, NOT NULL, UNIQUE)

**Métodos**:
- `getPaises()`: Retorna lista de todos los países
- `getPaisById(id)`: Obtiene un país específico por ID
- `crearPais(nombre)`: Crea un nuevo país

**Reglas de Negocio**:
- No se puede eliminar si tiene ciudades o clientes asociados
- El nombre debe ser único

---

### 2. Clase Ciudades

**Responsabilidad**: Gestionar ciudades por país

**Atributos**:
- `IdCiudad`: Identificador único (PK, AUTO_INCREMENT)
- `IdPais`: Referencia al país (FK, NOT NULL)
- `Ciudad`: Nombre de la ciudad (VARCHAR 50, NOT NULL)

**Métodos**:
- `getCiudadesByPais(idPais)`: Lista ciudades de un país
- `getCiudadById(id)`: Obtiene una ciudad específica
- `crearCiudad(idPais, nombre)`: Crea nueva ciudad

**Reglas de Negocio**:
- Debe pertenecer a un país válido
- No se puede eliminar si tiene clientes asociados

**Relaciones**:
- Pertenece a un Pais (N:1)
- Tiene múltiples Clientes (1:N)

---

### 3. Clase Clientes

**Responsabilidad**: Gestionar información de clientes del sistema

**Atributos**:
- `IdCliente`: Identificador único (PK, AUTO_INCREMENT)
- `Nombre`: Nombre completo (VARCHAR 50, NOT NULL)
- `Direccion`: Dirección física (VARCHAR 50)
- `IdCiudad`: Ciudad del cliente (FK, NOT NULL)
- `IdPais`: País del cliente (FK, NOT NULL)
- `Telefono`: Número telefónico (VARCHAR 20)
- `Email`: Correo electrónico (VARCHAR 50, UNIQUE)

**Métodos**:
- `crearCliente(datos)`: Registra nuevo cliente
- `actualizarCliente(id, datos)`: Actualiza información
- `obtenerCliente(id)`: Obtiene datos del cliente
- `validarEmail()`: Valida formato de email
- `validarUbicacion()`: Valida que ciudad pertenezca al país

**Reglas de Negocio**:
- Email debe ser único si se proporciona
- IdCiudad debe pertenecer al IdPais especificado
- No se puede eliminar si tiene órdenes asociadas

**Relaciones**:
- Pertenece a un Pais (N:1)
- Pertenece a una Ciudad (N:1)
- Tiene múltiples Ordenes (1:N)

---

### 4. Clase Clases

**Responsabilidad**: Gestionar categorías/tipos de productos

**Atributos**:
- `IdTipo`: Identificador único (PK, AUTO_INCREMENT)
- `Nombre`: Nombre de la categoría (VARCHAR 50, NOT NULL, UNIQUE)

**Métodos**:
- `getClases()`: Lista todas las categorías
- `getClaseById(id)`: Obtiene una categoría específica
- `crearClase(nombre)`: Crea nueva categoría

**Reglas de Negocio**:
- Nombre debe ser único
- No se puede eliminar si tiene productos asociados

**Relaciones**:
- Tiene múltiples Productos (1:N)

---

### 5. Clase Productos

**Responsabilidad**: Gestionar catálogo de productos disponibles

**Atributos**:
- `IdProducto`: Identificador único (PK, AUTO_INCREMENT)
- `Nombre`: Nombre del producto (VARCHAR 50, NOT NULL)
- `SKU`: Código único del producto (INT, UNIQUE, NOT NULL)
- `IdTipo`: Categoría del producto (FK, NOT NULL)
- `Stock`: Cantidad disponible (INT, DEFAULT 0)
- `Foto`: URL de imagen (VARCHAR 500)
- `Valor_costo`: Costo de adquisición (DECIMAL 10,2)
- `Valor_venta`: Precio de venta (DECIMAL 10,2)

**Métodos**:
- `getProductos()`: Lista todos los productos
- `getProductoById(id)`: Obtiene producto específico
- `getProductosByCategoria(idTipo)`: Productos por categoría
- `crearProducto(datos)`: Registra nuevo producto
- `actualizarStock(id, cantidad)`: Modifica inventario
- `validarStock(cantidad)`: Verifica disponibilidad
- `calcularMargen()`: Calcula margen de ganancia

**Reglas de Negocio**:
- SKU debe ser único
- Valor_venta debe ser mayor que Valor_costo
- Stock no puede ser negativo
- No se puede eliminar si está en items de órdenes

**Relaciones**:
- Pertenece a una Clase (N:1)
- Está en múltiples Items (1:N)

---

### 6. Clase Ordenes

**Responsabilidad**: Gestionar órdenes de compra de clientes

**Atributos**:
- `IdOrden`: Identificador único (PK, AUTO_INCREMENT)
- `IdCliente`: Cliente que realiza la orden (FK, NOT NULL)
- `Fecha`: Fecha y hora de creación (TIMESTAMP, DEFAULT CURRENT_TIMESTAMP)

**Métodos**:
- `crearOrden(idCliente)`: Crea nueva orden
- `getOrdenById(id)`: Obtiene orden específica
- `getOrdenesByCliente(idCliente)`: Órdenes de un cliente
- `calcularTotal()`: Suma total de la orden
- `getItems()`: Obtiene items de la orden

**Reglas de Negocio**:
- Debe tener al menos un item
- Cliente debe existir
- Fecha se asigna automáticamente

**Relaciones**:
- Pertenece a un Cliente (N:1)
- Tiene múltiples Items (1:N)

---

### 7. Clase Items

**Responsabilidad**: Gestionar detalle de productos en cada orden

**Atributos**:
- `IdOrden`: Referencia a orden (PK, FK)
- `IdProducto`: Referencia a producto (PK, FK)
- `Cantidad`: Cantidad de productos (INT, NOT NULL)
- `PrecioVenta`: Precio al momento de venta (DECIMAL 10,2, NOT NULL)

**Métodos**:
- `agregarItem(idOrden, idProducto, cantidad)`: Agrega producto a orden
- `calcularSubtotal()`: Calcula cantidad × precio
- `validarStock()`: Verifica disponibilidad antes de agregar

**Reglas de Negocio**:
- Cantidad debe ser mayor que 0
- Debe haber stock suficiente
- PrecioVenta se toma del producto al momento de la venta
- Al agregar, se actualiza el stock del producto

**Relaciones**:
- Pertenece a una Orden (N:1)
- Referencia a un Producto (N:1)

---

## Patrones de Diseño Aplicados

### 1. Repository Pattern
Cada clase tiene métodos para acceso a datos:
- `get*()`: Consultas
- `crear*()`: Inserciones
- `actualizar*()`: Actualizaciones

### 2. Domain Model Pattern
Las clases representan entidades del dominio con:
- Atributos que reflejan la estructura de datos
- Métodos que encapsulan lógica de negocio
- Validaciones integradas

### 3. Foreign Key Pattern
Relaciones mediante claves foráneas:
- Integridad referencial garantizada
- Cascadas controladas
- Restricciones de eliminación

---

## Diagrama de Relaciones Simplificado

```mermaid
graph LR
    P[Pais] --> C[Ciudades]
    P --> CL[Clientes]
    C --> CL
    CLS[Clases] --> PR[Productos]
    CL --> O[Ordenes]
    O --> I[Items]
    PR --> I

    style P fill:#ffcccc
    style C fill:#ffcccc
    style CL fill:#ccffcc
    style CLS fill:#ccccff
    style PR fill:#ccccff
    style O fill:#ffffcc
    style I fill:#ffffcc
```

**Leyenda**:
- 🔴 Rojo: Datos maestros geográficos
- 🟢 Verde: Datos de clientes
- 🔵 Azul: Catálogo de productos
- 🟡 Amarillo: Transacciones

---

## Multiplicidad de Relaciones

| Relación | Multiplicidad | Descripción |
|----------|---------------|-------------|
| Pais → Ciudades | 1:N | Un país tiene muchas ciudades |
| Pais → Clientes | 1:N | Un país tiene muchos clientes |
| Ciudades → Clientes | 1:N | Una ciudad tiene muchos clientes |
| Clases → Productos | 1:N | Una clase tiene muchos productos |
| Clientes → Ordenes | 1:N | Un cliente tiene muchas órdenes |
| Ordenes → Items | 1:N | Una orden tiene muchos items |
| Productos → Items | 1:N | Un producto está en muchos items |

---

## Operaciones CRUD por Clase

### Pais
- ✅ Create: Crear nuevo país
- ✅ Read: Consultar países
- ⚠️ Update: Actualizar nombre
- ❌ Delete: Restringido si tiene relaciones

### Ciudades
- ✅ Create: Crear nueva ciudad
- ✅ Read: Consultar ciudades
- ⚠️ Update: Actualizar nombre
- ❌ Delete: Restringido si tiene clientes

### Clientes
- ✅ Create: Registrar cliente
- ✅ Read: Consultar clientes
- ✅ Update: Actualizar datos
- ⚠️ Delete: Restringido si tiene órdenes

### Clases
- ✅ Create: Crear categoría
- ✅ Read: Consultar categorías
- ⚠️ Update: Actualizar nombre
- ❌ Delete: Restringido si tiene productos

### Productos
- ✅ Create: Registrar producto
- ✅ Read: Consultar productos
- ✅ Update: Actualizar datos y stock
- ⚠️ Delete: Restringido si está en órdenes

### Ordenes
- ✅ Create: Crear orden
- ✅ Read: Consultar órdenes
- ❌ Update: No permitido (inmutable)
- ⚠️ Delete: Elimina items en cascada

### Items
- ✅ Create: Agregar item a orden
- ✅ Read: Consultar items
- ❌ Update: No permitido (inmutable)
- ✅ Delete: Eliminar item de orden

---

## Validaciones por Clase

### Clientes
1. Email único y formato válido
2. IdCiudad debe pertenecer a IdPais
3. Teléfono formato válido (opcional)

### Productos
1. SKU único
2. Valor_venta > Valor_costo
3. Stock >= 0
4. URL de foto válida (opcional)

### Items
1. Cantidad > 0
2. Stock suficiente en Productos
3. PrecioVenta > 0
4. Orden y Producto deben existir

---

## Índices Recomendados

```sql
-- Pais
CREATE INDEX idx_pais_nombre ON Pais(Nombre);

-- Ciudades
CREATE INDEX idx_ciudad_pais ON Ciudades(IdPais);

-- Clientes
CREATE INDEX idx_cliente_email ON Clientes(Email);
CREATE INDEX idx_cliente_pais ON Clientes(IdPais);
CREATE INDEX idx_cliente_ciudad ON Clientes(IdCiudad);

-- Productos
CREATE INDEX idx_producto_sku ON Productos(SKU);
CREATE INDEX idx_producto_tipo ON Productos(IdTipo);
CREATE INDEX idx_producto_stock ON Productos(Stock);

-- Ordenes
CREATE INDEX idx_orden_cliente ON Ordenes(IdCliente);
CREATE INDEX idx_orden_fecha ON Ordenes(Fecha);

-- Items
CREATE INDEX idx_items_producto ON Items(IdProducto);
```

---

## Consideraciones de Implementación

### Para Middleware (Quarkus)
- Crear entidades JPA correspondientes a cada clase
- Implementar repositorios para acceso a datos
- Usar DTOs para transferencia de datos
- Validaciones con Bean Validation

### Para Frontend
- Modelos TypeScript/JavaScript correspondientes
- Servicios para comunicación con APIs
- Validaciones del lado del cliente
- Manejo de estados

---

## Extensibilidad Futura

### Posibles Extensiones
1. **Clase Pagos**: Gestionar métodos de pago
2. **Clase Envios**: Tracking de envíos
3. **Clase Promociones**: Descuentos y ofertas
4. **Clase Reseñas**: Opiniones de productos
5. **Clase Carrito**: Carrito de compras temporal

### Modificaciones Sugeridas
1. Agregar campo `Estado` en Ordenes (Pendiente, Procesada, Enviada, etc.)
2. Agregar campo `Activo` en Productos (soft delete)
3. Agregar auditoría (FechaCreacion, FechaModificacion, UsuarioModificacion)