#!/bin/bash

# Database Initialization Script for PackageSorter
# This script sets up the database and creates a superuser

set -e

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${GREEN}📦 PackageSorter Database Initialization${NC}"
echo ""

# Activate virtual environment if it exists
if [ -d "venv" ]; then
    source venv/bin/activate
else
    echo -e "${RED}Virtual environment not found!${NC}"
    echo "Please run ./start.sh first to create the virtual environment."
    exit 1
fi

# Navigate to backend
cd backend

echo -e "${YELLOW}Running database migrations...${NC}"
python manage.py migrate

echo -e "${GREEN}✓ Migrations complete${NC}"
echo ""

# Check if superuser exists
echo -e "${YELLOW}Setting up admin user...${NC}"
python manage.py shell << EOF
from django.contrib.auth import get_user_model
User = get_user_model()

if not User.objects.filter(username='admin').exists():
    User.objects.create_superuser('admin', 'admin@example.com', 'admin123')
    print('Superuser created: username=admin, password=admin123')
else:
    print('Superuser already exists')
EOF

echo ""
echo -e "${GREEN}✓ Database initialized successfully!${NC}"
echo ""
echo -e "${YELLOW}Admin Credentials:${NC}"
echo "  Username: admin"
echo "  Password: admin123"
echo "  URL: http://localhost:8001/admin"
echo ""
echo -e "${YELLOW}Next steps:${NC}"
echo "  1. Start the application: ./start.sh"
echo "  2. Access Django Admin at http://localhost:8001/admin"
echo "  3. Access the app at http://localhost:5173"
