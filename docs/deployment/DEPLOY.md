# Guía de Despliegue — E-Commerce Three-Tier

Guía única y ordenada para instalar la aplicación completa desde cero.
Repo: **https://github.com/RubenDillon/Commerce**

---

## Arquitectura

```
Frontend (React+TS)      Middleware (Quarkus)      Backend (MySQL)
10.241.128.139:80   ←→  10.241.128.140:8080   ←→  10.241.128.141:3306
RHEL 9 + Instana         RHEL 9 + Instana           RHEL 9 + Instana
```

**Orden de instalación obligatorio**: Backend → Middleware → Frontend

---

## Prerrequisito: Agent Key de Instana

Antes de ejecutar cualquier script de instalación, obtené tu **Agent Key** de la consola Instana:

> **Instana UI** → Settings → Agents → Install Agent → copiar el campo `Agent Key`

Exportala como variable de entorno en cada VM antes de correr el script correspondiente:

```bash
export INSTANA_AGENT_KEY="tu-agent-key-aquí"
export INSTANA_BACKEND_HOST="ingress-red-saas.instana.io"   # SaaS, o tu endpoint on-prem
export INSTANA_BACKEND_PORT="443"
```

Si no exportás `INSTANA_AGENT_KEY`, los scripts igualmente instalarán la aplicación pero saltearán
la instalación del agente Instana mostrando una advertencia.

---

## Requisitos previos (todas las máquinas)

- Red Hat Enterprise Linux 9
- Acceso root
- Conectividad de red entre las tres VMs
- Acceso a repositorios oficiales de Red Hat (`dnf update` funciona)

---

## Parte 1 — Backend (MySQL)

**Servidor**: `10.241.128.141`

### 1.1 Clonar el repositorio

```bash
ssh root@10.241.128.141
dnf install -y git
git clone https://github.com/RubenDillon/Commerce.git /opt/Commerce
cd /opt/Commerce/backend/install
chmod +x *.sh
```

### 1.2 Instalar MySQL

```bash
./01-install-mysql.sh
```

Qué hace:
- Habilita el módulo `mysql:8.0` en DNF
- Instala `mysql-server`
- Inicia y habilita el servicio `mysqld`
- Crea directorios de logs y backups

### 1.3 Configurar seguridad

```bash
./02-secure-mysql.sh
```

Qué hace:
- Establece contraseña de root
- Elimina usuarios anónimos y base de datos de prueba
- Aplica configuración de performance (`/etc/my.cnf.d/ecommerce.cnf`)
- Configura firewall (puerto 3306) y SELinux

### 1.4 Crear base de datos y usuarios

```bash
./03-create-database.sh
```

Qué hace:
- Crea la base de datos `ecommerce_db` (charset utf8mb4)
- Crea tres usuarios:
  - `ecommerce_admin@localhost` — acceso completo (DDL + DML)
  - `ecommerce_app@10.241.128.140` — acceso de aplicación (DML + EXECUTE)
  - `ecommerce_readonly@%` — solo lectura
- Configura firewall para permitir conexiones desde el Middleware (10.241.128.140)
- Guarda credenciales en `/root/.ecommerce_credentials`

> **Importante**: cuando el script pregunte la IP del middleware, ingresar `10.241.128.140`

### 1.5 Cargar esquema, datos y procedures

```bash
./04-setup-complete.sh
```

Qué hace (en orden):
1. Crea las 7 tablas (`schema/01-04`)
2. Inserta datos iniciales: 5 países, 50 ciudades, 20 categorías, 50 productos (`data/01-04`)
3. Crea 14 stored procedures (`procedures/sp-*.sql`)
4. Crea 6 vistas SQL (`views/create-views.sql`)
5. Verifica y muestra conteos de todo lo instalado

### 1.6 Configurar backup automático

```bash
cd /opt/Commerce/backend/backup
chmod +x *.sh
./setup-backup.sh
```

Seleccionar la frecuencia deseada (recomendado: opción 1, diario a las 02:00 AM).

### 1.7 Verificar instalación

```bash
mysql -u ecommerce_admin -p ecommerce_db <<'EOF'
SELECT 'Tablas' AS tipo, COUNT(*) AS total
  FROM information_schema.tables
 WHERE table_schema = 'ecommerce_db' AND table_type = 'BASE TABLE'
UNION ALL
SELECT 'Procedures', COUNT(*)
  FROM information_schema.routines
 WHERE routine_schema = 'ecommerce_db'
UNION ALL
SELECT 'Vistas', COUNT(*)
  FROM information_schema.tables
 WHERE table_schema = 'ecommerce_db' AND table_type = 'VIEW'
UNION ALL
SELECT 'Paises', COUNT(*) FROM Pais
UNION ALL
SELECT 'Ciudades', COUNT(*) FROM Ciudades
UNION ALL
SELECT 'Productos', COUNT(*) FROM Productos;
EOF
```

Resultado esperado: 7 tablas, 14 procedures, 6 vistas, 5 países, 50 ciudades, 50 productos.

---

## Parte 2 — Middleware (Quarkus)

**Servidor**: `10.241.128.140`

> El Backend debe estar funcionando antes de este paso.

### 2.1 Clonar el repositorio

```bash
ssh root@10.241.128.140
dnf install -y git
git clone https://github.com/RubenDillon/Commerce.git /opt/Commerce
cd /opt/Commerce/middleware/scripts
chmod +x *.sh
```

### 2.2 Instalar dependencias

```bash
./install-middleware.sh
```

Qué hace:
- Instala OpenJDK 17 y Maven
- Crea el usuario de sistema `ecommerce`
- Crea el directorio `/opt/ecommerce-middleware` con subdirectorios `logs/` y `config/`
- Configura firewall (puerto 8080) y SELinux

### 2.3 Compilar y desplegar

```bash
./deploy-middleware.sh
```

Qué hace:
1. Ejecuta `mvn clean package` desde `/opt/Commerce/middleware`
2. Detiene el servicio si estaba corriendo
3. Hace backup de la versión anterior (si existe)
4. Copia el JAR compilado a `/opt/ecommerce-middleware/`
5. Instala el servicio systemd (`ecommerce-middleware.service`)
6. Inicia el servicio y espera el health check

### 2.4 Verificar despliegue

```bash
# Estado del servicio
systemctl status ecommerce-middleware

# Health check
curl http://localhost:8080/health/ready

# Probar un endpoint
curl http://localhost:8080/api/paises

# Ver logs en tiempo real
journalctl -u ecommerce-middleware -f
```

### 2.5 Configuración de la conexión a la BD

La conexión está definida en `middleware/src/main/resources/application.properties`:

```
quarkus.datasource.jdbc.url=jdbc:mysql://10.241.128.141:3306/ecommerce
quarkus.datasource.username=ecommerce_app
quarkus.datasource.password=EcommerceApp2024!
```

Si se cambiaron las contraseñas durante la instalación del backend, actualizar este archivo antes de ejecutar `deploy-middleware.sh`.

---

## Parte 3 — Frontend (React + TypeScript)

**Servidor**: `10.241.128.139`

> El Middleware debe estar funcionando antes de este paso.

### 3.1 Clonar el repositorio

```bash
ssh root@10.241.128.139
dnf install -y git
git clone https://github.com/RubenDillon/Commerce.git /opt/Commerce
cd /opt/Commerce/frontend
chmod +x deploy-rhel9.sh
```

### 3.2 Desplegar

```bash
./deploy-rhel9.sh
```

Qué hace (en orden):
1. Instala Node.js 20 LTS y npm
2. Instala Nginx
3. Configura firewall (puertos 80 y 443)
4. Crea usuario `ecommerce-web` y directorios
5. Copia el código fuente a `/opt/ecommerce-frontend/`
6. Ejecuta `npm install` y `npm run build`
7. Despliega el build en `/var/www/ecommerce/`
8. Configura Nginx con proxy inverso hacia el Middleware
9. Configura SELinux
10. Inicia Nginx

### 3.3 Verificar despliegue

```bash
# Estado de Nginx
systemctl status nginx

# Acceso directo
curl http://localhost

# Probar proxy al middleware
curl http://localhost/api/paises
```

### 3.4 Acceder a la aplicación

| Servicio | URL |
|---|---|
| Frontend | http://10.241.128.139 |
| API (Middleware) | http://10.241.128.140:8080/api |
| Swagger UI | http://10.241.128.140:8080/swagger-ui |
| Health | http://10.241.128.140:8080/health |

---

## Resumen rápido (todos los pasos)

```bash
# ── EXPORTAR INSTANA AGENT KEY (hacer en cada SSH session antes de instalar) ──
export INSTANA_AGENT_KEY="tu-agent-key-aquí"
export INSTANA_BACKEND_HOST="ingress-red-saas.instana.io"
export INSTANA_BACKEND_PORT="443"

# ── BACKEND (10.241.128.141) ──────────────────────────────────────
ssh root@10.241.128.141
export INSTANA_AGENT_KEY="tu-agent-key-aquí"
dnf install -y git
git clone https://github.com/RubenDillon/Commerce.git /opt/Commerce
cd /opt/Commerce/backend/install && chmod +x *.sh
./01-install-mysql.sh   # instala MySQL + agente Instana con sensor MySQL
./02-secure-mysql.sh
./03-create-database.sh   # ingresar IP del middleware: 10.241.128.140
./04-setup-complete.sh
# Actualizar contraseña del usuario ecommerce_readonly en la config de Instana:
# vi /opt/instana/agent/etc/instana/configuration.yaml
cd /opt/Commerce/backend/backup && chmod +x *.sh && ./setup-backup.sh

# ── MIDDLEWARE (10.241.128.140) ───────────────────────────────────
ssh root@10.241.128.140
export INSTANA_AGENT_KEY="tu-agent-key-aquí"
dnf install -y git
git clone https://github.com/RubenDillon/Commerce.git /opt/Commerce
cd /opt/Commerce/middleware/scripts && chmod +x *.sh
./install-middleware.sh   # instala JDK + Maven + agente Instana con sensor JVM
./deploy-middleware.sh    # compila Quarkus + inicia servicio con -javaagent Instana

# ── FRONTEND (10.241.128.139) ─────────────────────────────────────
ssh root@10.241.128.139
export INSTANA_AGENT_KEY="tu-agent-key-aquí"
dnf install -y git
git clone https://github.com/RubenDillon/Commerce.git /opt/Commerce
cd /opt/Commerce/frontend && chmod +x deploy-rhel9.sh
./deploy-rhel9.sh   # instala Node + Nginx + agente Instana con sensor Nginx
```

---

## Gestión de servicios

### Backend (MySQL)

```bash
systemctl status mysqld
systemctl restart mysqld
journalctl -u mysqld -f
```

### Middleware (Quarkus)

```bash
systemctl status ecommerce-middleware
systemctl restart ecommerce-middleware
journalctl -u ecommerce-middleware -f
```

### Frontend (Nginx)

```bash
systemctl status nginx
systemctl restart nginx
tail -f /var/log/nginx/ecommerce-access.log
```

---

## Solución de problemas

### El Middleware no conecta a la BD

```bash
# Desde 10.241.128.140, probar conectividad
telnet 10.241.128.141 3306
mysql -h 10.241.128.141 -u ecommerce_app -p ecommerce_db

# Verificar que el firewall del backend permite la IP del middleware
firewall-cmd --list-rich-rules
```

### El Frontend no carga datos

```bash
# Verificar que el proxy Nginx está funcionando
curl http://10.241.128.139/api/paises

# Verificar conectividad directa al middleware
curl http://10.241.128.140:8080/api/paises
```

### El Middleware no inicia

```bash
# Ver logs detallados
journalctl -u ecommerce-middleware -n 100 --no-pager

# Verificar que el JAR existe
ls -lh /opt/ecommerce-middleware/*.jar

# Verificar Java
java -version
```

### MySQL no inicia

```bash
journalctl -u mysqld -n 50 --no-pager
ls -lh /var/lib/mysql/
df -h  # verificar espacio en disco
```

---

## Actualizar la aplicación

Si se hace un cambio en el código y se hace push al repositorio:

```bash
# En el servidor correspondiente
cd /opt/Commerce
git pull

# Middleware: recompilar y redeployar
cd /opt/Commerce/middleware/scripts
./deploy-middleware.sh

# Frontend: rebuild y redeploy
cd /opt/Commerce/frontend
npm run build
cp -r dist/* /var/www/ecommerce/
```

---

## Observabilidad con Instana

Una vez que los tres nodos están corriendo con el agente Instana, podés ver en la consola Instana:

| Vista | Qué muestra |
|---|---|
| **Infrastructure Map** | Los tres hosts con sus tags (`ecommerce/backend/mysql`, etc.) |
| **Services** | `ecommerce-middleware` con latencia, errores y throughput |
| **Traces** | Trazas distribuidas: Browser → Nginx → Quarkus → MySQL |
| **Metrics** | JVM heap/GC, Nginx connections/requests, MySQL queries/connections |
| **Events** | Alertas automáticas ante anomalías (latencia, errores, saturación) |

### Copiar configuraciones Instana manualmente

Si necesitás actualizar la configuración de los sensores sin re-ejecutar los scripts:

```bash
# Desde el nodo donde está el repositorio clonado
scp /opt/Commerce/instana/agent-backend.yaml  root@10.241.128.141:/opt/instana/agent/etc/instana/configuration.yaml
scp /opt/Commerce/instana/agent-middleware.yaml root@10.241.128.140:/opt/instana/agent/etc/instana/configuration.yaml
scp /opt/Commerce/instana/agent-frontend.yaml  root@10.241.128.139:/opt/instana/agent/etc/instana/configuration.yaml

# Reiniciar el agente en cada nodo para aplicar los cambios
ssh root@10.241.128.141 systemctl restart instana-agent
ssh root@10.241.128.140 systemctl restart instana-agent
ssh root@10.241.128.139 systemctl restart instana-agent
```

### Verificar que los agentes están reportando

```bash
# En cada nodo:
systemctl status instana-agent
journalctl -u instana-agent -n 30 --no-pager
# Buscar en los logs: "Sending data to Instana backend" o "Agent connected"
```

---

*Proyecto*: E-Commerce Three-Tier — v1.1.0
*Repo*: https://github.com/RubenDillon/Commerce
*OS*: Red Hat Enterprise Linux 9
*Observabilidad*: Instana (host agent + sensores MySQL, JVM/Quarkus, Nginx + trazas OTLP)
