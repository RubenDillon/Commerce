# E-Commerce Middleware - Quarkus REST API

Middleware layer for the E-Commerce application built with Quarkus framework. Provides RESTful APIs for managing products, clients, orders, and related entities.

## 🏗️ Architecture

- **Framework**: Quarkus 3.8.1
- **Java Version**: OpenJDK 17
- **Database**: MySQL 8.0+ (Backend: 10.241.128.141)
- **Server**: Red Hat Enterprise Linux 9 (IP: 10.241.128.140)
- **Port**: 8080

## 📋 Prerequisites

- Red Hat Enterprise Linux 9
- OpenJDK 17
- Maven 3.8+
- MySQL database (configured and running on backend server)
- Network connectivity to backend server (10.241.128.141:3306)

## 🚀 Quick Start

### 1. Installation

Run the installation script as root:

```bash
chmod +x scripts/install-middleware.sh
sudo ./scripts/install-middleware.sh
```

This will install:
- OpenJDK 17
- Maven
- Create middleware user and directories
- Configure firewall and SELinux

### 2. Build Application

```bash
mvn clean package
```

### 3. Deploy Application

```bash
chmod +x scripts/deploy-middleware.sh
sudo ./scripts/deploy-middleware.sh
```

### 4. Verify Deployment

```bash
# Check service status
systemctl status ecommerce-middleware

# Check health
curl http://localhost:8080/health

# View logs
journalctl -u ecommerce-middleware -f
```

## 📡 API Endpoints

### Base URL
```
http://10.241.128.140:8080/api
```

### Countries (Países)
- `GET /api/paises` - Get all countries
- `GET /api/paises/{id}` - Get country by ID
- `POST /api/paises` - Create country
- `PUT /api/paises/{id}` - Update country
- `DELETE /api/paises/{id}` - Delete country
- `GET /api/paises/search?nombre={name}` - Search by name

### Cities (Ciudades)
- `GET /api/ciudades` - Get all cities
- `GET /api/ciudades/{id}` - Get city by ID
- `GET /api/ciudades/pais/{idPais}` - Get cities by country
- `POST /api/ciudades` - Create city
- `PUT /api/ciudades/{id}` - Update city
- `DELETE /api/ciudades/{id}` - Delete city

### Clients (Clientes)
- `GET /api/clientes` - Get all clients
- `GET /api/clientes/{id}` - Get client by ID
- `GET /api/clientes/email/{email}` - Get client by email
- `GET /api/clientes/pais/{idPais}` - Get clients by country
- `GET /api/clientes/ciudad/{idCiudad}` - Get clients by city
- `POST /api/clientes` - Create client
- `PUT /api/clientes/{id}` - Update client
- `DELETE /api/clientes/{id}` - Delete client

### Product Classes (Clases)
- `GET /api/clases` - Get all product classes
- `GET /api/clases/{id}` - Get class by ID
- `POST /api/clases` - Create class
- `PUT /api/clases/{id}` - Update class
- `DELETE /api/clases/{id}` - Delete class
- `GET /api/clases/search?nombre={name}` - Search by name

### Products (Productos)
- `GET /api/productos` - Get all products
- `GET /api/productos/{id}` - Get product by ID
- `GET /api/productos/sku/{sku}` - Get product by SKU
- `GET /api/productos/clase/{idTipo}` - Get products by class
- `GET /api/productos/low-stock?threshold={n}` - Get low stock products
- `GET /api/productos/search?nombre={name}` - Search by name
- `POST /api/productos` - Create product
- `PUT /api/productos/{id}` - Update product
- `PATCH /api/productos/{id}/stock?stock={n}` - Update stock
- `DELETE /api/productos/{id}` - Delete product

### Orders (Órdenes)
- `GET /api/ordenes` - Get all orders
- `GET /api/ordenes/{id}` - Get order by ID
- `GET /api/ordenes/cliente/{idCliente}` - Get orders by client
- `GET /api/ordenes/recent?days={n}` - Get recent orders
- `POST /api/ordenes` - Create order
- `DELETE /api/ordenes/{id}` - Cancel order
- `POST /api/ordenes/{id}/items` - Add item to order
- `DELETE /api/ordenes/{id}/items/{idProducto}` - Remove item
- `PATCH /api/ordenes/{id}/items/{idProducto}` - Update item quantity
- `GET /api/ordenes/{id}/total` - Get order total

## 📚 Documentation

### Swagger UI
Access interactive API documentation:
```
http://10.241.128.140:8080/swagger-ui
```

### OpenAPI Specification
```
http://10.241.128.140:8080/openapi
```

## 🔍 Monitoring

### Health Checks
```bash
# Readiness
curl http://localhost:8080/health/ready

# Liveness
curl http://localhost:8080/health/live

# Full health
curl http://localhost:8080/health
```

### Metrics
```bash
# Prometheus metrics
curl http://localhost:8080/metrics
```

## 🔧 Configuration

Configuration is managed through `src/main/resources/application.properties`:

```properties
# Database connection
quarkus.datasource.jdbc.url=jdbc:mysql://10.241.128.141:3306/ecommerce
quarkus.datasource.username=ecommerce_app
quarkus.datasource.password=EcommerceApp2024!

# HTTP settings
quarkus.http.port=8080
quarkus.http.cors=true
```

## 🛠️ Development

### Run in Development Mode
```bash
mvn quarkus:dev
```

### Run Tests
```bash
mvn test
```

### Build Native Image (Optional)
```bash
mvn package -Pnative
```

## 📦 Project Structure

```
middleware/
├── src/
│   └── main/
│       ├── java/com/ecommerce/
│       │   ├── entity/          # JPA entities
│       │   ├── resource/        # REST endpoints
│       │   ├── service/         # Business logic
│       │   ├── dto/             # Data transfer objects
│       │   ├── exception/       # Exception handling
│       │   └── health/          # Health checks
│       └── resources/
│           └── application.properties
├── scripts/
│   ├── install-middleware.sh         # Installation script
│   ├── deploy-middleware.sh          # Deployment script
│   └── ecommerce-middleware.service  # Systemd service
├── pom.xml                      # Maven configuration
└── README.md
```

## 🔐 Security

- CORS enabled for frontend integration
- Input validation on all endpoints
- Business rule validation
- Database connection pooling
- SELinux configured
- Firewall rules applied

## 🐛 Troubleshooting

### Service won't start
```bash
# Check logs
journalctl -u ecommerce-middleware -n 100

# Check Java version
java -version

# Verify database connectivity
mysql -h 10.241.128.141 -u ecommerce_app -p ecommerce
```

### Connection refused
```bash
# Check if service is running
systemctl status ecommerce-middleware

# Check firewall
firewall-cmd --list-ports

# Check if port is listening
ss -tlnp | grep 8080
```

### Database connection issues
```bash
# Test connectivity
telnet 10.241.128.141 3306

# Check credentials in application.properties
# Verify MySQL user permissions on backend
```

## 📞 Support

For issues or questions:
- Check logs: `journalctl -u ecommerce-middleware -f`
- Review configuration: `/opt/ecommerce-middleware/`
- Verify database connectivity
- Check firewall and SELinux settings

## 📄 License

Internal E-Commerce Application - Proprietary