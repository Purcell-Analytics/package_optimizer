#!/bin/bash

# PackageSorter - Service Status Checker

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${CYAN}📦 PackageSorter Service Status${NC}"
echo -e "${CYAN}======================================${NC}"
echo ""

# Set ports for PackageSorter
# Frontend (Vite React): 5173
# Django Backend: 8001
# FastAPI: 8000
DJANGO_PORT=8001
FASTAPI_PORT=8000
FRONTEND_PORT=5173

# Frontend is Vite React
FRONTEND_NAME="Vite React"

# Function to check service status
check_service() {
    local port=$1
    local service=$2
    local url=$3

    if lsof -Pi :$port -sTCP:LISTEN -t >/dev/null ; then
        echo -e "${GREEN}✅ $service${NC} is running on port ${CYAN}$port${NC}"
        echo -e "   URL: ${BLUE}$url${NC}"

        # Try to get the process info
        pid=$(lsof -ti:$port | head -1)
        if [ ! -z "$pid" ]; then
            echo -e "   PID: $pid"
        fi
    else
        echo -e "${RED}❌ $service${NC} is NOT running on port ${CYAN}$port${NC}"
    fi
    echo ""
}

# Check each service
check_service $FRONTEND_PORT "$FRONTEND_NAME Frontend" "http://localhost:$FRONTEND_PORT"
check_service $FASTAPI_PORT "FastAPI" "http://localhost:$FASTAPI_PORT/docs"
check_service $DJANGO_PORT "Django Backend" "http://localhost:$DJANGO_PORT/admin"

# Show quick commands
echo -e "${CYAN}Quick Commands:${NC}"
echo -e "  ${YELLOW}Start all:${NC}  ./start.sh"
echo -e "  ${YELLOW}Stop all:${NC}   ./stop.sh"
echo -e "  ${YELLOW}Restart:${NC}    ./stop.sh && ./start.sh"
echo ""

# Check for any orphaned processes
echo -e "${CYAN}Checking for orphaned processes...${NC}"
orphans_found=0

if pgrep -f "manage.py runserver" > /dev/null && ! lsof -Pi :$DJANGO_PORT -sTCP:LISTEN -t >/dev/null; then
    echo -e "${YELLOW}⚠️  Found Django process not on expected port${NC}"
    orphans_found=1
fi


if pgrep -f "vite" > /dev/null && ! lsof -Pi :$FRONTEND_PORT -sTCP:LISTEN -t >/dev/null; then
    echo -e "${YELLOW}⚠️  Found Vite process not on expected port${NC}"
    orphans_found=1
fi


if pgrep -f "uvicorn" > /dev/null && ! lsof -Pi :$FASTAPI_PORT -sTCP:LISTEN -t >/dev/null; then
    echo -e "${YELLOW}⚠️  Found Uvicorn process not on expected port${NC}"
    orphans_found=1
fi

if [ $orphans_found -eq 1 ]; then
    echo -e "${YELLOW}Run './stop.sh' to clean up orphaned processes${NC}"
else
    echo -e "${GREEN}✅ No orphaned processes found${NC}"
fi
