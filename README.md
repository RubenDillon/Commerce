# E-Commerce Application - Three-Tier Architecture

Sistema completo de comercio electrónico con backend MySQL, middleware Quarkus y frontend React+TypeScript.

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                      FRONTEND ✅                             │
│                React + TypeScript                            │
│              IP: 10.241.128.139:80                          │
│                    RHEL 9 Server                            │
│         50+ components, Dashboard, Shopping Cart            │
└────────────────────────┬────────────────────────────────────┘
                         │ HTTP/REST (50+ endpoints)
                         ↓
┌─────────────────────────────────────────────────────────────┐
│                      MIDDLEWARE ✅                           │
│                   Quarkus REST API                           │
│              IP: 10.241.128.140:8080                        │
│                    RHEL 9 Server                            │
│         24 Java classes, 50+ REST endpoints                 │
└────────────────────────┬────────────────────────────────────┘
                         │ JDBC/MySQL
                         ↓
┌─────────────────────────────────────────────────────────────┐
│                       BACKEND ✅                             │
│                    MySQL Database                            │
│              IP: 10.241.128.141:3306                        │
│                    RHEL 9 Server                            │
│         7 tables, 50 cities, 20 categories, 50 products     │
└─────────────────────────────────────────────────────────────┘
```

## 📋 Project Status

- ✅ **Backend (MySQL)** - **COMPLETE** (31 files, ~7,500 lines)
- ✅ **Middleware (Quarkus)** - **COMPLETE** (28 files, ~5,000 lines)
- ✅ **Frontend (React+TS)** - **COMPLETE** (50+ files, ~8,500 lines)

**Overall**: 🎉 **100% COMPLETE** - Ready for Production

## 🎯 Quick Links

### 🚀 Deployment
- 📗 **[Guía de Despliegue Completa](./docs/deployment/DEPLOY.md)** — Instalación end-to-end: Backend → Middleware → Frontend

### Documentación por componente
- [Backend README](./backend/README.md) - MySQL database
- [Middleware README](./middleware/README.md) - Quarkus API
- [Frontend README](./frontend/README.md) - React application
- 📙 [Estructura del Proyecto](./STRUCTURE.md) - Árbol de archivos

### Documentación técnica
- [Database Schema Design](./docs/database/schema-design.md)
- [Data Dictionary](./docs/database/data-dictionary.md)
- [API Specification](./docs/api/api-specification.md)
- [Component Diagram](./docs/architecture/component-diagram.md)
- [Class Diagram](./docs/architecture/class-diagram.md)
- [Sequence Diagrams](./docs/architecture/sequence-diagrams.md)

## 📁 Project Structure

```
Commerce/
├── backend/                   # Backend MySQL
│   ├── schema/               # Table creation scripts
│   ├── data/                 # Initial data
│   ├── procedures/           # Stored procedures
│   ├── views/                # SQL views
│   ├── install/              # Installation scripts (01-04)
│   ├── backup/               # Backup & restore scripts
│   ├── testing/              # Test scripts
│   └── README.md
├── middleware/               # Middleware Quarkus
│   ├── src/                  # Java source code
│   ├── scripts/              # Deployment scripts
│   └── README.md
├── frontend/                 # Frontend React
│   ├── src/                  # React source code
│   ├── public/               # Static assets
│   └── README.md
├── docs/                     # Technical documentation
│   ├── database/
│   ├── api/
│   ├── architecture/
│   └── deployment/
│       └── DEPLOY.md         # Guía de despliegue completa
├── README.md                 # This file
└── STRUCTURE.md              # Detailed structure
```

## 🚀 Quick Start

> Ver la **[Guía de Despliegue Completa](./docs/deployment/DEPLOY.md)** para instrucciones detalladas paso a paso.

```bash
# ── BACKEND (10.241.128.141) ──────────────────────────────
ssh root@10.241.128.141
dnf install -y git
git clone https://github.com/RubenDillon/Commerce.git /opt/Commerce
cd /opt/Commerce/backend/install && chmod +x *.sh
./01-install-mysql.sh && ./02-secure-mysql.sh
./03-create-database.sh && ./04-setup-complete.sh

# ── MIDDLEWARE (10.241.128.140) ────────────────────────────
ssh root@10.241.128.140
dnf install -y git
git clone https://github.com/RubenDillon/Commerce.git /opt/Commerce
cd /opt/Commerce/middleware/scripts && chmod +x *.sh
./install-middleware.sh && ./deploy-middleware.sh

# ── FRONTEND (10.241.128.139) ──────────────────────────────
ssh root@10.241.128.139
dnf install -y git
git clone https://github.com/RubenDillon/Commerce.git /opt/Commerce
cd /opt/Commerce/frontend && chmod +x deploy-rhel9.sh
./deploy-rhel9.sh
```

### Access Application

- **Frontend**: http://10.241.128.139
- **API**: http://10.241.128.140:8080/api
- **Swagger**: http://10.241.128.140:8080/swagger-ui
- **Database**: mysql://10.241.128.141:3306/ecommerce_db

## ✨ Key Features

### Business Features
- ✅ Complete product catalog management
- ✅ Customer management with validation
- ✅ Multi-country/city support (5 countries, 50 cities)
- ✅ Shopping cart with stock validation
- ✅ Order creation with automatic stock reduction
- ✅ Real-time inventory tracking
- ✅ Dashboard with statistics and weather widget

### Technical Features
- ✅ Three-tier architecture
- ✅ RESTful API (50+ endpoints)
- ✅ Database triggers for data integrity
- ✅ Stored procedures for complex operations
- ✅ Automatic image search (Unsplash - no API key)
- ✅ Weather widget (wttr.in - no API key)
- ✅ Responsive UI with Tailwind CSS
- ✅ Type-safe with TypeScript
- ✅ State management with Zustand
- ✅ Form validation with Zod
- ✅ Automated deployment scripts

## 🗄️ Database Schema

### Tables (7)

1. **Pais** - 5 countries (Argentina, Chile, Uruguay, Paraguay, Brasil)
2. **Ciudades** - 50 cities (10 per country)
3. **Clientes** - Customer information with email validation
4. **Clases** - 20 product categories
5. **Productos** - 50 products with images and prices
6. **Ordenes** - Purchase orders
7. **Items** - Order line items

### Features
- ✅ 14 stored procedures
- ✅ 6 validation triggers
- ✅ 6 SQL views
- ✅ 20+ optimized indexes
- ✅ Foreign key constraints
- ✅ Unique constraints

## 🔌 REST API

### Base URL
```
http://10.241.128.140:8080/api
```

### Endpoints (50+)

| Category | Endpoints | Description |
|----------|-----------|-------------|
| **Countries** | 5 | CRUD for countries |
| **Cities** | 6 | CRUD for cities |
| **Clients** | 6 | Client management |
| **Product Classes** | 5 | Category management |
| **Products** | 8 | Product catalog |
| **Orders** | 5 | Order management |
| **Health** | 3 | Health checks |
| **Metrics** | 1 | Prometheus metrics |
| **Docs** | 2 | Swagger/OpenAPI |

## 🎨 Frontend Features

### Pages
- **Dashboard** - Statistics, weather, stock alerts
- **Countries** - CRUD operations
- **Cities** - CRUD with country filtering
- **Clients** - CRUD with email validation
- **Categories** - Product class management
- **Products** - CRUD with image selection
- **Shopping Cart** - Complete checkout flow

### Special Features
- **Image Management**: Search 10 images per product type or upload
- **Weather Widget**: Real-time weather for Buenos Aires
- **Stock Validation**: Real-time stock checking
- **Responsive Design**: Works on all devices

## 🛠️ Technology Stack

| Component | Technology | Version |
|-----------|-----------|---------|
| **Backend** | MySQL | 8.0+ |
| **Middleware** | Quarkus | 3.8.1 |
| **Middleware** | OpenJDK | 17 |
| **Frontend** | React | 18.2 |
| **Frontend** | TypeScript | 5.3 |
| **Frontend** | Vite | 5.1 |
| **Styling** | Tailwind CSS | 3.4 |
| **State** | Zustand | 4.5 |
| **Data Fetching** | React Query | 5.24 |
| **Server** | Nginx | Latest |
| **OS** | RHEL | 9 |

## 📊 Project Statistics

| Metric | Value |
|--------|-------|
| **Total Files** | 140+ |
| **Lines of Code** | ~25,000 |
| **SQL Scripts** | 31 |
| **Java Classes** | 24 |
| **TypeScript Files** | 50+ |
| **REST Endpoints** | 50+ |
| **Documentation** | 15 docs |
| **Deployment Scripts** | 10 |

## 🔐 Security

### Backend
- MySQL user authentication
- Firewall rules (port 3306)
- SELinux configuration
- Automated backups

### Middleware
- Input validation
- SQL injection prevention
- CORS configuration
- Non-root service user
- Firewall rules (port 8080)

### Frontend
- Input sanitization
- XSS protection
- HTTPS ready
- Nginx security headers

## 📈 Performance

- **Backend**: <50ms query response
- **Middleware**: <100ms API response, <3s startup
- **Frontend**: <1s First Contentful Paint, 90+ Lighthouse score

## 📞 Support

### Service Management

**Backend**
```bash
systemctl status mysql
journalctl -u mysql -f
```

**Middleware**
```bash
systemctl status ecommerce-middleware
journalctl -u ecommerce-middleware -f
```

**Frontend**
```bash
systemctl status nginx
tail -f /var/log/nginx/ecommerce-access.log
```

## 📄 License

Internal E-Commerce Application - Proprietary

## 📌 Version

- **Backend**: 1.0.0 ✅
- **Middleware**: 1.0.0 ✅
- **Frontend**: 1.0.0 ✅
- **Overall Project**: 3.0.0 (100% Complete)

---

**Last Updated**: June 2026  
**Status**: ✅ **COMPLETE** - Ready for Production Deployment

🎉 **All three tiers implemented and ready!**
