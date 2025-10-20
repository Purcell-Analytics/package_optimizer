#!/bin/bash

# PackageSorter Application Startup Script
# This script starts Django backend, FastAPI API, and React frontend servers

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}📦 Starting PackageSorter Application...${NC}"
echo ""

# Function to check if a command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Determine which Python version to use
if command_exists python3.11; then
    PYTHON_CMD="python3.11"
elif command_exists python3.12; then
    PYTHON_CMD="python3.12"
else
    PYTHON_CMD="python3"
fi

# Function to kill processes on specific ports
cleanup_ports() {
    echo -e "${YELLOW}Cleaning up any existing processes...${NC}"

    # Kill process on port 8001 (Django backend)
    lsof -ti:8001 | xargs kill -9 2>/dev/null || true

    # Kill process on port 8000 (FastAPI)
    lsof -ti:8000 | xargs kill -9 2>/dev/null || true

    # Kill process on port 5173 (React frontend - Vite default)
    lsof -ti:5173 | xargs kill -9 2>/dev/null || true

    echo -e "${GREEN}✓ Ports cleaned${NC}"
}

# Function to handle script termination
cleanup() {
    echo ""
    echo -e "${YELLOW}Shutting down servers...${NC}"

    # Kill background processes
    jobs -p | xargs kill -9 2>/dev/null || true

    cleanup_ports

    echo -e "${GREEN}✓ Application stopped${NC}"
    exit 0
}

# Set up trap to handle Ctrl+C
trap cleanup INT TERM

# Check for required tools
echo -e "${YELLOW}Checking requirements...${NC}"

if ! command_exists $PYTHON_CMD; then
    echo -e "${RED}✗ Python 3 is not installed${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Using Python: $($PYTHON_CMD --version)${NC}"

if ! command_exists node; then
    echo -e "${RED}✗ Node.js is not installed${NC}"
    exit 1
fi

if ! command_exists npm; then
    echo -e "${RED}✗ npm is not installed${NC}"
    exit 1
fi

echo -e "${GREEN}✓ All requirements met${NC}"
echo ""

# Clean up any existing processes on our ports
cleanup_ports
echo ""

# Check if root virtual environment exists
if [ ! -d "venv" ]; then
    echo -e "${YELLOW}Creating Python virtual environment with $PYTHON_CMD...${NC}"
    $PYTHON_CMD -m venv venv
    echo -e "${GREEN}✓ Virtual environment created${NC}"
fi

# Activate virtual environment
echo -e "${YELLOW}Activating virtual environment...${NC}"
source venv/bin/activate

# Install all dependencies if needed
if ! python -c "import django" 2>/dev/null || ! python -c "import fastapi" 2>/dev/null; then
    echo -e "${YELLOW}Installing Python dependencies...${NC}"
    pip install -r requirements.txt -q 2>/dev/null || pip install -r requirements.txt
    echo -e "${GREEN}✓ Dependencies installed${NC}"
else
    echo -e "${GREEN}✓ Dependencies already installed${NC}"
fi

# Check for .env file
if [ ! -f ".env" ]; then
    if [ -f ".env.example" ]; then
        echo -e "${YELLOW}No .env file found. Creating from .env.example${NC}"
        cp .env.example .env
    else
        echo -e "${YELLOW}Warning: No .env file found${NC}"
        echo "The application will use default settings."
    fi
else
    echo -e "${GREEN}✓ Using existing .env file${NC}"
fi

echo ""

# Django Backend setup
echo -e "${YELLOW}Setting up Django backend...${NC}"
cd backend

# Run Django migrations
echo "Running Django migrations..."
python manage.py migrate --noinput 2>/dev/null || true

# Start Django backend server
echo -e "${GREEN}Starting Django backend server on http://localhost:8001${NC}"
python manage.py runserver 0.0.0.0:8001 > ../django.log 2>&1 &
DJANGO_PID=$!
cd ..

# Wait for Django to start
echo "Waiting for Django to start..."
for i in {1..30}; do
    if curl -s http://localhost:8001/admin > /dev/null 2>&1; then
        echo -e "${GREEN}✓ Django backend is running${NC}"
        break
    fi
    if [ $i -eq 30 ]; then
        echo -e "${RED}✗ Django failed to start. Check django.log for details${NC}"
        kill $DJANGO_PID 2>/dev/null || true
        exit 1
    fi
    sleep 1
done

echo ""

# FastAPI setup
echo -e "${YELLOW}Setting up FastAPI server...${NC}"
cd api

# Start FastAPI server
echo -e "${GREEN}Starting FastAPI server on http://localhost:8000${NC}"
uvicorn main:app --reload --host 0.0.0.0 --port 8000 > ../fastapi.log 2>&1 &
FASTAPI_PID=$!

cd ..

# Wait for FastAPI to start
echo "Waiting for FastAPI to start..."
for i in {1..30}; do
    if curl -s http://localhost:8000/ > /dev/null 2>&1; then
        echo -e "${GREEN}✓ FastAPI server is running${NC}"
        break
    fi
    if [ $i -eq 30 ]; then
        echo -e "${RED}✗ FastAPI failed to start. Check fastapi.log for details${NC}"
        kill $DJANGO_PID 2>/dev/null || true
        kill $FASTAPI_PID 2>/dev/null || true
        exit 1
    fi
    sleep 1
done

echo ""

# Frontend setup
echo -e "${YELLOW}Setting up frontend...${NC}"
cd frontend

# Install frontend dependencies if node_modules doesn't exist
if [ ! -d "node_modules" ]; then
    echo "Installing frontend dependencies..."
    npm install
else
    echo "Frontend dependencies already installed"
fi

# Check for frontend .env file
if [ ! -f ".env" ] && [ ! -f ".env.local" ]; then
    echo -e "${YELLOW}Creating default .env file for Vite...${NC}"
    cat > .env << EOF
VITE_API_URL=http://localhost:8000
VITE_DJANGO_URL=http://localhost:8001
VITE_SITE_NAME=PackageSorter
VITE_DEV_MODE=true
EOF
    echo -e "${GREEN}Created frontend/.env with default settings${NC}"
fi

# Start frontend server
echo -e "${GREEN}Starting Vite React frontend server...${NC}"
npm run dev > ../frontend.log 2>&1 &
FRONTEND_PID=$!

# Wait for frontend to start
echo "Waiting for frontend to start..."
for i in {1..45}; do
    if curl -s http://localhost:5173 > /dev/null 2>&1; then
        echo -e "${GREEN}✓ Frontend is running${NC}"
        break
    fi
    if [ $i -eq 45 ]; then
        echo -e "${RED}✗ Frontend failed to start. Check frontend.log for details${NC}"
        kill $DJANGO_PID 2>/dev/null || true
        kill $FASTAPI_PID 2>/dev/null || true
        kill $FRONTEND_PID 2>/dev/null || true
        exit 1
    fi
    sleep 1
done

echo ""
echo -e "${GREEN}═══════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}🎉 PackageSorter Application is running!${NC}"
echo -e "${GREEN}═══════════════════════════════════════════════════════${NC}"
echo ""
echo -e "React Frontend:   ${GREEN}http://localhost:5173${NC}"
echo -e "FastAPI:          ${GREEN}http://localhost:8000${NC}"
echo -e "API Docs:         ${GREEN}http://localhost:8000/docs${NC}"
echo -e "Django Backend:   ${GREEN}http://localhost:8001${NC}"
echo -e "Django Admin:     ${GREEN}http://localhost:8001/admin${NC}"
echo ""
echo -e "${YELLOW}Press Ctrl+C to stop all servers${NC}"
echo ""
echo -e "${YELLOW}Logs are being written to:${NC}"
echo "  - django.log"
echo "  - fastapi.log"
echo "  - frontend.log"
echo ""

# Keep script running and wait for interrupt
wait
