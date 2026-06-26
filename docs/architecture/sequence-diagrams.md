# Diagramas de Secuencia - Sistema E-Commerce

## Operaciones Principales del Sistema

---

## 1. Registro de Nuevo Cliente

```mermaid
sequenceDiagram
    actor Usuario
    participant Frontend
    participant API as Middleware API
    participant Validation as Validación
    participant DB as MySQL Database
    participant Trigger as Triggers

    Usuario->>Frontend: Completa formulario registro
    Frontend->>Frontend: Validación cliente (email, formato)
    Frontend->>API: POST /api/clientes
    Note over API: {nombre, direccion, idCiudad, idPais, telefono, email}
    
    API->>Validation: Validar datos
    Validation->>Validation: Verificar formato email
    Validation->>Validation: Verificar campos requeridos
    
    API->>DB: BEGIN TRANSACTION
    API->>DB: SELECT * FROM Ciudades WHERE IdCiudad=? AND IdPais=?
    DB-->>API: Resultado validación
    
    alt Ciudad no pertenece al País
        API-->>Frontend: Error 400: Ciudad no válida para el país
        Frontend-->>Usuario: Mensaje de error
    else Ciudad válida
        API->>DB: INSERT INTO Clientes (...)
        DB->>Trigger: BEFORE INSERT trigger
        Trigger->>Trigger: trg_validate_cliente_ciudad_pais
        Trigger-->>DB: Validación OK
        DB-->>API: IdCliente generado
        API->>DB: COMMIT
        API-->>Frontend: 201 Created {idCliente, datos}
        Frontend-->>Usuario: Registro exitoso
    end
```

---

## 2. Consulta de Catálogo de Productos

```mermaid
sequenceDiagram
    actor Usuario
    participant Frontend
    participant API as Middleware API
    participant Cache as Cache Layer
    participant DB as MySQL Database
    participant View as Vista SQL

    Usuario->>Frontend: Navega a catálogo
    Frontend->>API: GET /api/productos?categoria=1&disponibles=true
    
    API->>Cache: Verificar cache
    
    alt Datos en cache
        Cache-->>API: Productos cacheados
    else Cache miss
        API->>DB: SELECT * FROM v_productos_disponibles WHERE IdTipo=?
        DB->>View: Ejecutar vista
        View->>View: JOIN Productos, Clases
        View->>View: WHERE Stock > 0
        View-->>DB: Resultados
        DB-->>API: Lista de productos
        API->>Cache: Guardar en cache (5 min)
    end
    
    API->>API: Formatear respuesta JSON
    API-->>Frontend: 200 OK {productos[]}
    Frontend->>Frontend: Renderizar productos
    Frontend-->>Usuario: Muestra catálogo
```

---

## 3. Creación de Orden de Compra

```mermaid
sequenceDiagram
    actor Usuario
    participant Frontend
    participant API as Middleware API
    participant Validation as Validación
    participant DB as MySQL Database
    participant SP as Stored Procedures
    participant Trigger as Triggers

    Usuario->>Frontend: Confirma carrito de compra
    Frontend->>Frontend: Validar carrito no vacío
    Frontend->>API: POST /api/ordenes
    Note over API: {idCliente, items: [{idProducto, cantidad}]}
    
    API->>Validation: Validar estructura datos
    API->>DB: BEGIN TRANSACTION
    
    API->>DB: SELECT IdCliente FROM Clientes WHERE IdCliente=?
    DB-->>API: Cliente existe
    
    alt Cliente no existe
        API->>DB: ROLLBACK
        API-->>Frontend: Error 404: Cliente no encontrado
        Frontend-->>Usuario: Error
    else Cliente válido
        API->>SP: CALL sp_crear_orden(idCliente)
        SP->>DB: INSERT INTO Ordenes (IdCliente, Fecha)
        DB-->>SP: IdOrden generado
        SP-->>API: IdOrden
        
        loop Para cada item en el carrito
            API->>SP: CALL sp_agregar_item(idOrden, idProducto, cantidad)
            SP->>DB: SELECT Stock, Valor_venta FROM Productos WHERE IdProducto=?
            DB-->>SP: Stock actual y precio
            
            alt Stock insuficiente
                SP-->>API: Error: Stock insuficiente
                API->>DB: ROLLBACK
                API-->>Frontend: Error 409: Stock insuficiente para producto X
                Frontend-->>Usuario: Mensaje de error
            else Stock suficiente
                SP->>DB: INSERT INTO Items (IdOrden, IdProducto, Cantidad, PrecioVenta)
                DB->>Trigger: AFTER INSERT trigger
                Trigger->>DB: UPDATE Productos SET Stock = Stock - cantidad
                DB-->>Trigger: Stock actualizado
                Trigger-->>DB: OK
                DB-->>SP: Item creado
                SP-->>API: Item agregado
            end
        end
        
        API->>DB: COMMIT
        API->>DB: SELECT * FROM v_ordenes_completas WHERE IdOrden=?
        DB-->>API: Orden completa con items
        API-->>Frontend: 201 Created {orden, items[], total}
        Frontend-->>Usuario: Orden confirmada
    end
```

---

## 4. Actualización de Stock de Producto

```mermaid
sequenceDiagram
    actor Admin
    participant Frontend
    participant API as Middleware API
    participant Auth as Autenticación
    participant DB as MySQL Database
    participant Trigger as Triggers

    Admin->>Frontend: Accede a gestión de inventario
    Frontend->>API: PUT /api/productos/{id}/stock
    Note over API: Authorization: Bearer {token}
    Note over API: {nuevoStock: 100}
    
    API->>Auth: Validar token JWT
    Auth->>Auth: Verificar rol Admin
    
    alt Token inválido o sin permisos
        Auth-->>API: No autorizado
        API-->>Frontend: 401 Unauthorized
        Frontend-->>Admin: Error de autenticación
    else Autorizado
        Auth-->>API: Usuario autorizado
        
        API->>DB: BEGIN TRANSACTION
        API->>DB: SELECT * FROM Productos WHERE IdProducto=?
        DB-->>API: Producto actual
        
        alt Producto no existe
            API->>DB: ROLLBACK
            API-->>Frontend: Error 404: Producto no encontrado
            Frontend-->>Admin: Error
        else Producto existe
            API->>DB: UPDATE Productos SET Stock=? WHERE IdProducto=?
            DB->>Trigger: BEFORE UPDATE trigger
            Trigger->>Trigger: Validar Stock >= 0
            
            alt Stock negativo
                Trigger-->>DB: Error: Stock no puede ser negativo
                DB-->>API: Error de validación
                API->>DB: ROLLBACK
                API-->>Frontend: Error 400: Stock inválido
                Frontend-->>Admin: Error de validación
            else Stock válido
                Trigger-->>DB: Validación OK
                DB-->>API: Stock actualizado
                API->>DB: COMMIT
                API->>DB: SELECT * FROM Productos WHERE IdProducto=?
                DB-->>API: Producto actualizado
                API-->>Frontend: 200 OK {producto}
                Frontend-->>Admin: Stock actualizado exitosamente
            end
        end
    end
```

---

## 5. Consulta de Órdenes de un Cliente

```mermaid
sequenceDiagram
    actor Cliente
    participant Frontend
    participant API as Middleware API
    participant Auth as Autenticación
    participant DB as MySQL Database
    participant View as Vista SQL

    Cliente->>Frontend: Accede a "Mis Órdenes"
    Frontend->>API: GET /api/clientes/{id}/ordenes
    Note over API: Authorization: Bearer {token}
    
    API->>Auth: Validar token JWT
    Auth->>Auth: Extraer idCliente del token
    Auth->>Auth: Verificar idCliente coincide con URL
    
    alt No autorizado
        Auth-->>API: Error de autorización
        API-->>Frontend: 403 Forbidden
        Frontend-->>Cliente: Acceso denegado
    else Autorizado
        Auth-->>API: Cliente autorizado
        
        API->>DB: SELECT * FROM v_ordenes_completas WHERE IdCliente=? ORDER BY Fecha DESC
        DB->>View: Ejecutar vista
        View->>View: JOIN Ordenes, Items, Productos
        View->>View: GROUP BY IdOrden
        View->>View: Calcular totales
        View-->>DB: Resultados
        DB-->>API: Lista de órdenes con detalles
        
        API->>API: Formatear respuesta
        API-->>Frontend: 200 OK {ordenes[]}
        Frontend->>Frontend: Renderizar historial
        Frontend-->>Cliente: Muestra órdenes
    end
```

---

## 6. Búsqueda de Productos por Categoría

```mermaid
sequenceDiagram
    actor Usuario
    participant Frontend
    participant API as Middleware API
    participant DB as MySQL Database

    Usuario->>Frontend: Selecciona categoría "Electrónicos"
    Frontend->>API: GET /api/productos?categoria=Electrónicos&page=1&limit=20
    
    API->>DB: SELECT IdTipo FROM Clases WHERE Nombre=?
    DB-->>API: IdTipo=1
    
    API->>DB: SELECT COUNT(*) FROM Productos WHERE IdTipo=?
    DB-->>API: Total: 15 productos
    
    API->>DB: SELECT * FROM Productos WHERE IdTipo=? LIMIT 20 OFFSET 0
    DB-->>API: Productos (página 1)
    
    API->>API: Calcular paginación
    Note over API: totalPages = ceil(15/20) = 1
    
    API-->>Frontend: 200 OK {productos[], pagination: {page:1, total:15, pages:1}}
    Frontend->>Frontend: Renderizar productos
    Frontend-->>Usuario: Muestra productos de electrónicos
```

---

## 7. Validación de Ciudad-País al Crear Cliente

```mermaid
sequenceDiagram
    participant API as Middleware API
    participant DB as MySQL Database
    participant Trigger as Trigger

    API->>DB: BEGIN TRANSACTION
    API->>DB: INSERT INTO Clientes (Nombre, IdCiudad=5, IdPais=1, ...)
    
    DB->>Trigger: BEFORE INSERT
    Trigger->>Trigger: Activar trg_validate_cliente_ciudad_pais
    
    Trigger->>DB: SELECT IdPais FROM Ciudades WHERE IdCiudad=5
    DB-->>Trigger: IdPais=2 (Chile)
    
    Trigger->>Trigger: Comparar IdPais de Ciudad (2) vs IdPais del Cliente (1)
    
    alt IdPais no coincide
        Trigger-->>DB: SIGNAL SQLSTATE '45000' 'Ciudad no pertenece al país'
        DB-->>API: Error 1644: Ciudad no pertenece al país
        API->>DB: ROLLBACK
        API-->>Frontend: Error 400: Validación fallida
    else IdPais coincide
        Trigger-->>DB: Validación OK
        DB->>DB: Ejecutar INSERT
        DB-->>API: Cliente creado
        API->>DB: COMMIT
        API-->>Frontend: 201 Created
    end
```

---

## 8. Proceso de Backup Automático

```mermaid
sequenceDiagram
    participant Cron as Cron Job
    participant Script as Backup Script
    participant MySQL as MySQL Server
    participant FS as File System
    participant Log as Log System

    Cron->>Script: Ejecutar a las 02:00 AM
    Script->>Log: Iniciar backup
    
    Script->>MySQL: mysqldump ecommerce_db
    MySQL->>MySQL: Bloquear tablas (lectura)
    MySQL->>MySQL: Exportar datos
    MySQL-->>Script: Dump SQL completo
    MySQL->>MySQL: Desbloquear tablas
    
    Script->>Script: Comprimir dump (gzip)
    Script->>FS: Guardar en /var/backups/mysql/
    Note over FS: ecommerce_db_2026-06-25_02-00.sql.gz
    
    Script->>Script: Verificar integridad (checksum)
    Script->>FS: Guardar checksum
    
    Script->>Script: Limpiar backups antiguos (>30 días)
    Script->>FS: Eliminar archivos antiguos
    
    Script->>Log: Backup completado exitosamente
    Script-->>Cron: Exit 0 (éxito)
```

---

## 9. Recuperación ante Fallo de Stock

```mermaid
sequenceDiagram
    participant API as Middleware API
    participant DB as MySQL Database
    participant Trigger as Trigger

    API->>DB: BEGIN TRANSACTION
    API->>DB: INSERT INTO Items (IdOrden=1, IdProducto=10, Cantidad=5, PrecioVenta=1000)
    
    DB->>Trigger: BEFORE INSERT
    Trigger->>Trigger: Activar trg_validate_stock
    
    Trigger->>DB: SELECT Stock FROM Productos WHERE IdProducto=10
    DB-->>Trigger: Stock actual = 3
    
    Trigger->>Trigger: Comparar Stock (3) vs Cantidad solicitada (5)
    
    alt Stock insuficiente
        Trigger-->>DB: SIGNAL SQLSTATE '45000' 'Stock insuficiente'
        DB-->>API: Error 1644: Stock insuficiente
        API->>DB: ROLLBACK
        Note over API: Toda la transacción se revierte
        API-->>Frontend: Error 409: Stock insuficiente
        Frontend-->>Usuario: "Lo sentimos, solo quedan 3 unidades"
    else Stock suficiente
        Trigger-->>DB: Validación OK
        DB->>DB: INSERT Item
        DB->>Trigger: AFTER INSERT
        Trigger->>DB: UPDATE Productos SET Stock = Stock - 5
        DB-->>Trigger: Stock actualizado
        API->>DB: COMMIT
        API-->>Frontend: 201 Created
    end
```

---

## 10. Consulta de Reporte de Ventas

```mermaid
sequenceDiagram
    actor Admin
    participant Frontend
    participant API as Middleware API
    participant DB as MySQL Database
    participant View as Vista Agregada

    Admin->>Frontend: Solicita reporte de ventas
    Frontend->>API: GET /api/reportes/ventas?desde=2026-06-01&hasta=2026-06-30
    
    API->>DB: SELECT * FROM v_ventas_por_categoria WHERE Fecha BETWEEN ? AND ?
    
    DB->>View: Ejecutar vista
    View->>View: JOIN Ordenes, Items, Productos, Clases
    View->>View: GROUP BY Clases.Nombre
    View->>View: SUM(Items.Cantidad * Items.PrecioVenta) AS Total
    View->>View: COUNT(DISTINCT Ordenes.IdOrden) AS NumOrdenes
    View-->>DB: Resultados agregados
    
    DB-->>API: Datos de ventas por categoría
    
    API->>API: Calcular porcentajes
    API->>API: Ordenar por total descendente
    API->>API: Formatear para gráficos
    
    API-->>Frontend: 200 OK {ventas[], totales, graficos}
    Frontend->>Frontend: Generar gráficos
    Frontend-->>Admin: Muestra dashboard de ventas
```

---

## Consideraciones de Implementación

### Manejo de Errores

Todos los diagramas incluyen manejo de errores con:
- Validaciones en múltiples capas
- Rollback de transacciones en caso de error
- Mensajes de error descriptivos
- Códigos HTTP apropiados

### Transacciones

Las operaciones críticas usan transacciones:
- BEGIN TRANSACTION al inicio
- COMMIT si todo es exitoso
- ROLLBACK si hay errores

### Seguridad

- Autenticación con JWT
- Validación de permisos
- Sanitización de inputs
- Prevención de SQL injection (prepared statements)

### Performance

- Uso de vistas para consultas complejas
- Cache para datos frecuentes
- Índices en campos de búsqueda
- Paginación de resultados

---

## Tiempos Estimados de Respuesta

| Operación | Tiempo Esperado | Notas |
|-----------|-----------------|-------|
| Consulta productos | < 100ms | Con cache |
| Crear cliente | < 200ms | Con validaciones |
| Crear orden | < 500ms | Múltiples inserts |
| Actualizar stock | < 150ms | Single update |
| Consulta órdenes | < 300ms | Con joins |
| Búsqueda productos | < 200ms | Con índices |
| Backup completo | 5-10 min | Depende del tamaño |
| Reporte ventas | < 1s | Con vistas agregadas |

---

## Próximos Pasos

1. Implementar estos flujos en el middleware Quarkus (Parte 2)
2. Crear tests de integración para cada secuencia
3. Documentar APIs REST correspondientes
4. Implementar monitoreo de tiempos de respuesta