#!/bin/bash

################################################################################
# E-Commerce Middleware Deployment Script
# This script builds and deploys the Quarkus middleware application
################################################################################

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
MIDDLEWARE_HOME="/opt/ecommerce-middleware"
MIDDLEWARE_USER="ecommerce"
SERVICE_NAME="ecommerce-middleware"
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}E-Commerce Middleware Deployment${NC}"
echo -e "${GREEN}========================================${NC}"

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo -e "${RED}Please run as root${NC}"
    exit 1
fi

echo -e "${YELLOW}Step 1: Building application...${NC}"
cd "$PROJECT_DIR"
mvn clean package -DskipTests
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ Application built successfully${NC}"
else
    echo -e "${RED}✗ Build failed${NC}"
    exit 1
fi

echo -e "${YELLOW}Step 2: Stopping service if running...${NC}"
systemctl stop $SERVICE_NAME 2>/dev/null || true
echo -e "${GREEN}✓ Service stopped${NC}"

echo -e "${YELLOW}Step 3: Backing up old version...${NC}"
if [ -f "$MIDDLEWARE_HOME/ecommerce-middleware-1.0.0-runner.jar" ]; then
    BACKUP_DIR="$MIDDLEWARE_HOME/backups/$(date +%Y%m%d_%H%M%S)"
    mkdir -p "$BACKUP_DIR"
    mv "$MIDDLEWARE_HOME/ecommerce-middleware-1.0.0-runner.jar" "$BACKUP_DIR/"
    echo -e "${GREEN}✓ Old version backed up to $BACKUP_DIR${NC}"
else
    echo -e "${YELLOW}No previous version found${NC}"
fi

echo -e "${YELLOW}Step 4: Deploying new version...${NC}"
cp "$PROJECT_DIR/target/ecommerce-middleware-1.0.0-runner.jar" "$MIDDLEWARE_HOME/"
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ Application deployed${NC}"
else
    echo -e "${RED}✗ Deployment failed${NC}"
    exit 1
fi

echo -e "${YELLOW}Step 5: Setting permissions...${NC}"
chown -R $MIDDLEWARE_USER:$MIDDLEWARE_USER "$MIDDLEWARE_HOME"
chmod 755 "$MIDDLEWARE_HOME/ecommerce-middleware-1.0.0-runner.jar"
echo -e "${GREEN}✓ Permissions set${NC}"

echo -e "${YELLOW}Step 6: Installing systemd service...${NC}"
cp "$PROJECT_DIR/scripts/ecommerce-middleware.service" /etc/systemd/system/
systemctl daemon-reload
systemctl enable $SERVICE_NAME
echo -e "${GREEN}✓ Service installed and enabled${NC}"

echo -e "${YELLOW}Step 7: Starting service...${NC}"
systemctl start $SERVICE_NAME
sleep 5

# Check service status
if systemctl is-active --quiet $SERVICE_NAME; then
    echo -e "${GREEN}✓ Service started successfully${NC}"
else
    echo -e "${RED}✗ Service failed to start${NC}"
    echo -e "${YELLOW}Checking logs...${NC}"
    journalctl -u $SERVICE_NAME -n 50 --no-pager
    exit 1
fi

echo -e "${YELLOW}Step 8: Verifying deployment...${NC}"
sleep 10
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/health/ready)
if [ "$HTTP_CODE" = "200" ]; then
    echo -e "${GREEN}✓ Health check passed${NC}"
else
    echo -e "${RED}✗ Health check failed (HTTP $HTTP_CODE)${NC}"
    exit 1
fi

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}Deployment completed successfully!${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo -e "${YELLOW}Service Information:${NC}"
echo "  Status: systemctl status $SERVICE_NAME"
echo "  Logs: journalctl -u $SERVICE_NAME -f"
echo "  Stop: systemctl stop $SERVICE_NAME"
echo "  Start: systemctl start $SERVICE_NAME"
echo "  Restart: systemctl restart $SERVICE_NAME"
echo ""
echo -e "${YELLOW}API Endpoints:${NC}"
echo "  Health: http://localhost:8080/health"
echo "  Swagger UI: http://localhost:8080/swagger-ui"
echo "  OpenAPI: http://localhost:8080/openapi"
echo "  Metrics: http://localhost:8080/metrics"

# Made with Bob
