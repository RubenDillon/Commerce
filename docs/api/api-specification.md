# Especificación de APIs REST - Sistema E-Commerce

## Información General

**Base URL**: `http://10.241.128.141:8080/api/v1`  
**Protocolo**: HTTP/HTTPS  
**Formato**: JSON  
**Autenticación**: JWT Bearer Token  
**Versión**: 1.0.0

---

## Autenticación

Todas las APIs (excepto las públicas) requieren un token JWT en el header:

```http
Authorization: Bearer {token}
```

### Obtener Token

**Endpoint**: `POST /auth/login`

**Request**:
```json
{
  "email": "usuario@example.com",
  "password": "password123"
}
```

**Response** (200 OK):
```json
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "expiresIn": 3600,
  "user": {
    "idCliente": 1,
    "nombre": "Juan Pérez",
    "email": "usuario@example.com"
  }
}
```

---

## 1. APIs de Países

### 1.1 Listar Países

**Endpoint**: `GET /paises`  
**Autenticación**: No requerida  
**Descripción**: Obtiene lista de todos los países disponibles

**Response** (200 OK):
```json
{
  "success": true,
  "data": [
    {
      "idPais": 1,
      "nombre": "Argentina"
    },
    {
      "idPais": 2,
      "nombre": "Chile"
    }
  ],
  "count": 5
}
```

### 1.2 Obtener País por ID

**Endpoint**: `GET /paises/{id}`  
**Autenticación**: No requerida

**Response** (200 OK):
```json
{
  "success": true,
  "data": {
    "idPais": 1,
    "nombre": "Argentina",
    "ciudades": 10
  }
}
```

---

## 2. APIs de Ciudades

### 2.1 Listar Ciudades

**Endpoint**: `GET /ciudades`  
**Autenticación**: No requerida  
**Query Parameters**:
- `idPais` (opcional): Filtrar por país

**Ejemplo**: `GET /ciudades?idPais=1`

**Response** (200 OK):
```json
{
  "success": true,
  "data": [
    {
      "idCiudad": 1,
      "ciudad": "Buenos Aires",
      "idPais": 1,
      "nombrePais": "Argentina"
    },
    {
      "idCiudad": 2,
      "ciudad": "Córdoba",
      "idPais": 1,
      "nombrePais": "Argentina"
    }
  ],
  "count": 10
}
```

### 2.2 Obtener Ciudad por ID

**Endpoint**: `GET /ciudades/{id}`  
**Autenticación**: No requerida

**Response** (200 OK):
```json
{
  "success": true,
  "data": {
    "idCiudad": 1,
    "ciudad": "Buenos Aires",
    "idPais": 1,
    "nombrePais": "Argentina"
  }
}
```

---

## 3. APIs de Clientes

### 3.1 Crear Cliente

**Endpoint**: `POST /clientes`  
**Autenticación**: No requerida (registro público)

**Request**:
```json
{
  "nombre": "Juan Pérez",
  "direccion": "Av. Corrientes 1234",
  "idCiudad": 1,
  "idPais": 1,
  "telefono": "+54 11 1234-5678",
  "email": "juan.perez@example.com",
  "password": "password123"
}
```

**Response** (201 Created):
```json
{
  "success": true,
  "message": "Cliente creado exitosamente",
  "data": {
    "idCliente": 1,
    "nombre": "Juan Pérez",
    "direccion": "Av. Corrientes 1234",
    "idCiudad": 1,
    "ciudad": "Buenos Aires",
    "idPais": 1,
    "pais": "Argentina",
    "telefono": "+54 11 1234-5678",
    "email": "juan.perez@example.com"
  }
}
```

**Errores**:
- `400 Bad Request`: Datos inválidos o ciudad no pertenece al país
- `409 Conflict`: Email ya registrado

### 3.2 Obtener Cliente

**Endpoint**: `GET /clientes/{id}`  
**Autenticación**: Requerida (propio cliente o admin)

**Response** (200 OK):
```json
{
  "success": true,
  "data": {
    "idCliente": 1,
    "nombre": "Juan Pérez",
    "direccion": "Av. Corrientes 1234",
    "ciudad": "Buenos Aires",
    "pais": "Argentina",
    "telefono": "+54 11 1234-5678",
    "email": "juan.perez@example.com"
  }
}
```

### 3.3 Actualizar Cliente

**Endpoint**: `PUT /clientes/{id}`  
**Autenticación**: Requerida (propio cliente o admin)

**Request**:
```json
{
  "nombre": "Juan Pérez",
  "direccion": "Nueva Dirección 5678",
  "idCiudad": 2,
  "telefono": "+54 11 8765-4321"
}
```

**Response** (200 OK):
```json
{
  "success": true,
  "message": "Cliente actualizado exitosamente",
  "data": {
    "idCliente": 1,
    "nombre": "Juan Pérez",
    "direccion": "Nueva Dirección 5678",
    "ciudad": "Córdoba",
    "pais": "Argentina",
    "telefono": "+54 11 8765-4321",
    "email": "juan.perez@example.com"
  }
}
```

---

## 4. APIs de Clases (Categorías)

### 4.1 Listar Clases

**Endpoint**: `GET /clases`  
**Autenticación**: No requerida

**Response** (200 OK):
```json
{
  "success": true,
  "data": [
    {
      "idTipo": 1,
      "nombre": "Electrónicos",
      "cantidadProductos": 15
    },
    {
      "idTipo": 2,
      "nombre": "Indumentaria",
      "cantidadProductos": 20
    }
  ],
  "count": 20
}
```

### 4.2 Obtener Clase por ID

**Endpoint**: `GET /clases/{id}`  
**Autenticación**: No requerida

**Response** (200 OK):
```json
{
  "success": true,
  "data": {
    "idTipo": 1,
    "nombre": "Electrónicos",
    "cantidadProductos": 15
  }
}
```

---

## 5. APIs de Productos

### 5.1 Listar Productos

**Endpoint**: `GET /productos`  
**Autenticación**: No requerida  
**Query Parameters**:
- `idTipo` (opcional): Filtrar por categoría
- `disponibles` (opcional): true/false - Solo con stock
- `buscar` (opcional): Búsqueda por nombre
- `page` (opcional): Número de página (default: 1)
- `limit` (opcional): Items por página (default: 20)

**Ejemplo**: `GET /productos?idTipo=1&disponibles=true&page=1&limit=10`

**Response** (200 OK):
```json
{
  "success": true,
  "data": [
    {
      "idProducto": 1,
      "nombre": "PlayStation 5",
      "sku": 100001,
      "idTipo": 1,
      "categoria": "Electrónicos",
      "stock": 50,
      "foto": "https://example.com/images/ps5.jpg",
      "valorCosto": 350000.00,
      "valorVenta": 500000.00,
      "margen": 30.0
    }
  ],
  "pagination": {
    "page": 1,
    "limit": 10,
    "total": 50,
    "pages": 5
  }
}
```

### 5.2 Obtener Producto por ID

**Endpoint**: `GET /productos/{id}`  
**Autenticación**: No requerida

**Response** (200 OK):
```json
{
  "success": true,
  "data": {
    "idProducto": 1,
    "nombre": "PlayStation 5",
    "sku": 100001,
    "idTipo": 1,
    "categoria": "Electrónicos",
    "stock": 50,
    "foto": "https://example.com/images/ps5.jpg",
    "valorCosto": 350000.00,
    "valorVenta": 500000.00,
    "margen": 30.0,
    "descripcion": "Consola de videojuegos de última generación"
  }
}
```

### 5.3 Crear Producto

**Endpoint**: `POST /productos`  
**Autenticación**: Requerida (Admin)

**Request**:
```json
{
  "nombre": "PlayStation 5",
  "sku": 100001,
  "idTipo": 1,
  "stock": 50,
  "foto": "https://example.com/images/ps5.jpg",
  "valorCosto": 350000.00,
  "valorVenta": 500000.00
}
```

**Response** (201 Created):
```json
{
  "success": true,
  "message": "Producto creado exitosamente",
  "data": {
    "idProducto": 1,
    "nombre": "PlayStation 5",
    "sku": 100001,
    "idTipo": 1,
    "stock": 50,
    "foto": "https://example.com/images/ps5.jpg",
    "valorCosto": 350000.00,
    "valorVenta": 500000.00
  }
}
```

**Errores**:
- `400 Bad Request`: Datos inválidos o valorVenta <= valorCosto
- `409 Conflict`: SKU ya existe

### 5.4 Actualizar Producto

**Endpoint**: `PUT /productos/{id}`  
**Autenticación**: Requerida (Admin)

**Request**:
```json
{
  "nombre": "PlayStation 5 Digital",
  "stock": 45,
  "valorVenta": 480000.00
}
```

**Response** (200 OK):
```json
{
  "success": true,
  "message": "Producto actualizado exitosamente",
  "data": {
    "idProducto": 1,
    "nombre": "PlayStation 5 Digital",
    "stock": 45,
    "valorVenta": 480000.00
  }
}
```

### 5.5 Actualizar Stock

**Endpoint**: `PATCH /productos/{id}/stock`  
**Autenticación**: Requerida (Admin)

**Request**:
```json
{
  "stock": 100
}
```

**Response** (200 OK):
```json
{
  "success": true,
  "message": "Stock actualizado exitosamente",
  "data": {
    "idProducto": 1,
    "nombre": "PlayStation 5",
    "stockAnterior": 50,
    "stockNuevo": 100
  }
}
```

---

## 6. APIs de Órdenes

### 6.1 Crear Orden

**Endpoint**: `POST /ordenes`  
**Autenticación**: Requerida

**Request**:
```json
{
  "idCliente": 1,
  "items": [
    {
      "idProducto": 1,
      "cantidad": 2
    },
    {
      "idProducto": 5,
      "cantidad": 1
    }
  ]
}
```

**Response** (201 Created):
```json
{
  "success": true,
  "message": "Orden creada exitosamente",
  "data": {
    "idOrden": 1,
    "idCliente": 1,
    "fecha": "2026-06-25T20:30:00Z",
    "items": [
      {
        "idProducto": 1,
        "nombre": "PlayStation 5",
        "cantidad": 2,
        "precioVenta": 500000.00,
        "subtotal": 1000000.00
      },
      {
        "idProducto": 5,
        "nombre": "Nintendo Switch 2",
        "cantidad": 1,
        "precioVenta": 350000.00,
        "subtotal": 350000.00
      }
    ],
    "total": 1350000.00
  }
}
```

**Errores**:
- `400 Bad Request`: Datos inválidos o carrito vacío
- `404 Not Found`: Cliente o producto no existe
- `409 Conflict`: Stock insuficiente

### 6.2 Obtener Orden por ID

**Endpoint**: `GET /ordenes/{id}`  
**Autenticación**: Requerida (propio cliente o admin)

**Response** (200 OK):
```json
{
  "success": true,
  "data": {
    "idOrden": 1,
    "idCliente": 1,
    "nombreCliente": "Juan Pérez",
    "fecha": "2026-06-25T20:30:00Z",
    "items": [
      {
        "idProducto": 1,
        "nombre": "PlayStation 5",
        "cantidad": 2,
        "precioVenta": 500000.00,
        "subtotal": 1000000.00
      }
    ],
    "total": 1000000.00
  }
}
```

### 6.3 Listar Órdenes de un Cliente

**Endpoint**: `GET /clientes/{idCliente}/ordenes`  
**Autenticación**: Requerida (propio cliente o admin)  
**Query Parameters**:
- `page` (opcional): Número de página
- `limit` (opcional): Items por página

**Response** (200 OK):
```json
{
  "success": true,
  "data": [
    {
      "idOrden": 1,
      "fecha": "2026-06-25T20:30:00Z",
      "cantidadItems": 2,
      "total": 1350000.00
    },
    {
      "idOrden": 2,
      "fecha": "2026-06-20T15:20:00Z",
      "cantidadItems": 1,
      "total": 500000.00
    }
  ],
  "pagination": {
    "page": 1,
    "limit": 20,
    "total": 5,
    "pages": 1
  }
}
```

### 6.4 Listar Todas las Órdenes

**Endpoint**: `GET /ordenes`  
**Autenticación**: Requerida (Admin)  
**Query Parameters**:
- `idCliente` (opcional): Filtrar por cliente
- `desde` (opcional): Fecha inicio (YYYY-MM-DD)
- `hasta` (opcional): Fecha fin (YYYY-MM-DD)
- `page` (opcional): Número de página
- `limit` (opcional): Items por página

**Response** (200 OK):
```json
{
  "success": true,
  "data": [
    {
      "idOrden": 1,
      "idCliente": 1,
      "nombreCliente": "Juan Pérez",
      "fecha": "2026-06-25T20:30:00Z",
      "total": 1350000.00
    }
  ],
  "pagination": {
    "page": 1,
    "limit": 20,
    "total": 100,
    "pages": 5
  }
}
```

---

## 7. APIs de Reportes

### 7.1 Ventas por Categoría

**Endpoint**: `GET /reportes/ventas-por-categoria`  
**Autenticación**: Requerida (Admin)  
**Query Parameters**:
- `desde` (opcional): Fecha inicio
- `hasta` (opcional): Fecha fin

**Response** (200 OK):
```json
{
  "success": true,
  "data": [
    {
      "categoria": "Electrónicos",
      "cantidadOrdenes": 50,
      "cantidadProductos": 120,
      "totalVentas": 15000000.00,
      "porcentaje": 45.5
    },
    {
      "categoria": "Indumentaria",
      "cantidadOrdenes": 80,
      "cantidadProductos": 200,
      "totalVentas": 10000000.00,
      "porcentaje": 30.3
    }
  ],
  "totales": {
    "totalOrdenes": 150,
    "totalProductos": 400,
    "totalVentas": 33000000.00
  }
}
```

### 7.2 Productos Más Vendidos

**Endpoint**: `GET /reportes/productos-mas-vendidos`  
**Autenticación**: Requerida (Admin)  
**Query Parameters**:
- `limit` (opcional): Top N productos (default: 10)
- `desde` (opcional): Fecha inicio
- `hasta` (opcional): Fecha fin

**Response** (200 OK):
```json
{
  "success": true,
  "data": [
    {
      "idProducto": 1,
      "nombre": "PlayStation 5",
      "categoria": "Electrónicos",
      "cantidadVendida": 150,
      "totalVentas": 75000000.00
    }
  ]
}
```

### 7.3 Clientes Activos

**Endpoint**: `GET /reportes/clientes-activos`  
**Autenticación**: Requerida (Admin)

**Response** (200 OK):
```json
{
  "success": true,
  "data": {
    "totalClientes": 500,
    "clientesConOrdenes": 350,
    "porcentajeActivos": 70.0,
    "promedioOrdenesPorCliente": 2.5
  }
}
```

---

## Códigos de Estado HTTP

| Código | Descripción |
|--------|-------------|
| 200 | OK - Solicitud exitosa |
| 201 | Created - Recurso creado exitosamente |
| 400 | Bad Request - Datos inválidos |
| 401 | Unauthorized - No autenticado |
| 403 | Forbidden - Sin permisos |
| 404 | Not Found - Recurso no encontrado |
| 409 | Conflict - Conflicto (ej: email duplicado) |
| 500 | Internal Server Error - Error del servidor |

---

## Formato de Errores

Todas las respuestas de error siguen este formato:

```json
{
  "success": false,
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Los datos proporcionados son inválidos",
    "details": [
      {
        "field": "email",
        "message": "El email ya está registrado"
      }
    ]
  }
}
```

---

## Rate Limiting

- **Límite**: 100 requests por minuto por IP
- **Header de respuesta**: `X-RateLimit-Remaining: 95`
- **Respuesta al exceder**: 429 Too Many Requests

---

## Versionado

La API usa versionado en la URL: `/api/v1/`

Cambios futuros se implementarán en `/api/v2/` manteniendo compatibilidad con v1.

---

## CORS

El servidor permite CORS para los siguientes orígenes:
- Frontend en producción
- Localhost para desarrollo

---

## Ejemplos de Uso con cURL

### Crear Cliente
```bash
curl -X POST http://10.241.128.141:8080/api/v1/clientes \
  -H "Content-Type: application/json" \
  -d '{
    "nombre": "Juan Pérez",
    "direccion": "Av. Corrientes 1234",
    "idCiudad": 1,
    "idPais": 1,
    "telefono": "+54 11 1234-5678",
    "email": "juan.perez@example.com",
    "password": "password123"
  }'
```

### Obtener Productos
```bash
curl -X GET "http://10.241.128.141:8080/api/v1/productos?disponibles=true&page=1&limit=10"
```

### Crear Orden (con autenticación)
```bash
curl -X POST http://10.241.128.141:8080/api/v1/ordenes \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..." \
  -d '{
    "idCliente": 1,
    "items": [
      {"idProducto": 1, "cantidad": 2}
    ]
  }'
```

---

## Próximos Pasos

Esta especificación será implementada en la **Parte 2: Middleware con Quarkus**.

El middleware se conectará a la base de datos MySQL (Parte 1) y expondrá estas APIs REST para ser consumidas por el frontend (Parte 3).