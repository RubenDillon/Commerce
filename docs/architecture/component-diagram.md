# Diagrama de Componentes - Sistema E-Commerce

## Arquitectura de 3 Capas

```mermaid
graph TB
    subgraph "Capa de Presentación - Frontend"
        WEB[Aplicación Web]
        BROWSER[Navegador Web]
    end

    subgraph "Capa de Lógica de Negocio - Middleware"
        QUARKUS[Quarkus Framework]
        REST[APIs REST]
        AUTH[Autenticación/Autorización]
        BUSINESS[Lógica de Negocio]
        VALIDATION[Validación de Datos]
    end

    subgraph "Capa de Datos - Backend"
        MYSQL[(MySQL Database)]
        TABLES[Tablas]
        PROCEDURES[Stored Procedures]
        TRIGGERS[Triggers]
        VIEWS[Vistas]
    end

    subgraph "Infraestructura"
        RHEL9[Red Hat Enterprise Linux 9]
        FIREWALL[Firewall]
        BACKUP[Sistema de Backup]
    end

    BROWSER --> WEB
    WEB --> REST
    REST --> QUARKUS
    QUARKUS --> AUTH
    QUARKUS --> BUSINESS
    QUARKUS --> VALIDATION
    BUSINESS --> MYSQL
    MYSQL --> TABLES
    MYSQL --> PROCEDURES
    MYSQL --> TRIGGERS
    MYSQL --> VIEWS
    RHEL9 --> MYSQL
    FIREWALL --> RHEL9
    BACKUP --> MYSQL

    style MYSQL fill:#f9f,stroke:#333,stroke-width:4px
    style QUARKUS fill:#bbf,stroke:#333,stroke-width:4px
    style WEB fill:#bfb,stroke:#333,stroke-width:4px
```

---

## Componentes del Sistema

### 1. Capa de Presentación (Frontend - Parte 3)

#### Aplicación Web
- **Tecnología**: Por definir en Parte 3
- **Responsabilidades**:
  - Interfaz de usuario
  - Experiencia de usuario (UX)
  - Validación de formularios del lado del cliente
  - Comunicación con APIs REST

#### Navegador Web
- **Soporte**: Navegadores modernos (Chrome, Firefox, Safari, Edge)
- **Características**:
  - HTML5
  - CSS3
  - JavaScript ES6+

---

### 2. Capa de Lógica de Negocio (Middleware - Parte 2)

#### Quarkus Framework
- **Versión**: Última estable desde repositorios Red Hat
- **Características**:
  - Framework Java nativo
  - Optimizado para contenedores
  - Bajo consumo de memoria
  - Inicio rápido

#### APIs REST
- **Endpoints**:
  - `/api/clientes` - Gestión de clientes
  - `/api/productos` - Catálogo de productos
  - `/api/ordenes` - Gestión de órdenes
  - `/api/paises` - Consulta de países
  - `/api/ciudades` - Consulta de ciudades
  - `/api/clases` - Categorías de productos

#### Autenticación/Autorización
- **Mecanismo**: JWT (JSON Web Tokens)
- **Roles**:
  - Admin: Acceso completo
  - Usuario: Operaciones de compra
  - Guest: Solo lectura de productos

#### Lógica de Negocio
- **Funciones**:
  - Validación de reglas de negocio
  - Cálculo de totales
  - Gestión de stock
  - Procesamiento de órdenes

#### Validación de Datos
- **Validaciones**:
  - Formato de datos
  - Rangos de valores
  - Integridad referencial
  - Reglas de negocio

---

### 3. Capa de Datos (Backend - Parte 1 - ACTUAL)

#### MySQL Database
- **Versión**: 8.0+ (última estable)
- **Servidor**: 10.241.128.141
- **Puerto**: 3306
- **Base de Datos**: ecommerce_db
- **Características**:
  - Motor InnoDB
  - Transacciones ACID
  - Integridad referencial
  - Índices optimizados

#### Tablas
- **Tablas Principales**:
  - `Pais` (5 registros)
  - `Ciudades` (50 registros)
  - `Clientes` (datos de usuarios)
  - `Clases` (20 categorías)
  - `Productos` (50 productos)
  - `Ordenes` (órdenes de compra)
  - `Items` (detalle de órdenes)

#### Stored Procedures
- **Procedimientos**:
  - `sp_crear_cliente` - Crear nuevo cliente
  - `sp_actualizar_cliente` - Actualizar datos de cliente
  - `sp_crear_orden` - Crear nueva orden
  - `sp_agregar_item` - Agregar producto a orden
  - `sp_actualizar_stock` - Actualizar inventario
  - `sp_obtener_productos_disponibles` - Productos con stock

#### Triggers
- **Triggers de Validación**:
  - `trg_validate_cliente_ciudad_pais` - Validar ciudad pertenece a país
  - `trg_validate_stock` - Verificar stock disponible
  - `trg_update_stock` - Actualizar stock automáticamente
  - `trg_validate_precios` - Validar precios coherentes

#### Vistas
- **Vistas de Consulta**:
  - `v_productos_disponibles` - Productos con stock > 0
  - `v_ordenes_completas` - Órdenes con detalles
  - `v_clientes_activos` - Clientes con órdenes
  - `v_ventas_por_categoria` - Reportes de ventas

---

### 4. Infraestructura

#### Red Hat Enterprise Linux 9
- **Servidor**: 10.241.128.141
- **Características**:
  - Sistema operativo empresarial
  - Soporte oficial Red Hat
  - Actualizaciones de seguridad
  - Alta disponibilidad

#### Firewall
- **Configuración**:
  - Puerto 3306: MySQL (solo desde middleware)
  - Puerto 8080: Quarkus APIs (desde frontend)
  - Puerto 443: HTTPS (acceso público)
- **Reglas**:
  - Denegar todo por defecto
  - Permitir solo tráfico necesario
  - Logging de accesos

#### Sistema de Backup
- **Estrategia**:
  - Backup completo diario
  - Backup incremental cada 6 horas
  - Retención de 30 días
  - Almacenamiento en ubicación segura

---

## Flujo de Datos

### Flujo de Lectura (Consulta de Productos)

```mermaid
sequenceDiagram
    participant U as Usuario
    participant F as Frontend
    participant M as Middleware
    participant D as Database

    U->>F: Solicita catálogo
    F->>M: GET /api/productos
    M->>D: SELECT * FROM v_productos_disponibles
    D-->>M: Resultados
    M-->>F: JSON con productos
    F-->>U: Muestra productos
```

### Flujo de Escritura (Crear Orden)

```mermaid
sequenceDiagram
    participant U as Usuario
    participant F as Frontend
    participant M as Middleware
    participant D as Database

    U->>F: Confirma compra
    F->>M: POST /api/ordenes
    M->>M: Valida datos
    M->>D: BEGIN TRANSACTION
    M->>D: CALL sp_crear_orden()
    M->>D: CALL sp_agregar_item()
    D->>D: Trigger actualiza stock
    M->>D: COMMIT
    D-->>M: IdOrden
    M-->>F: Confirmación
    F-->>U: Orden creada
```

---

## Comunicación entre Capas

### Frontend ↔ Middleware
- **Protocolo**: HTTPS
- **Formato**: JSON
- **Autenticación**: JWT Bearer Token
- **Métodos HTTP**:
  - GET: Consultas
  - POST: Creación
  - PUT: Actualización
  - DELETE: Eliminación

### Middleware ↔ Backend
- **Protocolo**: MySQL Protocol (TCP/IP)
- **Puerto**: 3306
- **Autenticación**: Usuario/Contraseña
- **Pool de Conexiones**: 10-50 conexiones
- **Timeout**: 30 segundos

---

## Seguridad por Capa

### Frontend
- Validación de entrada del usuario
- Sanitización de datos
- HTTPS obligatorio
- Tokens de sesión

### Middleware
- Validación de JWT
- Rate limiting
- Validación de datos de negocio
- Logging de operaciones

### Backend
- Usuarios con privilegios mínimos
- Stored procedures para operaciones críticas
- Triggers para validaciones
- Backup automático

---

## Escalabilidad

### Horizontal
- **Frontend**: Múltiples instancias detrás de load balancer
- **Middleware**: Cluster de Quarkus
- **Backend**: Replicación MySQL (Master-Slave)

### Vertical
- **Frontend**: Optimización de assets
- **Middleware**: Aumento de memoria JVM
- **Backend**: Optimización de queries e índices

---

## Monitoreo

### Métricas Clave
- **Frontend**: Tiempo de carga, errores JavaScript
- **Middleware**: Latencia de APIs, tasa de errores
- **Backend**: Queries lentas, uso de conexiones

### Herramientas
- **Logs**: Centralización en servidor de logs
- **Métricas**: Prometheus + Grafana
- **Alertas**: Notificaciones automáticas

---

## Alta Disponibilidad

### Estrategias
1. **Base de Datos**: Replicación Master-Slave
2. **Middleware**: Múltiples instancias
3. **Frontend**: CDN para assets estáticos
4. **Backup**: Automático y verificado

### Recuperación ante Desastres
- **RTO** (Recovery Time Objective): 4 horas
- **RPO** (Recovery Point Objective): 6 horas
- **Procedimientos**: Documentados y probados

---

## Tecnologías por Componente

| Componente | Tecnología | Versión | Fuente |
|------------|-----------|---------|--------|
| Sistema Operativo | RHEL | 9 | Red Hat Official |
| Base de Datos | MySQL | 8.0+ | Red Hat Repos |
| Middleware | Quarkus | Latest | Red Hat Repos |
| Frontend | TBD | TBD | Parte 3 |
| Backup | mysqldump | 8.0+ | Incluido con MySQL |

---

## Próximos Pasos

1. **Parte 1 (Actual)**: Completar backend MySQL
2. **Parte 2**: Implementar middleware Quarkus
3. **Parte 3**: Desarrollar frontend web
4. **Integración**: Conectar las 3 capas
5. **Testing**: Pruebas end-to-end
6. **Deployment**: Despliegue en producción