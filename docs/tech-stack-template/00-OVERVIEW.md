# Full-Stack Architecture Template
## React + FastAPI + Django + PostgreSQL + Docker

This document serves as a reusable blueprint for building production-ready full-stack applications using this modern tech stack.

---

## Architecture Overview

### The 3-Layer Pattern

```
┌─────────────────────────────────────────────┐
│  FRONTEND LAYER                             │
│  React 19 + TypeScript + Vite              │
│  Port: 5173 (dev) / 80,443 (prod)          │
│  ─────────────────────────────────────────  │
│  • User Interface & Interactions            │
│  • Client-side state management             │
│  • API consumption via Axios                │
│  • Build output: Static files               │
└─────────────────────────────────────────────┘
                    ↓ HTTP/REST API
┌─────────────────────────────────────────────┐
│  API LAYER                                  │
│  FastAPI + Pydantic + Uvicorn              │
│  Port: 8000 (dev) / 8020 (prod)            │
│  ─────────────────────────────────────────  │
│  • REST API endpoints                       │
│  • Business logic & validation              │
│  • Django ORM integration                   │
│  • Auto-generated API docs (Swagger)        │
└─────────────────────────────────────────────┘
                    ↓ Django ORM
┌─────────────────────────────────────────────┐
│  BACKEND LAYER                              │
│  Django 4.2 + PostgreSQL                   │
│  Port: 8001 (dev) / 8021 (prod)            │
│  ─────────────────────────────────────────  │
│  • Data models & ORM                        │
│  • Database migrations                      │
│  • Admin interface                          │
│  • Authentication & permissions             │
└─────────────────────────────────────────────┘
```

---

## Why This Architecture?

### Separation of Concerns
- **Frontend**: Pure UI/UX, no backend logic
- **API Layer**: Business logic, isolated and testable
- **Backend**: Data persistence and management

### Scalability
- Each layer can scale independently
- Stateless API layer enables horizontal scaling
- Database layer can be optimized separately

### Developer Experience
- **FastAPI**: Modern, fast, auto-documented APIs
- **Django**: Mature ORM, admin interface, migrations
- **React**: Component-based UI with hot reload
- **TypeScript**: Type safety across the stack

### Performance
- FastAPI's async capabilities (~10k+ req/s)
- Vite's lightning-fast dev server and builds
- PostgreSQL's production-grade reliability
- Nginx reverse proxy for static file serving

---

## Tech Stack Components

### Frontend Stack
```
React 19           → UI library with latest features
TypeScript 5.9     → Type-safe JavaScript
Vite 7            → Build tool & dev server (HMR <50ms)
Tailwind CSS 3     → Utility-first styling
Axios             → HTTP client for API calls
```

### API Layer Stack
```
FastAPI 0.104+     → Modern async Python web framework
Pydantic 2         → Data validation via type hints
Uvicorn           → Lightning-fast ASGI server
```

### Backend Stack
```
Django 4.2         → Web framework & ORM
PostgreSQL 15      → Production database
psycopg2          → PostgreSQL adapter
```

### DevOps Stack
```
Docker            → Containerization
Docker Compose     → Multi-container orchestration
Nginx             → Reverse proxy & static files
Gunicorn          → Production WSGI server (Django)
```

---

## Data Flow Example

### Creating a Resource

```
User Action (Frontend)
    ↓
    React Component calls API
    ↓
    POST /api/resource/
    ↓
    FastAPI receives request
    ↓
    Pydantic validates data
    ↓
    Business logic executes
    ↓
    Django ORM creates database record
    ↓
    PostgreSQL stores data
    ↓
    Response flows back up the stack
    ↓
    Frontend updates UI
```

### Reading Resources

```
Page Load (Frontend)
    ↓
    React useEffect hook
    ↓
    GET /api/resources/
    ↓
    FastAPI queries Django ORM
    ↓
    PostgreSQL returns data
    ↓
    FastAPI serializes to JSON
    ↓
    React renders components
```

---

## Key Design Patterns

### 1. API-First Design
- Frontend only communicates via REST API
- No direct database access from frontend
- Clear contract between layers (OpenAPI spec)

### 2. Type Safety Throughout
- TypeScript interfaces match Pydantic models
- Django models define database schema
- End-to-end type checking

### 3. Environment-Based Configuration
- `.env` files for different environments
- Docker Compose profiles for dev/prod
- No hardcoded credentials

### 4. Stateless API Layer
- No session storage in FastAPI
- JWT tokens for authentication (optional)
- Enables horizontal scaling

---

## File Organization Pattern

```
project_root/
├── frontend/              # React application
│   ├── src/
│   │   ├── api.ts        # API client
│   │   ├── types.ts      # TypeScript interfaces
│   │   └── components/   # React components
│   ├── package.json
│   └── vite.config.ts
│
├── api/                   # FastAPI application
│   └── main.py           # API routes & logic
│
├── backend/               # Django application
│   ├── {app_name}/       # Django app
│   │   ├── models.py     # Database models
│   │   ├── admin.py      # Admin interface
│   │   └── migrations/   # Database migrations
│   ├── {project}/        # Django project
│   │   └── settings.py   # Configuration
│   └── manage.py
│
├── scripts/               # Utility scripts
├── deployment/            # Deployment configs
├── requirements.txt       # Python dependencies
├── docker-compose.yml     # Development
└── docker-compose.prod.yml # Production
```

---

## Development vs Production

### Development
- All ports exposed for easy access
- Hot reload on all layers
- SQLite for quick setup (optional)
- Nginx in Docker (optional)
- Verbose logging

### Production
- Backend ports on localhost only
- Nginx on host server
- PostgreSQL in Docker
- SSL via Let's Encrypt
- Optimized builds

---

## When to Use This Stack

### ✅ Perfect For:
- Data-driven applications
- Admin dashboards with CRUD operations
- API-first applications
- Applications needing rapid development
- Projects requiring scalability
- Multi-environment deployments (dev/staging/prod)

### ⚠️ Consider Alternatives For:
- Simple static websites (use Next.js or Gatsby)
- Real-time applications (add WebSocket support)
- Microservices architecture (split into multiple services)
- Serverless requirements (use AWS Lambda + API Gateway)

---

## Quick Start Checklist

When starting a new project with this stack:

1. **Define Your Data Models** (Django)
   - Plan your database schema
   - Create Django models
   - Run migrations

2. **Build Your API** (FastAPI)
   - Define Pydantic models
   - Create API endpoints
   - Integrate with Django ORM

3. **Create Your Frontend** (React)
   - Design component hierarchy
   - Create TypeScript interfaces
   - Build API client

4. **Set Up Docker**
   - Configure docker-compose.yml
   - Create Dockerfile
   - Test locally

5. **Deploy**
   - Set up production environment
   - Configure Nginx
   - Set up SSL
   - Deploy with Docker

---

## Next Steps

Refer to the following documents for detailed implementation:

- **[01-TECH-STACK-INTEGRATION.md](01-TECH-STACK-INTEGRATION.md)** - How components integrate
- **[02-DATABASE-PATTERNS.md](02-DATABASE-PATTERNS.md)** - Database design & ORM usage
- **[03-API-DESIGN-PATTERNS.md](03-API-DESIGN-PATTERNS.md)** - API architecture
- **[04-DOCKER-DEPLOYMENT.md](04-DOCKER-DEPLOYMENT.md)** - Containerization strategy
- **[05-NEW-PROJECT-TEMPLATE.md](05-NEW-PROJECT-TEMPLATE.md)** - Step-by-step new project guide

---

**This architecture has been production-tested and is ready for your next project!** 🚀
