# Getting Started with PackageSorter

This guide will help you set up and run the PackageSorter application from scratch.

## Prerequisites

Before you begin, ensure you have the following installed:

- **Python 3.11 or 3.12** - [Download Python](https://www.python.org/downloads/)
- **Node.js 18+** - [Download Node.js](https://nodejs.org/)
- **npm** (comes with Node.js)
- **Git** (optional, for version control)

## Quick Start (5 minutes)

### 1. Clone or Navigate to Project

```bash
cd package_optimizer
```

### 2. Start the Application

The easiest way to get started is to run the start script:

```bash
./scripts/start.sh
```

This single command will:
- ✅ Create Python virtual environment
- ✅ Install all Python dependencies
- ✅ Run database migrations
- ✅ Start Django backend (port 8001)
- ✅ Start FastAPI server (port 8000)
- ✅ Install frontend dependencies
- ✅ Start React frontend (port 5173)

### 3. Access the Application

Once all services are running, open your browser:

- **Main App**: http://localhost:5173
- **API Docs**: http://localhost:8000/docs
- **Django Admin**: http://localhost:8001/admin

### 4. Optional: Initialize Admin User

If you want to access the Django Admin panel:

```bash
./scripts/init_db.sh
```

This creates an admin user:
- Username: `admin`
- Password: `admin123`

## Step-by-Step Setup (Detailed)

If you prefer to set up each component manually:

### Step 1: Set Up Python Environment

```bash
# Create virtual environment
python3 -m venv venv

# Activate virtual environment
source venv/bin/activate  # On macOS/Linux
# OR
venv\Scripts\activate  # On Windows

# Install Python dependencies
pip install -r requirements.txt
```

### Step 2: Configure Environment Variables

```bash
# Copy example environment file
cp .env.example .env

# Edit .env file if needed
# For development, SQLite is used by default (no PostgreSQL needed)
# To use PostgreSQL, uncomment and configure DATABASE_URL in .env
```

### Step 3: Set Up Database

```bash
# Navigate to backend
cd backend

# Run migrations
python manage.py migrate

# Create superuser (optional)
python manage.py createsuperuser

# Go back to root
cd ..
```

### Step 4: Start Backend Services

```bash
# Terminal 1: Start Django
cd backend
python manage.py runserver 8001

# Terminal 2: Start FastAPI
cd api
uvicorn main:app --reload --port 8000
```

### Step 5: Start Frontend

```bash
# Terminal 3: Start React frontend
cd frontend
npm install
npm run dev
```

## Using the Application

### 1. Manual Package Entry

1. Open http://localhost:5173
2. Fill in the form with package details:
   - Name (e.g., "Small Box")
   - Height, Width, Length (in cm)
   - Weight (in kg)
3. Click "Add Package"
4. Add more packages as needed
5. Click "Sort & Classify Packages"

### 2. Bulk Upload via JSON

1. Open http://localhost:5173
2. Click "Choose File" under "Or upload JSON file"
3. Select `sample_packages.json` (included in the project)
4. Click "Sort & Classify Packages"

### 3. Using the API Directly

```bash
# Test with curl
curl -X POST http://localhost:8000/packages/sort/ \
  -H "Content-Type: application/json" \
  -d '{
    "packages": [
      {
        "name": "Test Package",
        "height": 10,
        "width": 10,
        "length": 10,
        "weight": 5
      }
    ]
  }'

# Or use the test script
python scripts/test_api.py
```

### 4. Exploring the API

Visit http://localhost:8000/docs for interactive API documentation (Swagger UI).

## Understanding Package Classification

### Rules

**Bulky Package:**
- Volume ≥ 1,000,000 cm³ (e.g., 100×100×100 cm), OR
- Any dimension ≥ 150 cm

**Heavy Package:**
- Weight ≥ 20 kg

**Categories:**
- **STANDARD**: Not bulky AND not heavy → Automated handling
- **SPECIAL**: Bulky OR heavy (but not both) → Manual handling required
- **REJECTED**: Bulky AND heavy → Cannot be processed

### Examples

```json
// STANDARD Package
{
  "name": "Small Box",
  "height": 30,
  "width": 30,
  "length": 30,
  "weight": 10
}
// Volume: 27,000 cm³ (< 1M), Weight: 10kg (< 20kg)
// Result: STANDARD

// SPECIAL Package (Heavy)
{
  "name": "Heavy Box",
  "height": 50,
  "width": 50,
  "length": 50,
  "weight": 25
}
// Volume: 125,000 cm³ (< 1M), Weight: 25kg (≥ 20kg)
// Result: SPECIAL

// SPECIAL Package (Bulky by dimension)
{
  "name": "Tall Box",
  "height": 160,
  "width": 50,
  "length": 50,
  "weight": 15
}
// Max dimension: 160cm (≥ 150cm), Weight: 15kg (< 20kg)
// Result: SPECIAL

// REJECTED Package
{
  "name": "Large Heavy Box",
  "height": 200,
  "width": 100,
  "length": 100,
  "weight": 30
}
// Max dimension: 200cm (≥ 150cm), Weight: 30kg (≥ 20kg)
// Result: REJECTED
```

## Management Commands

```bash
# Check service status
./scripts/status.sh

# Stop all services
./scripts/stop.sh

# Restart services
./scripts/stop.sh && ./scripts/start.sh

# Initialize database with admin user
./scripts/init_db.sh

# Test API
python scripts/test_api.py
```

## Troubleshooting

### Port Already in Use

```bash
./scripts/stop.sh  # Kill any existing processes
./scripts/start.sh  # Restart
```

### Python Dependencies Issues

```bash
# Reinstall dependencies
source venv/bin/activate
pip install --upgrade pip
pip install -r requirements.txt --force-reinstall
```

### Frontend Build Issues

```bash
cd frontend
rm -rf node_modules package-lock.json
npm install
npm run dev
```

### Database Issues

```bash
# Reset database (SQLite)
rm backend/db.sqlite3
cd backend
python manage.py migrate
cd ..
```

### View Logs

```bash
# Watch all logs in real-time
tail -f django.log fastapi.log frontend.log

# Or individually
tail -f django.log
tail -f fastapi.log
tail -f frontend.log
```

## Development Tips

### Hot Reload

All three services support hot reload:
- **Frontend**: Vite automatically reloads on file changes
- **FastAPI**: Uvicorn's `--reload` flag enables auto-reload
- **Django**: `runserver` auto-reloads on Python file changes

### Making Changes

1. **Frontend Changes**: Edit files in `frontend/src/` - changes appear instantly
2. **API Changes**: Edit `api/main.py` - FastAPI auto-reloads
3. **Model Changes**: Edit `backend/core/models.py`, then run migrations:
   ```bash
   cd backend
   python manage.py makemigrations
   python manage.py migrate
   ```

### Testing

```bash
# Test API endpoint
python scripts/test_api.py

# Or use sample data
curl -X POST http://localhost:8000/packages/sort/ \
  -H "Content-Type: application/json" \
  --data @sample_packages.json
```

## Next Steps

1. **Customize the UI**: Edit `frontend/src/App.tsx`
2. **Add Features**: Modify `api/main.py` to add new endpoints
3. **Extend Models**: Update `backend/core/models.py` to add fields
4. **Deploy**: See deployment documentation for production setup

## Support

If you encounter issues:

1. Check the logs: `tail -f *.log`
2. Verify all services are running: `./scripts/status.sh`
3. Try restarting: `./scripts/stop.sh && ./scripts/start.sh`
4. Review the main README.md for more details

## Summary of URLs

| Service | URL | Purpose |
|---------|-----|---------|
| Frontend | http://localhost:5173 | Main application interface |
| FastAPI | http://localhost:8000 | REST API endpoints |
| API Docs | http://localhost:8000/docs | Interactive API documentation |
| Django | http://localhost:8001 | Django backend |
| Django Admin | http://localhost:8001/admin | Admin panel (requires login) |

Happy coding! 🚀
