#!/bin/bash

# ============================================================================
# Script de Deployment para RHEL 9
# ============================================================================
# Este script instala y configura el frontend en Red Hat Enterprise Linux 9
# Servidor: 10.241.128.139
# Incluye instalación del agente Instana para observabilidad.
# ============================================================================

set -e

# ── Instana configuration ──────────────────────────────────────────────────
INSTANA_AGENT_KEY="${INSTANA_AGENT_KEY:-REPLACE_WITH_YOUR_AGENT_KEY}"
INSTANA_BACKEND_HOST="${INSTANA_BACKEND_HOST:-ingress-red-saas.instana.io}"
INSTANA_BACKEND_PORT="${INSTANA_BACKEND_PORT:-443}"
# ──────────────────────────────────────────────────────────────────────────

echo "============================================"
echo "🚀 Deployment Frontend E-Commerce en RHEL 9"
echo "============================================"
echo ""

# Verificar si se ejecuta como root
if [ "$EUID" -ne 0 ]; then 
  echo "❌ Este script debe ejecutarse como root"
  echo "Usa: sudo ./deploy-rhel9.sh"
  exit 1
fi

# ============================================================================
# 1. INSTALAR NODE.JS 20 LTS
# ============================================================================
echo "📦 Instalando Node.js 20 LTS..."

# Habilitar módulo de Node.js 20
dnf module enable -y nodejs:20

# Instalar Node.js y npm
dnf install -y nodejs npm

# Verificar instalación
node --version
npm --version

echo "✅ Node.js instalado"
echo ""

# ============================================================================
# 2. INSTALAR NGINX
# ============================================================================
echo "🌐 Instalando Nginx..."

dnf install -y nginx

echo "✅ Nginx instalado"
echo ""

# ============================================================================
# 3. CONFIGURAR FIREWALL
# ============================================================================
echo "🔥 Configurando firewall..."

firewall-cmd --permanent --add-service=http
firewall-cmd --permanent --add-service=https
firewall-cmd --reload

echo "✅ Firewall configurado"
echo ""

# ============================================================================
# 4. CREAR USUARIO Y DIRECTORIOS
# ============================================================================
echo "👤 Creando usuario y directorios..."

# Crear usuario si no existe
if ! id -u ecommerce-web &>/dev/null; then
    useradd -r -s /bin/bash ecommerce-web
    echo "✅ Usuario ecommerce-web creado"
else
    echo "ℹ️  Usuario ecommerce-web ya existe"
fi

# Crear directorios
mkdir -p /var/www/ecommerce
mkdir -p /opt/ecommerce-frontend

echo "✅ Directorios creados"
echo ""

# ============================================================================
# 5. COPIAR ARCHIVOS DEL PROYECTO
# ============================================================================
echo "📁 Copiando archivos del proyecto..."

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Copiar todo el proyecto a /opt
cp -r "$SCRIPT_DIR"/* /opt/ecommerce-frontend/
chown -R ecommerce-web:ecommerce-web /opt/ecommerce-frontend

echo "✅ Archivos copiados"
echo ""

# ============================================================================
# 6. INSTALAR DEPENDENCIAS Y BUILD
# ============================================================================
echo "📦 Instalando dependencias..."

cd /opt/ecommerce-frontend
sudo -u ecommerce-web npm install

echo "✅ Dependencias instaladas"
echo ""

echo "🔨 Compilando aplicación..."

sudo -u ecommerce-web npm run build

echo "✅ Aplicación compilada"
echo ""

# ============================================================================
# 7. COPIAR BUILD A DIRECTORIO WEB
# ============================================================================
echo "📋 Desplegando aplicación..."

cp -r /opt/ecommerce-frontend/dist/* /var/www/ecommerce/
chown -R nginx:nginx /var/www/ecommerce

echo "✅ Aplicación desplegada"
echo ""

# ============================================================================
# 8. CONFIGURAR NGINX
# ============================================================================
echo "⚙️  Configurando Nginx..."

cat > /etc/nginx/conf.d/ecommerce.conf << 'EOF'
server {
    listen 80;
    server_name 10.241.128.139;
    root /var/www/ecommerce;
    index index.html;

    # Logs
    access_log /var/log/nginx/ecommerce-access.log;
    error_log /var/log/nginx/ecommerce-error.log;

    # Gzip compression
    gzip on;
    gzip_vary on;
    gzip_min_length 1024;
    gzip_types text/plain text/css text/xml text/javascript 
               application/x-javascript application/xml+rss 
               application/json application/javascript;

    # SPA routing - todas las rutas van a index.html
    location / {
        try_files $uri $uri/ /index.html;
    }

    # Proxy para API requests al middleware
    location /api/ {
        proxy_pass http://10.241.128.140:8080;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_cache_bypass $http_upgrade;
        
        # Timeouts
        proxy_connect_timeout 60s;
        proxy_send_timeout 60s;
        proxy_read_timeout 60s;
    }

    # Cache para assets estáticos
    location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg|woff|woff2|ttf|eot)$ {
        expires 1y;
        add_header Cache-Control "public, immutable";
        access_log off;
    }

    # Seguridad
    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-XSS-Protection "1; mode=block" always;
}

# ── Instana: Nginx stub_status endpoint (localhost only) ─────────────────
server {
    listen 127.0.0.1:8880;
    server_name localhost;

    # Instana Nginx sensor reads this endpoint to collect metrics
    location /nginx_status {
        stub_status on;
        access_log off;
        allow 127.0.0.1;
        deny all;
    }
}
# ──────────────────────────────────────────────────────────────────────────
EOF

# Verificar configuración de Nginx
nginx -t

echo "✅ Nginx configurado"
echo ""

# ============================================================================
# 9. CONFIGURAR SELINUX
# ============================================================================
echo "🔒 Configurando SELinux..."

# Permitir a Nginx conectarse a la red
setsebool -P httpd_can_network_connect 1

# Establecer contexto correcto para archivos web
semanage fcontext -a -t httpd_sys_content_t "/var/www/ecommerce(/.*)?"
restorecon -Rv /var/www/ecommerce

echo "✅ SELinux configurado"
echo ""

# ============================================================================
# 10. INICIAR SERVICIOS
# ============================================================================
echo "🚀 Iniciando servicios..."

# Habilitar e iniciar Nginx
systemctl enable nginx
systemctl restart nginx

echo "✅ Servicios iniciados"
echo ""

# ============================================================================
# 11. VERIFICAR DEPLOYMENT
# ============================================================================
echo "🔍 Verificando deployment..."

# Verificar que Nginx está corriendo
if systemctl is-active --quiet nginx; then
    echo "✅ Nginx está corriendo"
else
    echo "❌ Nginx no está corriendo"
    exit 1
fi

# Verificar que el puerto 80 está escuchando
if ss -tuln | grep -q ':80 '; then
    echo "✅ Puerto 80 está escuchando"
else
    echo "❌ Puerto 80 no está escuchando"
    exit 1
fi

# ============================================================================
# 12. INSTALAR AGENTE INSTANA
# ============================================================================
echo "📡 Instalando agente Instana..."

if [ "$INSTANA_AGENT_KEY" = "REPLACE_WITH_YOUR_AGENT_KEY" ]; then
  echo "⚠  INSTANA_AGENT_KEY no configurada — omitiendo instalación del agente."
  echo "   Exporte INSTANA_AGENT_KEY=<clave> y re-ejecute para instalar el agente."
else
  cat > /etc/yum.repos.d/instana-agent.repo << 'REPOEOF'
[instana-agent]
name=Instana Agent
baseurl=https://packages.instana.io/agent/rpm/generic/x86_64/
enabled=1
gpgcheck=1
repo_gpgcheck=1
gpgkey=https://packages.instana.io/Instana.gpg
REPOEOF

  dnf install -y instana-agent-dynamic || {
    echo "  Instalación RPM falló — usando instalador web..."
    curl -o /tmp/instana-setup.sh \
      "https://setup.instana.io/agent?accept=true&type=dynamic&key=${INSTANA_AGENT_KEY}&host=${INSTANA_BACKEND_HOST}&port=${INSTANA_BACKEND_PORT}&zone=ecommerce-frontend" \
      && bash /tmp/instana-setup.sh
  }

  # Configurar el sensor Nginx de Instana
  mkdir -p /opt/instana/agent/etc/instana
  cat > /opt/instana/agent/etc/instana/configuration.yaml << 'CONFIGEOF'
# Instana agent configuration — frontend (Nginx) tier
com.instana.plugin.nginx:
  status_url: 'http://127.0.0.1:8880/nginx_status'
  log_path: '/var/log/nginx'

com.instana.plugin.host:
  tags:
    - ecommerce
    - frontend
    - nginx
CONFIGEOF

  systemctl enable instana-agent
  systemctl start  instana-agent

  if systemctl is-active --quiet instana-agent; then
    echo "✅ Agente Instana instalado y corriendo"
  else
    echo "❌ Agente Instana no inició — revisar: journalctl -u instana-agent -n 50"
  fi
fi
echo ""

echo ""
echo "============================================"
echo "✅ DEPLOYMENT COMPLETADO EXITOSAMENTE"
echo "============================================"
echo ""
echo "📊 Información del deployment:"
echo "- Servidor: 10.241.128.139"
echo "- Puerto: 80"
echo "- URL: http://10.241.128.139"
echo "- Directorio web: /var/www/ecommerce"
echo "- Directorio fuente: /opt/ecommerce-frontend"
echo "- Usuario: ecommerce-web"
echo ""
echo "🔗 Conexiones:"
echo "- Frontend: http://10.241.128.139"
echo "- Middleware: http://10.241.128.140:8080"
echo "- Backend: mysql://10.241.128.141:3306"
echo ""
echo "📝 Logs:"
echo "- Access: /var/log/nginx/ecommerce-access.log"
echo "- Error: /var/log/nginx/ecommerce-error.log"
echo ""
echo "📡 Observabilidad (Instana):"
echo "- Estado agente : systemctl status instana-agent"
echo "- Logs agente   : journalctl -u instana-agent -f"
echo "- Config Nginx  : /opt/instana/agent/etc/instana/configuration.yaml"
echo ""
echo "🔧 Comandos útiles:"
echo "- Ver logs: tail -f /var/log/nginx/ecommerce-access.log"
echo "- Reiniciar Nginx: systemctl restart nginx"
echo "- Ver estado: systemctl status nginx"
echo "- Rebuild: cd /opt/ecommerce-frontend && npm run build && cp -r dist/* /var/www/ecommerce/"
echo ""
echo "🎉 ¡La aplicación está lista para usar!"
echo ""

# Made with Bob
