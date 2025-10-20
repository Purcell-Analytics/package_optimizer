# Tech Stack Integration Guide
## How React, FastAPI, Django & PostgreSQL Connect

This document explains exactly how each layer integrates and communicates in the stack.

---

## Integration Overview

```
┌──────────────┐    HTTP/REST    ┌──────────────┐    Django ORM    ┌──────────────┐
│   React      │  ────────────>  │   FastAPI    │  ────────────>   │  PostgreSQL  │
│  (Frontend)  │  <────────────  │  (API Layer) │  <────────────   │  (Database)  │
└──────────────┘    JSON         └──────────────┘    SQL Queries   └──────────────┘
                                          │
                                          │ imports
                                          ↓
                                  ┌──────────────┐
                                  │    Django    │
                                  │   (Backend)  │
                                  └──────────────┘
```

---

## Layer 1 → Layer 2: React to FastAPI

### Frontend API Client Setup

**File: `frontend/src/api.ts`**

```typescript
import axios from 'axios';

// Environment-based API URL
const API_BASE_URL = import.meta.env.VITE_API_URL ||
  (import.meta.env.PROD ? '' : 'http://localhost:8000');

// Create axios instance
const apiClient = axios.create({
  baseURL: API_BASE_URL,
  headers: {
    'Content-Type': 'application/json',
  },
});

// Example API functions
export const api = {
  // GET request
  getResources: async (): Promise<Resource[]> => {
    const response = await apiClient.get('/resources/');
    return response.data;
  },

  // POST request
  createResource: async (data: ResourceInput): Promise<Resource> => {
    const response = await apiClient.post('/resources/', data);
    return response.data;
  },
};
```

### Key Integration Points:

**Environment Variables:**
```env
# .env or .env.local
VITE_API_URL=http://localhost:8000
```

**CORS Configuration (FastAPI):**
```python
from fastapi.middleware.cors import CORSMiddleware

app.add_middleware(
    CORSMiddleware,
    allow_origins=[
        "http://localhost:5173",  # Vite dev
        "http://localhost:3000",  # Alternative
        "https://your-domain.com"  # Production
    ],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)
```

**TypeScript Interfaces:**
```typescript
// Match your Pydantic models
export interface Resource {
  id: string;
  name: string;
  created_at: string;
}

export interface ResourceInput {
  name: string;
}
```

---

## Layer 2 → Layer 3: FastAPI to Django

### Setting Up Django in FastAPI

**File: `api/main.py`**

```python
import os
import sys
import django

# Add Django backend to Python path
backend_path = os.path.join(os.path.dirname(os.path.dirname(__file__)), 'backend')
sys.path.insert(0, backend_path)

# Configure Django settings
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'your_project.settings')
django.setup()

# Now import Django models
from your_app.models import Resource as DjangoResource
```

### Using Django ORM in FastAPI

**Complete Example:**

```python
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
from typing import List
import django

# Django setup (as shown above)
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'your_project.settings')
django.setup()

from your_app.models import Resource as DjangoResource

app = FastAPI()

# Pydantic models (API contract)
class ResourceInput(BaseModel):
    name: str

class ResourceOutput(BaseModel):
    id: str
    name: str
    created_at: str

# CREATE
@app.post("/resources/", response_model=ResourceOutput)
async def create_resource(resource: ResourceInput):
    # Django ORM create
    django_obj = DjangoResource.objects.create(
        name=resource.name
    )

    return ResourceOutput(
        id=str(django_obj.id),
        name=django_obj.name,
        created_at=django_obj.created_at.isoformat()
    )

# READ
@app.get("/resources/", response_model=List[ResourceOutput])
async def list_resources():
    # Django ORM query
    resources = DjangoResource.objects.all()

    return [
        ResourceOutput(
            id=str(r.id),
            name=r.name,
            created_at=r.created_at.isoformat()
        )
        for r in resources
    ]

# UPDATE
@app.put("/resources/{resource_id}/", response_model=ResourceOutput)
async def update_resource(resource_id: str, resource: ResourceInput):
    try:
        django_obj = DjangoResource.objects.get(id=resource_id)
        django_obj.name = resource.name
        django_obj.save()

        return ResourceOutput(
            id=str(django_obj.id),
            name=django_obj.name,
            created_at=django_obj.created_at.isoformat()
        )
    except DjangoResource.DoesNotExist:
        raise HTTPException(status_code=404, detail="Resource not found")

# DELETE
@app.delete("/resources/{resource_id}/")
async def delete_resource(resource_id: str):
    try:
        django_obj = DjangoResource.objects.get(id=resource_id)
        django_obj.delete()
        return {"message": "Resource deleted"}
    except DjangoResource.DoesNotExist:
        raise HTTPException(status_code=404, detail="Resource not found")
```

---

## Layer 3 → Database: Django to PostgreSQL

### Django Model Definition

**File: `backend/your_app/models.py`**

```python
from django.db import models
import uuid

class Resource(models.Model):
    # Primary key
    id = models.UUIDField(
        primary_key=True,
        default=uuid.uuid4,
        editable=False
    )

    # Fields
    name = models.CharField(max_length=255)
    description = models.TextField(blank=True)

    # Metadata
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'resources'
        ordering = ['-created_at']

    def __str__(self):
        return f"{self.name} ({self.id})"
```

### Database Connection

**File: `backend/your_project/settings.py`**

```python
import dj_database_url
from decouple import config

# Database configuration
DATABASE_URL = config(
    'DATABASE_URL',
    default=f'sqlite:///{BASE_DIR / "db.sqlite3"}'
)

DATABASES = {
    'default': dj_database_url.parse(DATABASE_URL, conn_max_age=600)
}

# For PostgreSQL
# DATABASE_URL format:
# postgres://user:password@host:port/database
```

### Running Migrations

```bash
# Create migrations
cd backend
python manage.py makemigrations

# Apply migrations
python manage.py migrate

# View SQL that will be executed
python manage.py sqlmigrate your_app 0001
```

---

## Complete Data Flow Example

### Scenario: User creates a new resource

#### 1. Frontend (React)

```typescript
// Component
const CreateResourceForm = () => {
  const [name, setName] = useState('');

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();

    try {
      const newResource = await api.createResource({ name });
      console.log('Created:', newResource);
      // Update UI
    } catch (error) {
      console.error('Error:', error);
    }
  };

  return (
    <form onSubmit={handleSubmit}>
      <input value={name} onChange={(e) => setName(e.target.value)} />
      <button type="submit">Create</button>
    </form>
  );
};
```

#### 2. API Client

```typescript
// api.ts
export const api = {
  createResource: async (data: ResourceInput): Promise<Resource> => {
    const response = await axios.post(
      'http://localhost:8000/resources/',
      data
    );
    return response.data;
  },
};
```

#### 3. FastAPI Endpoint

```python
# api/main.py
@app.post("/resources/", response_model=ResourceOutput)
async def create_resource(resource: ResourceInput):
    # Pydantic validates input automatically

    # Create via Django ORM
    django_obj = DjangoResource.objects.create(
        name=resource.name
    )

    # Return serialized response
    return ResourceOutput(
        id=str(django_obj.id),
        name=django_obj.name,
        created_at=django_obj.created_at.isoformat()
    )
```

#### 4. Django ORM

```python
# Translates to SQL:
# INSERT INTO resources (id, name, created_at, updated_at)
# VALUES (uuid, 'Resource Name', NOW(), NOW())
# RETURNING id, name, created_at, updated_at
```

#### 5. PostgreSQL

```sql
-- Executes the INSERT
-- Returns the new row
-- Updates indexes
-- Commits transaction
```

#### 6. Response Flows Back

```
PostgreSQL → Django ORM → FastAPI → JSON → Axios → React
```

---

## Environment Configuration

### Development Setup

**`.env` (root directory):**
```env
DEBUG=True
DATABASE_URL=sqlite:///backend/db.sqlite3
SECRET_KEY=dev-secret-key
ALLOWED_HOSTS=localhost,127.0.0.1
```

**`frontend/.env`:**
```env
VITE_API_URL=http://localhost:8000
```

### Production Setup

**`.env.production`:**
```env
DEBUG=False
DATABASE_URL=postgres://user:pass@db:5432/dbname
SECRET_KEY=<generate-strong-key>
ALLOWED_HOSTS=your-domain.com,www.your-domain.com
```

---

## Error Handling Across Layers

### FastAPI Error Handling

```python
from fastapi import HTTPException

@app.post("/resources/")
async def create_resource(resource: ResourceInput):
    try:
        django_obj = DjangoResource.objects.create(name=resource.name)
        return {"id": str(django_obj.id)}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
```

### Frontend Error Handling

```typescript
try {
  const resource = await api.createResource({ name: 'Test' });
} catch (error) {
  if (axios.isAxiosError(error)) {
    console.error('API Error:', error.response?.data);
  }
}
```

---

## Authentication Flow (Optional Pattern)

### With JWT Tokens

```
1. User logs in → Frontend sends credentials
2. Django/FastAPI validates → Returns JWT token
3. Frontend stores token (localStorage/cookie)
4. All API requests include token in header:
   Authorization: Bearer <token>
5. FastAPI validates token on each request
6. Django user session maintained
```

**Implementation:**
```python
from fastapi import Header, HTTPException

async def verify_token(authorization: str = Header(None)):
    if not authorization:
        raise HTTPException(status_code=401)
    # Validate token logic here
    return user_id

@app.get("/protected/")
async def protected_route(user_id: str = Depends(verify_token)):
    # User is authenticated
    pass
```

---

## Key Takeaways

### ✅ Integration Best Practices

1. **Environment Variables** for all configuration
2. **Type Matching** between layers (TypeScript ↔ Pydantic ↔ Django)
3. **CORS** properly configured for your domains
4. **Error Handling** at each layer
5. **Consistent Naming** across the stack

### 🔄 Data Flow Pattern

```
User Input → Validation → Processing → Storage → Response
```

Each layer has a clear responsibility:
- **Frontend**: User interaction & display
- **FastAPI**: Business logic & validation
- **Django**: Data modeling & persistence
- **PostgreSQL**: Reliable storage

---

**Next:** [02-DATABASE-PATTERNS.md](02-DATABASE-PATTERNS.md) - Database design and ORM usage patterns
