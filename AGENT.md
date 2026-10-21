# AGENT.md — Commerce

## Descripción del proyecto
Sistema completo de comercio electrónico (E-Commerce) basado en una arquitectura desacoplada de 3 capas (Three-Tier): Backend de base de datos relacional MySQL 8.0+, Middleware REST API en Java 17 con Quarkus 3.8.x (Panache ORM, RESTEasy Reactive) y Frontend SPA en React 18 + TypeScript + Vite + Tailwind CSS. Diseñado y preparado para despliegue automatizado sobre instancias dedicadas en Red Hat Enterprise Linux 9 (RHEL 9) y monitoreo integral con Instana.

## Estructura del proyecto

```
Commerce/
├── backend/                       # Capa de Datos — MySQL 8.0+
│   ├── schema/                    # DDL: tablas, foreign keys, índices, triggers
│   ├── data/                      # DML inicial: países, ciudades, clientes, clases, productos
│   ├── procedures/                # Stored procedures (14 SPs para lógica transaccional)
│   ├── views/                     # Vistas SQL (6 vistas de analítica y reportes)
│   ├── install/                   # Scripts bash de instalación y hardening MySQL (01-04)
│   ├── backup/                    # Scripts de backup y restore automatizado
│   ├── testing/                   # Scripts SQL y bash para tests de integridad y carga
│   └── README.md                  # Documentación de la capa backend
├── middleware/                    # Capa de Negocio / API — Quarkus 3.8 + Java 17
│   ├── src/main/java/com/ecommerce/
│   │   ├── entity/                # PanacheEntityBase (Pais, Ciudad, Cliente, Clase, Producto, Orden, Item)
│   │   ├── dto/                   # Data Transfer Objects (CreateOrdenRequest, ApiResponse)
│   │   ├── resource/              # JAX-RS REST Endpoints (50+ endpoints reactivos)
│   │   ├── service/               # Servicios de lógica de negocio y validación transaccional
│   │   ├── exception/             # Manejadores globales de excepciones (GlobalExceptionHandler)
│   │   └── health/                # SmallRye Health Checks (DatabaseHealthCheck)
│   ├── src/main/resources/        # application.properties (configuración DB, CORS, OpenAPI)
│   ├── scripts/                   # Scripts de instalación y despliegue systemd en RHEL 9
│   ├── pom.xml                    # Maven POM con dependencias Quarkus, MySQL JDBC, OpenAPI
│   └── README.md                  # Documentación de la capa middleware
├── frontend/                      # Capa de Presentación — React 18 + TypeScript + Vite
│   ├── src/
│   │   ├── components/            # UI components (Button, Modal, Card, Table) y layout (Navbar, Sidebar)
│   │   ├── pages/                 # Vistas (Dashboard, Paises, Ciudades, Clientes, Clases, Productos, Cart)
│   │   ├── services/              # Clientes API Axios con React Query
│   │   ├── store/                 # Estado global con Zustand (cartStore)
│   │   ├── types/                 # Interfaces TypeScript y schemas Zod
│   │   ├── routes/                # Enrutamiento React Router v6
│   │   ├── lib/                   # Configuración Axios, constantes y utilidades
│   │   └── main.tsx / App.tsx     # Punto de entrada de la aplicación SPA
│   ├── deploy-rhel9.sh            # Script de build y despliegue automatizado con Nginx en RHEL 9
│   ├── package.json               # Dependencias NPM
│   ├── vite.config.ts             # Configuración Vite
│   ├── tailwind.config.js         # Configuración estilos Tailwind CSS
│   └── README.md                  # Documentación de la capa frontend
├── instana/                       # Configuraciones del agente Instana para cada tier
│   ├── agent-backend.yaml         # Configuración sensor MySQL y host
│   ├── agent-middleware.yaml      # Configuración sensor JVM / Quarkus OpenTelemetry / Tracing
│   ├── agent-frontend.yaml        # Configuración sensor Nginx y Website EUM
│   └── README.md                  # Guía de observabilidad con Instana
├── docs/                          # Documentación técnica exhaustiva
│   ├── api/                       # api-specification.md (OpenAPI / endpoints)
│   ├── architecture/              # Diagramas de clases, componentes y secuencia
│   ├── database/                  # schema-design.md y data-dictionary.md
│   └── deployment/                # DEPLOY.md (Guía integral de despliegue)
├── README.md                      # Resumen del proyecto y links rápidos
└── STRUCTURE.md                   # Inventario detallado de archivos
```

## Arquitectura de 3 Capas y Despliegue en RHEL 9

| Tier | Componente | Servidor / IP | Puerto / Protocolo | Servicio Systemd |
|---|---|---|---|---|
| **Frontend** | React 18 SPA + Nginx | RHEL 9 (`10.240.0.61`) | `80/HTTP` | `nginx.service` |
| **Middleware** | Quarkus 3.8 (Java 17) | RHEL 9 (`10.240.0.59`) | `8080/HTTP` | `ecommerce-middleware.service` |
| **Backend** | MySQL 8.0+ | RHEL 9 (`10.240.0.60`) | `3306/TCP` | `mysqld.service` / `mysql.service` |

### URLs de Acceso y Servicios
- **Aplicación Web (Frontend)**: `http://10.240.0.61/`
- **REST API Base**: `http://10.240.0.59:8080/api`
- **Swagger UI / OpenAPI**: `http://10.240.0.59:8080/q/swagger-ui`
- **Health Checks**: `http://10.240.0.59:8080/q/health`
- **Prometheus Metrics**: `http://10.240.0.59:8080/q/metrics`

## Cómo compilar y desplegar cada componente

### 1. Backend (MySQL)
```bash
# En el servidor Backend (10.240.0.60):
cd /opt/Commerce/backend/install
chmod +x *.sh
./01-install-mysql.sh
./02-secure-mysql.sh
./03-create-database.sh
./04-setup-complete.sh
```

### 2. Middleware (Quarkus)
```bash
# Desarrollo local:
cd Commerce/middleware
./mvnw quarkus:dev

# Compilación para producción (Uber-jar o Fast-jar):
./mvnw clean package -DskipTests

# En el servidor Middleware (10.240.0.59):
cd /opt/Commerce/middleware/scripts
chmod +x *.sh
./install-middleware.sh
./deploy-middleware.sh
```

### 3. Frontend (React)
```bash
# Desarrollo local:
cd Commerce/frontend
npm install
npm run dev

# Compilación y despliegue en RHEL 9 (10.240.0.61):
cd /opt/Commerce/frontend
chmod +x deploy-rhel9.sh
./deploy-rhel9.sh
```

## Stack Técnico

| Capa | Tecnología | Versión | Uso / Propósito |
|---|---|---|---|
| **Frontend** | React | 18.2.0 | Framework UI reactivo |
| **Frontend** | TypeScript | 5.3.x | Tipado estático y seguridad de tipos |
| **Frontend** | Vite | 5.1.x | Bundler y servidor de desarrollo ultra-rápido |
| **Frontend** | Tailwind CSS | 3.4.x | Framework utility-first para estilos UI |
| **Frontend** | Zustand | 4.5.x | Manejo de estado del carrito de compras |
| **Frontend** | React Query | 5.24.x | Caché, sincronización y mutaciones de datos REST |
| **Frontend** | Lucide React | Latest | Iconografía vectorial |
| **Middleware** | OpenJDK | 17 | Runtime Java |
| **Middleware** | Quarkus | 3.8.1 | Framework Java supersónico y subatómico |
| **Middleware** | Hibernate ORM with Panache | 3.8.1 | Capa de persistencia JPA simplificada |
| **Middleware** | RESTEasy Reactive | 3.8.1 | Endpoints REST de alto rendimiento |
| **Middleware** | SmallRye OpenAPI / Health | 3.8.1 | Documentación Swagger y health endpoints |
| **Backend** | MySQL Server | 8.0+ | RDBMS motor InnoDB transaccional |
| **OS** | Red Hat Enterprise Linux (RHEL) | 9.x | Sistema operativo host empresarial |
| **Web Server** | Nginx | Latest | Reverse proxy y servidor de estáticos SPA |

## Base de Datos (Modelo Relacional)
- **Pais**: Catálogo de países (5 países iniciales).
- **Ciudades**: Ciudades asociadas a países (50 ciudades, 10 por país).
- **Clientes**: Registro de clientes con validación de email y teléfono.
- **Clases**: Categorías de productos (20 categorías).
- **Productos**: Artículos con precio, stock, descripción e imagen.
- **Ordenes**: Encabezado de transacciones de compra.
- **Items**: Detalle de artículos por orden de compra.

Triggers y Procedimientos Almacenados:
- Reducción y control automático de stock en inserción de ítems.
- Validación de precios positivos y existencias antes de confirmar orden.
- Vistas precalculadas para dashboard y métricas financieras.

## Patrones de desarrollo y Reglas del proyecto
- **Inmutabilidad y Transacciones**: Las operaciones de creación de órdenes usan `OrdenService` con `@Transactional` en Quarkus y triggers/SP en MySQL para garantizar atomicidad y consistencia de inventario.
- **Gestión de Errores**: Todo error en el middleware se transforma mediante `GlobalExceptionHandler` en una respuesta estándar `ApiResponse<T>`.
- **CORS y Redes**: El middleware tiene CORS habilitado para aceptar peticiones desde el IP del frontend (`http://10.240.0.61`).
- **Validaciones de Entrada**: Validadas en frontend con TypeScript / Zod y en backend con Hibernate Validator / Panache.
- **Monitoreo con Instana**: Instrumentación transparente de host, JVM, Nginx y queries MySQL con correlación de trazas de extremo a extremo.
