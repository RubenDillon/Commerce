# 📁 Estructura del Proyecto E-Commerce

## Organización de Directorios

```
Commerce/
│
├── backend/                          # Backend MySQL
│   ├── schema/                       # Scripts de creación de BD
│   │   ├── 01-create-tables.sql
│   │   ├── 02-create-constraints.sql
│   │   ├── 03-create-indexes.sql
│   │   └── 04-create-triggers.sql
│   ├── data/                         # Datos iniciales
│   │   ├── 01-insert-paises.sql
│   │   ├── 02-insert-ciudades.sql
│   │   ├── 03-insert-clases.sql
│   │   └── 04-insert-productos.sql
│   ├── procedures/                   # Stored procedures
│   │   ├── sp-clientes.sql
│   │   ├── sp-productos.sql
│   │   └── sp-ordenes.sql
│   ├── views/                        # Vistas SQL
│   │   └── create-views.sql
│   ├── install/                      # Scripts de instalación
│   │   ├── 01-install-mysql.sh
│   │   ├── 02-secure-mysql.sh
│   │   ├── 03-create-database.sh
│   │   └── 04-setup-complete.sh
│   ├── backup/                       # Scripts y directorio de backups
│   │   ├── backup-database.sh
│   │   ├── restore-database.sh
│   │   └── setup-backup.sh
│   ├── testing/                      # Scripts de testing
│   │   └── test-database.sql
│   └── README.md
│
├── middleware/                       # Middleware Quarkus
│   ├── src/
│   │   └── main/
│   │       ├── java/com/ecommerce/
│   │       │   ├── entity/          # 7 entidades JPA
│   │       │   ├── resource/        # 6 controladores REST
│   │       │   ├── service/         # Servicios de negocio
│   │       │   ├── dto/             # Data Transfer Objects
│   │       │   ├── exception/       # Manejo de errores
│   │       │   └── health/          # Health checks
│   │       └── resources/
│   │           └── application.properties
│   ├── scripts/                      # Scripts de deployment
│   │   ├── install-middleware.sh
│   │   ├── deploy-middleware.sh
│   │   └── ecommerce-middleware.service
│   ├── pom.xml                       # Maven configuration
│   └── README.md
│
├── frontend/                         # Frontend React
│   ├── src/
│   │   ├── components/
│   │   │   ├── ui/                  # 7 componentes UI
│   │   │   ├── layout/              # 3 componentes layout
│   │   │   └── shared/              # 4 componentes compartidos
│   │   ├── pages/                   # 7 páginas
│   │   │   ├── Dashboard/
│   │   │   ├── Paises/
│   │   │   ├── Ciudades/
│   │   │   ├── Clientes/
│   │   │   ├── Clases/
│   │   │   ├── Productos/
│   │   │   └── Cart/
│   │   ├── services/                # 8 servicios API
│   │   ├── store/                   # Zustand store
│   │   ├── types/                   # TypeScript types
│   │   ├── lib/                     # Utilidades
│   │   ├── routes/                  # Configuración routing
│   │   ├── App.tsx
│   │   ├── main.tsx
│   │   └── index.css
│   ├── public/                       # Assets estáticos
│   ├── deploy-rhel9.sh              # Script de deployment
│   ├── package.json
│   ├── vite.config.ts
│   ├── tsconfig.json
│   ├── tailwind.config.js
│   ├── index.html
│   └── README.md
│
├── docs/                             # Documentación
│   ├── database/
│   │   ├── schema-design.md
│   │   └── data-dictionary.md
│   ├── api/
│   │   └── api-specification.md
│   ├── architecture/
│   │   ├── component-diagram.md
│   │   ├── class-diagram.md
│   │   └── sequence-diagrams.md
│   └── deployment/
│       └── DEPLOY.md
│
├── README.md                         # Documentación principal
└── STRUCTURE.md                      # Este archivo
```

## 📊 Resumen por Componente

### Backend (MySQL)
- **Ubicación**: `backend/`
- **Servidor**: 10.241.128.141:3306
- **Archivos**: 31 scripts SQL
- **Líneas**: ~7,500

### Middleware (Quarkus)
- **Ubicación**: `middleware/`
- **Servidor**: 10.241.128.140:8080
- **Archivos**: 24 clases Java
- **Líneas**: ~5,000

### Frontend (React)
- **Ubicación**: `frontend/`
- **Servidor**: 10.241.128.139:80
- **Archivos**: 50+ archivos TS/TSX
- **Líneas**: ~8,500

### Documentación
- **Ubicación**: `docs/` + archivos raíz
- **Archivos**: 15 documentos
- **Líneas**: ~4,000

## 🚀 Scripts de Deployment

Cada componente tiene su script de instalación:

1. **Backend**: `backend/install/04-setup-complete.sh`
2. **Middleware**: `middleware/scripts/install-middleware.sh`
3. **Frontend**: `frontend/deploy-rhel9.sh`

## 📝 Documentación Principal

- **README.md** - Visión general del proyecto
- **docs/deployment/DEPLOY.md** - Guía de despliegue completa (backend → middleware → frontend)
- **backend/README.md** - Documentación del backend
- **middleware/README.md** - Documentación del middleware
- **frontend/README.md** - Documentación del frontend

---

**Última actualización**: Junio 2026  
**Estado**: ✅ Proyecto completo y organizado
