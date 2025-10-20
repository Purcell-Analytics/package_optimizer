# PackageSorter - Quick Reference

## 🚀 Quick Commands

```bash
./scripts/start.sh      # Start all services
./scripts/stop.sh       # Stop all services
./scripts/status.sh     # Check service status
./scripts/init_db.sh    # Initialize database with admin user
python scripts/test_api.py  # Test the API
```

## 🌐 URLs

| Service | URL |
|---------|-----|
| **App** | http://localhost:5173 |
| **API Docs** | http://localhost:8000/docs |
| **Django Admin** | http://localhost:8001/admin |

## 📦 Package Classification Rules

### Bulky Package
- Volume ≥ 1,000,000 cm³ **OR**
- Any dimension ≥ 150 cm

### Heavy Package
- Weight ≥ 20 kg

### Categories
| Category | Condition | Handling |
|----------|-----------|----------|
| **STANDARD** | Not bulky AND not heavy | Automated |
| **SPECIAL** | Bulky OR heavy (not both) | Manual |
| **REJECTED** | Bulky AND heavy | Cannot process |

## 🔧 Common Tasks

### Add a Package via UI
1. Go to http://localhost:5173
2. Fill form → Add Package
3. Click "Sort & Classify Packages"

### Upload JSON
1. Go to http://localhost:5173
2. Click "Choose File"
3. Select `sample_packages.json`
4. Click "Sort & Classify Packages"

### Test API with curl
```bash
curl -X POST http://localhost:8000/packages/sort/ \
  -H "Content-Type: application/json" \
  -d '{
    "packages": [
      {"name": "Box1", "height": 10, "width": 10, "length": 10, "weight": 5}
    ]
  }'
```

## 📊 Example Classifications

```
Small Box (30×30×30 cm, 10 kg)
├─ Volume: 27,000 cm³ ✓
├─ Max dimension: 30 cm ✓
├─ Weight: 10 kg ✓
└─ Result: STANDARD ✅

Heavy Box (50×50×50 cm, 25 kg)
├─ Volume: 125,000 cm³ ✓
├─ Max dimension: 50 cm ✓
├─ Weight: 25 kg ⚠️  (≥ 20 kg)
└─ Result: SPECIAL ⚠️

Tall Box (160×50×50 cm, 15 kg)
├─ Volume: 400,000 cm³ ✓
├─ Max dimension: 160 cm ⚠️  (≥ 150 cm)
├─ Weight: 15 kg ✓
└─ Result: SPECIAL ⚠️

Rejected Box (200×100×100 cm, 30 kg)
├─ Volume: 2,000,000 cm³ ❌ (≥ 1M)
├─ Max dimension: 200 cm ❌ (≥ 150 cm)
├─ Weight: 30 kg ❌ (≥ 20 kg)
└─ Result: REJECTED ❌
```

## 🐛 Troubleshooting

```bash
# Ports busy?
./scripts/stop.sh && ./scripts/start.sh

# Check logs
tail -f django.log
tail -f fastapi.log
tail -f frontend.log

# Reset database (SQLite)
rm backend/db.sqlite3
cd backend && python manage.py migrate

# Frontend issues
cd frontend
rm -rf node_modules
npm install
```

## 📁 Project Structure

```
package_optimizer/
├── frontend/          # React app (port 5173)
├── api/               # FastAPI (port 8000)
├── backend/           # Django (port 8001)
├── scripts/           # Management scripts
│   ├── start.sh
│   ├── stop.sh
│   ├── status.sh
│   └── test_api.py
├── docs/              # Documentation
└── sample_packages.json  # Test data
```

## 🔐 Default Admin Credentials

After running `./scripts/init_db.sh`:
- **Username**: admin
- **Password**: admin123
- **URL**: http://localhost:8001/admin

## 📚 Full Documentation

- `README.md` - Complete project overview
- `GETTING_STARTED.md` - Detailed setup guide
- API Docs - http://localhost:8000/docs (when running)
