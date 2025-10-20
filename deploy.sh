#!/bin/bash
# Quick deployment script for PackageSorter on DigitalOcean

set -e

echo "📦 PackageSorter - DigitalOcean Deployment Script"
echo "=================================================="
echo ""

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# Check if running on server or local
if [ -f "/etc/digitalocean" ] || [ -f "/.dockerenv" ]; then
    echo -e "${GREEN}✓ Running on server${NC}"
    ON_SERVER=true
else
    echo -e "${YELLOW}⚠ Running locally${NC}"
    ON_SERVER=false
fi

# Check Docker
if ! command -v docker &> /dev/null; then
    echo -e "${RED}✗ Docker is not installed${NC}"
    echo "Would you like to install Docker? (y/n)"
    read -r answer
    if [ "$answer" = "y" ]; then
        curl -fsSL https://get.docker.com -o get-docker.sh
        sudo sh get-docker.sh
        sudo apt-get install -y docker-compose-plugin
        sudo usermod -aG docker $USER
        echo -e "${GREEN}✓ Docker installed${NC}"
        echo "Please log out and back in for Docker permissions to take effect"
        exit 0
    else
        echo "Please install Docker first"
        exit 1
    fi
fi

echo -e "${GREEN}✓ Docker is installed${NC}"

# Check if .env.production exists
if [ ! -f ".env.production" ]; then
    echo -e "${YELLOW}Creating .env.production from template...${NC}"
    cp .env.production.example .env.production

    echo ""
    echo "⚠️  IMPORTANT: Edit .env.production with your settings:"
    echo "   - Set SECRET_KEY (random 50+ character string)"
    echo "   - Set DB_PASSWORD (strong password)"
    echo "   - Set ALLOWED_HOSTS (your domain)"
    echo "   - Set DOMAIN (your domain)"
    echo ""
    echo "Edit now? (y/n)"
    read -r answer
    if [ "$answer" = "y" ]; then
        ${EDITOR:-nano} .env.production
    else
        echo "Please edit .env.production before deploying"
        exit 1
    fi
fi

# Build and deploy
echo ""
echo -e "${YELLOW}Building Docker images...${NC}"
docker compose -f docker-compose.yml build

echo ""
echo -e "${YELLOW}Starting services...${NC}"
docker compose -f docker-compose.yml up -d

echo ""
echo -e "${GREEN}✓ Deployment complete!${NC}"
echo ""
echo "Services are starting up. Check status with:"
echo "  docker compose ps"
echo ""
echo "View logs:"
echo "  docker compose logs -f"
echo ""
echo "Your app will be available at:"
echo "  http://$(hostname -I | awk '{print $1}')"
echo ""
echo "Admin credentials:"
echo "  Username: admin"
echo "  Password: admin123"
echo "  ⚠️  CHANGE THIS IMMEDIATELY!"
