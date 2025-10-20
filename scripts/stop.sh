#!/bin/bash

# PackageSorter Application Stop Script
# This script stops Django backend, FastAPI, and React frontend servers

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${YELLOW}Stopping PackageSorter Application...${NC}"

# Get the current directory to ensure we're only killing processes from this project
PROJECT_DIR=$(pwd)

# Kill process on port 8001 (Django backend) - PackageSorter specific
if lsof -ti:8001 > /dev/null 2>&1; then
    # Get the PID and check if it's running from this project directory
    PID=$(lsof -ti:8001)
    if ps -p $PID -o command= | grep -q "$PROJECT_DIR"; then
        kill -9 $PID 2>/dev/null
        echo -e "${GREEN}✓ Django backend stopped (port 8001)${NC}"
    else
        echo -e "${YELLOW}⚠ Port 8001 is in use by another application, skipping${NC}"
    fi
else
    echo "Django backend not running on port 8001"
fi

# Kill process on port 8000 (FastAPI) - PackageSorter specific
if lsof -ti:8000 > /dev/null 2>&1; then
    PID=$(lsof -ti:8000)
    if ps -p $PID -o command= | grep -q "$PROJECT_DIR"; then
        kill -9 $PID 2>/dev/null
        echo -e "${GREEN}✓ FastAPI server stopped (port 8000)${NC}"
    else
        echo -e "${YELLOW}⚠ Port 8000 is in use by another application, skipping${NC}"
    fi
else
    echo "FastAPI server not running on port 8000"
fi

# Kill process on port 5173 (React Frontend - Vite) - PackageSorter specific
if lsof -ti:5173 > /dev/null 2>&1; then
    PID=$(lsof -ti:5173)
    if ps -p $PID -o command= | grep -q "$PROJECT_DIR"; then
        kill -9 $PID 2>/dev/null
        echo -e "${GREEN}✓ React frontend stopped (port 5173)${NC}"
    else
        echo -e "${YELLOW}⚠ Port 5173 is in use by another application, skipping${NC}"
    fi
else
    echo "React frontend not running on port 5173"
fi

# Check for orphaned processes specific to this project
echo ""
echo "Checking for orphaned processes in this project..."

# Kill Django processes only from this project
for PID in $(pgrep -f "manage.py runserver"); do
    if ps -p $PID -o command= | grep -q "$PROJECT_DIR"; then
        kill -9 $PID 2>/dev/null
        echo -e "${GREEN}✓ Killed orphaned Django process (PID: $PID)${NC}"
    fi
done

# Kill uvicorn processes only from this project
for PID in $(pgrep -f "uvicorn main:app"); do
    if ps -p $PID -o command= | grep -q "$PROJECT_DIR"; then
        kill -9 $PID 2>/dev/null
        echo -e "${GREEN}✓ Killed orphaned FastAPI process (PID: $PID)${NC}"
    fi
done

# Kill Vite processes only from this project
for PID in $(pgrep -f "vite"); do
    if ps -p $PID -o command= | grep -q "$PROJECT_DIR"; then
        kill -9 $PID 2>/dev/null
        echo -e "${GREEN}✓ Killed orphaned Vite process (PID: $PID)${NC}"
    fi
done


echo -e "${GREEN}✓ All servers stopped${NC}"
