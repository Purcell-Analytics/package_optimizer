# New Project Setup Template
## Step-by-Step Guide to Clone This Tech Stack

Follow this guide to create a new project using the React + FastAPI + Django + PostgreSQL stack.

---

## Prerequisites

Install these tools before starting:

```bash
# Required
- Python 3.11+ or 3.12
- Node.js 18+
- Docker & Docker Compose
- Git

# Optional but recommended
- PostgreSQL (for local DB without Docker)
- Visual Studio Code or PyCharm
```

---

## Step-by-Step Setup

### Phase 1: Project Initialization (15 minutes)

#### 1.1 Create Project Structure

```bash
# Create project directory
mkdir my-new-project
cd my-new-project

# Initialize git
git init

# Create directory structure
mkdir -p backend/my_app
mkdir -p api
mkdir -p frontend/src
mkdir -p scripts
mkdir -p deployment
mkdir -p docs
```

#### 1.2 Create .gitignore

```bash
cat > .gitignore << 'EOF'
# Python
__pycache__/
*.py[cod]
*$py.class
venv/
env/
*.so
.Python
db.sqlite3

# Node
node_modules/
npm-debug.log
.npm

# Environment
.env
.env.local
.env.production

# IDE
.vscode/
.idea/
*.swp

# OS
.DS_Store
Thumbs.db

# Logs
*.log
django.log
fastapi.log
frontend.log

# Build
dist/
build/
*.egg-info/
EOF
```

---

### Phase 2: Backend Setup (Django) (20 minutes)

#### 2.1 Initialize Django Project

```bash
# Create virtual environment
python3 -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate

# Install Django
pip install Django djangorestframework

# Create Django project
cd backend
django-admin startproject my_project .
python manage.py startapp my_app

cd ..
```

#### 2.2 Configure Django Settings

**File: `backend/my_project/settings.py`**

```python
# Add to INSTALLED_APPS
INSTALLED_APPS = [
    'django.contrib.admin',
    'django.contrib.auth',
    'django.contrib.contenttypes',
    'django.contrib.sessions',
    'django.contrib.messages',
    'django.contrib.staticfiles',
    'my_app',  # Your app
]

# Add after DATABASES
import dj_database_url
from decouple import config

DATABASE_URL = config(
    'DATABASE_URL',
    default=f'sqlite:///{BASE_DIR / "db.sqlite3"}'
)

DATABASES = {
    'default': dj_database_url.parse(DATABASE_URL, conn_max_age=600)
}

# Add at the end
ALLOWED_HOSTS = config(
    'ALLOWED_HOSTS',
    default='localhost,127.0.0.1',
    cast=lambda v: [s.strip() for s in v.split(',')]
)
```

#### 2.3 Create First Django Model

**File: `backend/my_app/models.py`**

```python
from django.db import models
import uuid

class Item(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    name = models.CharField(max_length=255)
    description = models.TextField(blank=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'items'
        ordering = ['-created_at']

    def __str__(self):
        return self.name
```

**File: `backend/my_app/admin.py`**

```python
from django.contrib import admin
from .models import Item

@admin.register(Item)
class ItemAdmin(admin.ModelAdmin):
    list_display = ['name', 'created_at']
    search_fields = ['name']
```

#### 2.4 Run Initial Migrations

```bash
cd backend
python manage.py makemigrations
python manage.py migrate
python manage.py createsuperuser  # Create admin user
cd ..
```

---

### Phase 3: API Layer Setup (FastAPI) (15 minutes)

#### 3.1 Install FastAPI Dependencies

```bash
pip install fastapi uvicorn pydantic
```

#### 3.2 Create FastAPI Application

**File: `api/main.py`**

```python
"""
FastAPI Application
"""
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field
from typing import List
import os
import sys
import django

# Django setup
backend_path = os.path.join(os.path.dirname(os.path.dirname(__file__)), 'backend')
sys.path.insert(0, backend_path)
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'my_project.settings')
django.setup()

from my_app.models import Item as DjangoItem

app = FastAPI(
    title="My API",
    description="API for my application",
    version="1.0.0"
)

# CORS configuration
app.add_middleware(
    CORSMiddleware,
    allow_origins=[
        "http://localhost:5173",
        "http://localhost:3000",
    ],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Pydantic Models
class ItemInput(BaseModel):
    name: str = Field(..., min_length=1)
    description: str = ""

class ItemOutput(BaseModel):
    id: str
    name: str
    description: str
    created_at: str
    updated_at: str

# Routes
@app.get("/")
async def root():
    return {
        "message": "API is running",
        "version": "1.0.0"
    }

@app.get("/items/", response_model=List[ItemOutput])
async def list_items():
    """Get all items"""
    items = DjangoItem.objects.all()
    return [
        ItemOutput(
            id=str(item.id),
            name=item.name,
            description=item.description,
            created_at=item.created_at.isoformat(),
            updated_at=item.updated_at.isoformat()
        )
        for item in items
    ]

@app.post("/items/", response_model=ItemOutput)
async def create_item(item: ItemInput):
    """Create a new item"""
    django_item = DjangoItem.objects.create(
        name=item.name,
        description=item.description
    )
    return ItemOutput(
        id=str(django_item.id),
        name=django_item.name,
        description=django_item.description,
        created_at=django_item.created_at.isoformat(),
        updated_at=django_item.updated_at.isoformat()
    )

@app.get("/items/{item_id}/", response_model=ItemOutput)
async def get_item(item_id: str):
    """Get a specific item"""
    try:
        item = DjangoItem.objects.get(id=item_id)
        return ItemOutput(
            id=str(item.id),
            name=item.name,
            description=item.description,
            created_at=item.created_at.isoformat(),
            updated_at=item.updated_at.isoformat()
        )
    except DjangoItem.DoesNotExist:
        raise HTTPException(status_code=404, detail="Item not found")

@app.delete("/items/{item_id}/")
async def delete_item(item_id: str):
    """Delete an item"""
    try:
        item = DjangoItem.objects.get(id=item_id)
        item.delete()
        return {"message": "Item deleted"}
    except DjangoItem.DoesNotExist:
        raise HTTPException(status_code=404, detail="Item not found")

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
```

---

### Phase 4: Frontend Setup (React + TypeScript + Vite) (20 minutes)

#### 4.1 Initialize React Project

```bash
# Create Vite project
cd frontend
npm create vite@latest . -- --template react-ts

# Install dependencies
npm install

# Install additional packages
npm install axios
npm install -D tailwindcss postcss autoprefixer
npx tailwindcss init -p
```

#### 4.2 Configure Tailwind

**File: `frontend/tailwind.config.js`**

```javascript
/** @type {import('tailwindcss').Config} */
export default {
  content: [
    "./index.html",
    "./src/**/*.{js,ts,jsx,tsx}",
  ],
  theme: {
    extend: {},
  },
  plugins: [],
}
```

**File: `frontend/src/index.css`**

```css
@tailwind base;
@tailwind components;
@tailwind utilities;
```

#### 4.3 Create TypeScript Types

**File: `frontend/src/types.ts`**

```typescript
export interface Item {
  id: string;
  name: string;
  description: string;
  created_at: string;
  updated_at: string;
}

export interface ItemInput {
  name: string;
  description: string;
}
```

#### 4.4 Create API Client

**File: `frontend/src/api.ts`**

```typescript
import axios from 'axios';
import type { Item, ItemInput } from './types';

const API_BASE_URL = import.meta.env.VITE_API_URL || 'http://localhost:8000';

const apiClient = axios.create({
  baseURL: API_BASE_URL,
  headers: {
    'Content-Type': 'application/json',
  },
});

export const api = {
  getItems: async (): Promise<Item[]> => {
    const response = await apiClient.get('/items/');
    return response.data;
  },

  createItem: async (item: ItemInput): Promise<Item> => {
    const response = await apiClient.post('/items/', item);
    return response.data;
  },

  deleteItem: async (id: string): Promise<void> => {
    await apiClient.delete(`/items/${id}/`);
  },
};
```

#### 4.5 Create Basic Component

**File: `frontend/src/App.tsx`**

```typescript
import { useState, useEffect } from 'react';
import { api } from './api';
import type { Item, ItemInput } from './types';
import './index.css';

function App() {
  const [items, setItems] = useState<Item[]>([]);
  const [loading, setLoading] = useState(false);

  useEffect(() => {
    loadItems();
  }, []);

  const loadItems = async () => {
    setLoading(true);
    try {
      const data = await api.getItems();
      setItems(data);
    } catch (error) {
      console.error('Error loading items:', error);
    } finally {
      setLoading(false);
    }
  };

  const handleCreate = async () => {
    const newItem: ItemInput = {
      name: 'New Item',
      description: 'Description'
    };

    try {
      await api.createItem(newItem);
      loadItems();
    } catch (error) {
      console.error('Error creating item:', error);
    }
  };

  return (
    <div className="min-h-screen bg-gray-50 p-8">
      <div className="max-w-4xl mx-auto">
        <h1 className="text-4xl font-bold mb-8">My Application</h1>

        <button
          onClick={handleCreate}
          className="mb-4 px-4 py-2 bg-blue-600 text-white rounded hover:bg-blue-700"
        >
          Add Item
        </button>

        {loading ? (
          <p>Loading...</p>
        ) : (
          <div className="space-y-2">
            {items.map((item) => (
              <div key={item.id} className="bg-white p-4 rounded shadow">
                <h3 className="font-bold">{item.name}</h3>
                <p className="text-gray-600">{item.description}</p>
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}

export default App;
```

---

### Phase 5: Docker Configuration (15 minutes)

#### 5.1 Create requirements.txt

```bash
cat > requirements.txt << 'EOF'
Django>=4.2,<5.0
djangorestframework>=3.14.0
fastapi>=0.104.0
uvicorn[standard]>=0.24.0
psycopg2-binary>=2.9.0
dj-database-url>=2.1.0
pydantic>=2.4.0
python-decouple>=3.8
gunicorn>=21.2.0
EOF
```

#### 5.2 Create Dockerfile

Copy from `02-DOCKER-DEPLOYMENT.md` or reference the existing Dockerfile.

#### 5.3 Create docker-compose.yml files

Copy both `docker-compose.yml` and `docker-compose.prod.yml` from the template project.

---

### Phase 6: Environment Configuration (10 minutes)

**`.env.example`:**
```env
DEBUG=True
SECRET_KEY=dev-secret-key
DB_PASSWORD=postgres123
DATABASE_URL=sqlite:///backend/db.sqlite3
ALLOWED_HOSTS=localhost,127.0.0.1
DOMAIN=localhost
```

**`frontend/.env`:**
```env
VITE_API_URL=http://localhost:8000
```

---

### Phase 7: Test the Stack (5 minutes)

#### 7.1 Manual Test (Without Docker)

```bash
# Terminal 1: Django
cd backend
python manage.py runserver 8001

# Terminal 2: FastAPI
cd api
uvicorn main:app --reload --port 8000

# Terminal 3: Frontend
cd frontend
npm run dev
```

Visit: http://localhost:5173

#### 7.2 Docker Test

```bash
# Build and run
docker compose up --build

# Visit
http://localhost
```

---

## Deployment Checklist

When ready to deploy:

- [ ] Set strong SECRET_KEY
- [ ] Set strong DB_PASSWORD
- [ ] Update ALLOWED_HOSTS
- [ ] Set DEBUG=False
- [ ] Build frontend: `npm run build`
- [ ] Test with `docker-compose.prod.yml`
- [ ] Set up host Nginx
- [ ] Configure SSL with Certbot
- [ ] Set up backups

---

## Project Structure Result

```
my-new-project/
├── api/
│   └── main.py
├── backend/
│   ├── my_app/
│   │   ├── models.py
│   │   ├── admin.py
│   │   └── migrations/
│   ├── my_project/
│   │   └── settings.py
│   └── manage.py
├── frontend/
│   ├── src/
│   │   ├── App.tsx
│   │   ├── api.ts
│   │   ├── types.ts
│   │   └── index.css
│   ├── package.json
│   └── vite.config.ts
├── scripts/
├── deployment/
├── docs/
├── requirements.txt
├── Dockerfile
├── docker-compose.yml
├── docker-compose.prod.yml
├── .env.example
└── .gitignore
```

---

## Next Steps

1. **Customize Models** - Add your business logic
2. **Expand API** - Add more endpoints
3. **Build UI** - Create React components
4. **Add Tests** - pytest for backend, Jest for frontend
5. **Deploy** - Follow production deployment guide

---

**Congratulations! You now have a production-ready full-stack application!** 🎉

Refer back to the other template documents for detailed information on each layer.
