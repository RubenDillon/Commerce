#!/bin/bash

################################################################################
# E-Commerce Middleware Installation Script for RHEL 9
# This script installs OpenJDK 17, Maven, and sets up the Quarkus middleware
################################################################################

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
MIDDLEWARE_USER="ecommerce"
MIDDLEWARE_HOME="/opt/ecommerce-middleware"
MIDDLEWARE_PORT=8080
BACKEND_IP="10.241.128.141"

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}E-Commerce Middleware Installation${NC}"
echo -e "${GREEN}========================================${NC}"

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo -e "${RED}Please run as root${NC}"
    exit 1
fi

echo -e "${YELLOW}Step 1: Installing OpenJDK 17...${NC}"
dnf install -y java-17-openjdk java-17-openjdk-devel

# Verify Java installation
java -version
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ OpenJDK 17 installed successfully${NC}"
else
    echo -e "${RED}✗ Failed to install OpenJDK 17${NC}"
    exit 1
fi

echo -e "${YELLOW}Step 2: Installing Maven...${NC}"
dnf install -y maven

# Verify Maven installation
mvn -version
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ Maven installed successfully${NC}"
else
    echo -e "${RED}✗ Failed to install Maven${NC}"
    exit 1
fi

echo -e "${YELLOW}Step 3: Creating middleware user...${NC}"
if ! id "$MIDDLEWARE_USER" &>/dev/null; then
    useradd -r -s /bin/bash -d "$MIDDLEWARE_HOME" "$MIDDLEWARE_USER"
    echo -e "${GREEN}✓ User $MIDDLEWARE_USER created${NC}"
else
    echo -e "${YELLOW}User $MIDDLEWARE_USER already exists${NC}"
fi

echo -e "${YELLOW}Step 4: Creating directory structure...${NC}"
mkdir -p "$MIDDLEWARE_HOME"
mkdir -p "$MIDDLEWARE_HOME/logs"
mkdir -p "$MIDDLEWARE_HOME/config"

echo -e "${YELLOW}Step 5: Configuring firewall...${NC}"
firewall-cmd --permanent --add-port=$MIDDLEWARE_PORT/tcp
firewall-cmd --reload
echo -e "${GREEN}✓ Firewall configured for port $MIDDLEWARE_PORT${NC}"

echo -e "${YELLOW}Step 6: Setting up SELinux...${NC}"
semanage port -a -t http_port_t -p tcp $MIDDLEWARE_PORT 2>/dev/null || \
semanage port -m -t http_port_t -p tcp $MIDDLEWARE_PORT
echo -e "${GREEN}✓ SELinux configured${NC}"

echo -e "${YELLOW}Step 7: Creating environment file...${NC}"
cat > /etc/environment.d/ecommerce-middleware.conf << EOF
JAVA_HOME=/usr/lib/jvm/java-17-openjdk
MIDDLEWARE_HOME=$MIDDLEWARE_HOME
QUARKUS_HTTP_PORT=$MIDDLEWARE_PORT
QUARKUS_DATASOURCE_JDBC_URL=jdbc:mysql://$BACKEND_IP:3306/ecommerce
EOF
echo -e "${GREEN}✓ Environment file created${NC}"

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}Installation completed successfully!${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo -e "${YELLOW}Next steps:${NC}"
echo "1. Copy your Quarkus application to: $MIDDLEWARE_HOME"
echo "2. Build the application: mvn clean package"
echo "3. Configure the systemd service"
echo "4. Start the service: systemctl start ecommerce-middleware"
echo ""
echo -e "${YELLOW}Useful commands:${NC}"
echo "  Check Java version: java -version"
echo "  Check Maven version: mvn -version"
echo "  View logs: journalctl -u ecommerce-middleware -f"

# Made with Bob
