# PackageSorter

A full-stack package classification and sorting system built with React, FastAPI, and Django.

## Overview

PackageSorter classifies packages into three categories based on their dimensions and weight:

- **STANDARD**: Packages that can be handled automatically (not bulky and not heavy)
- **SPECIAL**: Packages requiring manual handling (bulky OR heavy, but not both)
- **REJECTED**: Packages that cannot be processed (both bulky AND heavy)

### Classification Rules

**Bulky Package**: A package is considered bulky if:
- Its volume (Width × Height × Length) ≥ 1,000,000 cm³, OR
- Any dimension (height, width, or length) ≥ 150 cm

**Heavy Package**: A package is considered heavy if:
- Its weight ≥ 20 kg

## Architecture

### 3-Layer Stack

```
┌─────────────────────────────────────┐
│  Frontend (React + TypeScript)      │
│  Port: 5173                          │
│  - Form for package entry            │
│  - JSON file upload                  │
│  - Results table with classification │
└─────────────────────────────────────┘
              ↓
┌─────────────────────────────────────┐
│  API Layer (FastAPI)                 │
│  Port: 8000                          │
│  - /packages/sort/ endpoint          │
│  - /packages/ CRUD endpoints         │
│  - Django ORM integration            │
└─────────────────────────────────────┘
              ↓
┌─────────────────────────────────────┐
│  Backend (Django + PostgreSQL)       │
│  Port: 8001                          │
│  - Package model                     │
│  - Admin interface                   │
│  - Database persistence              │
└─────────────────────────────────────┘
```

## Quick Start

### Prerequisites

- Python 3.11+ or Python 3.12
- Node.js 18+ and npm
- PostgreSQL (optional - SQLite used by default)

### Installation & Running

1. **Clone and navigate to the project:**
   ```bash
   cd package_optimizer
   ```

2. **Start all services:**
   ```bash
   ./start.sh
   ```

   This script will:
   - Create and activate a Python virtual environment
   - Install Python dependencies
   - Run Django migrations
   - Start Django backend (port 8001)
   - Start FastAPI server (port 8000)
   - Install frontend dependencies
   - Start React development server (port 5173)

3. **Access the application:**
   - **Frontend**: http://localhost:5173
   - **FastAPI Docs**: http://localhost:8000/docs
   - **Django Admin**: http://localhost:8001/admin

### Management Commands

```bash
# Check service status
./status.sh

# Stop all services
./stop.sh

# Restart services
./stop.sh && ./start.sh
```

## Features

### Frontend (React + TypeScript + Vite + Tailwind CSS)

- **Manual Entry**: Add packages one at a time using the form
- **Bulk Upload**: Upload JSON file with multiple packages
- **Real-time Classification**: See packages classified as STANDARD, SPECIAL, or REJECTED
- **Visual Dashboard**: Summary cards showing counts for each category
- **Responsive Design**: Mobile-friendly interface with Tailwind CSS

### API Endpoints

#### POST `/packages/sort/`
Classify and sort packages based on dimensions and weight.

**Request:**
```json
{
  "packages": [
    {
      "name": "Small Box",
      "height": 10,
      "width": 10,
      "length": 10,
      "weight": 5
    }
  ]
}
```

**Response:**
```json
{
  "packages": [
    {
      "name": "Small Box",
      "height": 10,
      "width": 10,
      "length": 10,
      "weight": 5,
      "volume": 1000,
      "category": "STANDARD",
      "isBulky": false,
      "isHeavy": false
    }
  ]
}
```

#### CRUD Operations

- `GET /packages/` - List all packages
- `POST /packages/` - Create a new package
- `GET /packages/{package_id}/` - Get specific package
- `PUT /packages/{package_id}/` - Update package
- `DELETE /packages/{package_id}/` - Delete package

## Testing

### Sample Data

Use the included `sample_packages.json` file to test the application:

```bash
# The file contains 6 sample packages:
# - Small Box (STANDARD)
# - Heavy Box (SPECIAL - heavy only)
# - Bulky Box (SPECIAL - bulky by dimension)
# - Rejected Package (REJECTED - both bulky and heavy)
# - Large Volume (SPECIAL - bulky by volume)
# - Medium Standard (STANDARD)
```

### Manual Testing

1. Open http://localhost:5173
2. Upload `sample_packages.json` or enter packages manually
3. Click "Sort & Classify Packages"
4. View the classification results

### API Testing

Visit http://localhost:8000/docs for interactive API documentation (Swagger UI).

## Project Structure

```
package_optimizer/
├── frontend/              # React + TypeScript + Vite
│   ├── src/
│   │   ├── App.tsx       # Main application component
│   │   ├── api.ts        # API client
│   │   ├── types.ts      # TypeScript interfaces
│   │   └── index.css     # Tailwind CSS
│   ├── package.json
│   └── vite.config.ts
│
├── api/                   # FastAPI layer
│   └── main.py           # API endpoints and logic
│
├── backend/               # Django backend
│   ├── core/             # Core app
│   │   ├── models.py     # Package model
│   │   └── admin.py      # Admin configuration
│   ├── thoughtful/       # Django project
│   │   └── settings.py
│   └── manage.py
│
├── requirements.txt       # Python dependencies
├── sample_packages.json  # Test data
├── start.sh              # Startup script
├── stop.sh               # Shutdown script
├── status.sh             # Status checker
└── README.md             # This file
```

## Dependencies

### Backend (Python)
- Django 4.2+
- Django REST Framework
- FastAPI
- Uvicorn
- Pydantic
- psycopg2-binary

### Frontend (Node.js)
- React 18
- TypeScript
- Vite
- Tailwind CSS
- Axios

## Development

### Adding New Features

1. **Backend Model Changes**: Update `backend/core/models.py` and run migrations
2. **API Endpoints**: Add routes in `api/main.py`
3. **Frontend Components**: Modify `frontend/src/App.tsx`

### Environment Variables

Create a `.env` file in the root directory:

```bash
DEBUG=True
DJANGO_SETTINGS_MODULE=thoughtful.settings
SECRET_KEY=your-secret-key-here
DATABASE_URL=postgres://user:pass@localhost:5432/dbname
```

## Troubleshooting

### Ports Already in Use
```bash
./stop.sh  # Kill any existing processes
./start.sh # Restart
```

### Frontend Not Loading
Check `frontend.log` for errors:
```bash
tail -f frontend.log
```

### API Errors
Check `fastapi.log`:
```bash
tail -f fastapi.log
```

### Django Issues
Check `django.log`:
```bash
tail -f django.log
```

## License

MIT License - Feel free to use this project for your own purposes.

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.
