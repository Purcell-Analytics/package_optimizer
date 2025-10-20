#!/bin/bash
# Automated deployment to DigitalOcean server
# Server: 143.198.141.12 (vps_stork_treasures)
# Domain: ajp-test-site.com

set -e

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${GREEN}📦 PackageSorter - Deploying to ajp-test-site.com${NC}"
echo "Server: vps_stork_treasures (143.198.141.12)"
echo "=================================================="
echo ""

# Configuration
SSH_ALIAS="vps_stork_treasures"
DOMAIN="ajp-test-site.com"
DEPLOY_DIR="/opt/packagesorter"

# Check if we can connect
echo -e "${YELLOW}Testing SSH connection...${NC}"
if ssh -o ConnectTimeout=5 -o BatchMode=yes $SSH_ALIAS exit 2>/dev/null; then
    echo -e "${GREEN}✓ SSH connection successful${NC}"
else
    echo -e "${YELLOW}SSH requires password or key${NC}"
    echo "Testing connection..."
    ssh -o ConnectTimeout=5 $SSH_ALIAS exit || {
        echo -e "${RED}✗ Cannot connect to server${NC}"
        echo "Please check:"
        echo "  1. SSH alias is correct: $SSH_ALIAS"
        echo "  2. You have SSH access"
        echo "  3. Firewall allows SSH (port 22)"
        exit 1
    }
fi

echo ""
echo -e "${YELLOW}Step 1: Preparing local files...${NC}"

# Build frontend locally
echo "Building frontend..."
cd frontend
npm install
npm run build
cd ..

echo -e "${GREEN}✓ Frontend built${NC}"

echo ""
echo -e "${YELLOW}Step 2: Uploading files to server...${NC}"

# Create deployment directory on server
ssh $SSH_ALIAS "mkdir -p $DEPLOY_DIR"

# Upload files
echo "Uploading application files..."
rsync -avz --exclude 'node_modules' \
           --exclude 'venv' \
           --exclude '.git' \
           --exclude '__pycache__' \
           --exclude '*.pyc' \
           --exclude '*.log' \
           --exclude '.DS_Store' \
           --exclude 'db.sqlite3' \
           ./ $SSH_ALIAS:$DEPLOY_DIR/

echo -e "${GREEN}✓ Files uploaded${NC}"

echo ""
echo -e "${YELLOW}Step 3: Running deployment on server...${NC}"

# Run deployment script on server
ssh $SSH_ALIAS << 'ENDSSH'
cd /opt/packagesorter

echo "Installing Docker if needed..."
if ! command -v docker &> /dev/null; then
    curl -fsSL https://get.docker.com -o get-docker.sh
    sh get-docker.sh
    apt-get install -y docker-compose-plugin
    systemctl enable docker
    systemctl start docker
    echo "✓ Docker installed"
else
    echo "✓ Docker already installed"
fi

echo ""
echo "Building and starting containers with production configuration..."
docker compose -f docker-compose.prod.yml down 2>/dev/null || true
docker compose -f docker-compose.prod.yml build
docker compose -f docker-compose.prod.yml up -d

echo ""
echo "Waiting for services to start..."
sleep 10

echo ""
echo "✅ Deployment complete!"
echo ""
echo "Your application is now running at:"
echo "  http://ajp-test-site.com"
echo "  http://143.198.141.12"
echo ""
echo "API Documentation:"
echo "  http://ajp-test-site.com/docs"
echo ""
echo "Django Admin:"
echo "  http://ajp-test-site.com/admin"
echo "  Username: admin"
echo "  Password: admin123"
echo "  ⚠️  CHANGE THIS IMMEDIATELY!"
echo ""
echo "Check status with:"
echo "  docker compose -f docker-compose.prod.yml ps"
echo "  docker compose -f docker-compose.prod.yml logs -f"
ENDSSH

echo ""
echo -e "${GREEN}═══════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}🎉 Deployment Successful!${NC}"
echo -e "${GREEN}═══════════════════════════════════════════════════════${NC}"
echo ""
echo "Access your app at:"
echo -e "  ${GREEN}http://ajp-test-site.com${NC}"
echo -e "  ${GREEN}http://143.198.141.12${NC}"
echo ""
echo "Next steps:"
echo "  1. Test the application"
echo "  2. Change admin password at /admin"
echo "  3. Set up SSL (see deployment/PRODUCTION_DEPLOYMENT.md)"
echo ""
echo "Note: Using docker-compose.prod.yml for production deployment"
echo "Backend services bound to localhost:8020 (FastAPI) and localhost:8021 (Django)"
echo ""
