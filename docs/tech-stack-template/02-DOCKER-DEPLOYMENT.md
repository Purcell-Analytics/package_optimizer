# Docker Deployment Strategy
## Containerizing React + FastAPI + Django + PostgreSQL

This guide explains the Dockerization strategy for the full stack, including development and production configurations.

---

## Docker Architecture

### Development Stack

```
┌─────────────────────────────────────────┐
│  Host Machine                            │
│  ┌──────────────────────────────────┐   │
│  │  Docker Compose Network          │   │
│  │                                   │   │
│  │  ┌─────────┐  ┌─────────┐        │   │
│  │  │  DB     │  │  WEB    │        │   │
│  │  │  5432   │◄─┤  8000   │        │   │
│  │  │         │  │  8001   │        │   │
│  │  └─────────┘  └─────────┘        │   │
│  │       ▲            ▲              │   │
│  │       │            │              │   │
│  │  ┌────┴────────────┴──┐           │   │
│  │  │  NGINX             │           │   │
│  │  │  80, 443           │           │   │
│  │  └────────────────────┘           │   │
│  └──────────────────────────────────┘   │
│           │                              │
│           └─────> Exposed ports          │
└─────────────────────────────────────────┘
```

### Production Stack

```
┌─────────────────────────────────────────┐
│  VPS / Cloud Server                      │
│  ┌──────────────────────────────────┐   │
│  │  Host Nginx (80, 443)            │   │
│  │  /var/www/app (static files)     │   │
│  └───────┬──────────────────────────┘   │
│          │ proxy to localhost           │
│  ┌───────▼──────────────────────────┐   │
│  │  Docker Compose Network          │   │
│  │                                   │   │
│  │  ┌─────────┐  ┌─────────┐        │   │
│  │  │  DB     │  │  WEB    │        │   │
│  │  │ internal│◄─┤127.0.0.1│        │   │
│  │  │         │  │  :8020  │        │   │
│  │  │         │  │  :8021  │        │   │
│  │  └─────────┘  └─────────┘        │   │
│  └──────────────────────────────────┘   │
└─────────────────────────────────────────┘
```

---

## Dockerfile Strategy

### Multi-Stage Build

**File: `Dockerfile`**

```dockerfile
# ============================================
# Stage 1: Build Frontend
# ============================================
FROM node:18-alpine AS frontend-builder

WORKDIR /app/frontend

# Copy package files
COPY frontend/package*.json ./

# Install dependencies
RUN npm ci --production=false

# Copy frontend source
COPY frontend/ ./

# Build for production
RUN npm run build

# ============================================
# Stage 2: Python Backend + API
# ============================================
FROM python:3.11-slim

WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y \
    postgresql-client \
    gcc \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Copy Python requirements
COPY requirements.txt .

# Install Python dependencies
RUN pip install --no-cache-dir -r requirements.txt gunicorn

# Copy backend code
COPY backend/ ./backend/
COPY api/ ./api/

# Copy built frontend from stage 1
COPY --from=frontend-builder /app/frontend/dist ./frontend/dist

# Copy environment template
COPY .env.example .env

# Collect Django static files
WORKDIR /app/backend
RUN python manage.py collectstatic --noinput || true

WORKDIR /app

# Expose ports
EXPOSE 8000 8001

# Copy entrypoint script
COPY docker-entrypoint.sh /app/
RUN chmod +x /app/docker-entrypoint.sh

ENTRYPOINT ["/app/docker-entrypoint.sh"]
```

### Entrypoint Script

**File: `docker-entrypoint.sh`**

```bash
#!/bin/bash
set -e

echo "Starting PackageSorter application..."

# Wait for database to be ready
echo "Waiting for database..."
while ! pg_isready -h db -U postgres > /dev/null 2>&1; do
  sleep 1
done
echo "Database is ready!"

# Run Django migrations
echo "Running migrations..."
cd /app/backend
python manage.py migrate --noinput
cd /app

# Start services
echo "Starting FastAPI and Django..."

# Start Django with Gunicorn (background)
cd /app/backend
gunicorn your_project.wsgi:application \
  --bind 0.0.0.0:8001 \
  --workers 2 \
  --timeout 60 &

# Start FastAPI with Uvicorn (foreground)
cd /app/api
exec uvicorn main:app \
  --host 0.0.0.0 \
  --port 8000 \
  --workers 2
```

---

## Docker Compose: Development

**File: `docker-compose.yml`**

```yaml
version: '3.8'

# Development Configuration
# All ports exposed for easy access

services:
  db:
    image: postgres:15-alpine
    container_name: app_db
    environment:
      POSTGRES_DB: app_db
      POSTGRES_USER: postgres
      POSTGRES_PASSWORD: ${DB_PASSWORD:-postgres123}
    volumes:
      - postgres_data:/var/lib/postgresql/data
    ports:
      - "5432:5432"  # Exposed for local DB tools
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U postgres"]
      interval: 10s
      timeout: 5s
      retries: 5
    networks:
      - app-network

  web:
    build: .
    container_name: app_web
    environment:
      - DEBUG=True
      - SECRET_KEY=${SECRET_KEY:-dev-secret-key}
      - DATABASE_URL=postgres://postgres:${DB_PASSWORD:-postgres123}@db:5432/app_db
      - ALLOWED_HOSTS=localhost,127.0.0.1
    ports:
      - "8000:8000"  # FastAPI
      - "8001:8001"  # Django
    depends_on:
      db:
        condition: service_healthy
    volumes:
      # Mount for hot reload
      - ./api:/app/api
      - ./backend:/app/backend
    restart: unless-stopped
    networks:
      - app-network

  nginx:
    image: nginx:alpine
    container_name: app_nginx
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./nginx.conf:/etc/nginx/nginx.conf:ro
      - ./ssl:/etc/nginx/ssl:ro
      - ./frontend/dist:/usr/share/nginx/html:ro
    depends_on:
      - web
    restart: unless-stopped
    networks:
      - app-network

volumes:
  postgres_data:

networks:
  app-network:
    driver: bridge
```

---

## Docker Compose: Production

**File: `docker-compose.prod.yml`**

```yaml
version: '3.8'

# Production Configuration
# Backend ports on localhost only, no Nginx (uses host Nginx)

services:
  db:
    image: postgres:15-alpine
    container_name: app_db
    environment:
      POSTGRES_DB: app_db
      POSTGRES_USER: postgres
      POSTGRES_PASSWORD: ${DB_PASSWORD}
    volumes:
      - postgres_data:/var/lib/postgresql/data
    # No port exposure - internal only
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U postgres"]
      interval: 10s
      timeout: 5s
      retries: 5
    restart: unless-stopped
    networks:
      - app-network

  web:
    build: .
    container_name: app_web
    environment:
      - DEBUG=False
      - SECRET_KEY=${SECRET_KEY}
      - DATABASE_URL=postgres://postgres:${DB_PASSWORD}@db:5432/app_db
      - ALLOWED_HOSTS=${DOMAIN}
    ports:
      # Bound to localhost only for security
      - "127.0.0.1:8020:8000"  # FastAPI
      - "127.0.0.1:8021:8001"  # Django
    depends_on:
      db:
        condition: service_healthy
    restart: unless-stopped
    networks:
      - app-network

volumes:
  postgres_data:

networks:
  app-network:
    driver: bridge
```

---

## Dockerignore

**File: `.dockerignore`**

```
# Version control
.git
.gitignore

# Python
__pycache__/
*.py[cod]
*.so
*.egg
*.egg-info/
venv/
env/

# Node
node_modules/
npm-debug.log
.npm

# IDE
.vscode/
.idea/
*.swp

# Environment
.env
.env.local

# Logs
*.log

# Database
*.sqlite3
db.sqlite3

# Build
dist/
build/

# OS
.DS_Store
Thumbs.db
```

---

## Development Workflow

### Initial Setup

```bash
# Clone repository
git clone <repo-url>
cd <project>

# Create environment file
cp .env.example .env

# Build and start services
docker compose up --build

# Services will be available at:
# - Frontend: http://localhost (via Nginx)
# - API: http://localhost/api
# - Django Admin: http://localhost/admin
```

### Daily Development

```bash
# Start services
docker compose up

# View logs
docker compose logs -f
docker compose logs -f web

# Rebuild after dependency changes
docker compose up --build

# Stop services
docker compose down

# Clean everything (including volumes)
docker compose down -v
```

### Running Commands

```bash
# Django migrations
docker compose exec web python backend/manage.py makemigrations
docker compose exec web python backend/manage.py migrate

# Create superuser
docker compose exec web python backend/manage.py createsuperuser

# Django shell
docker compose exec web python backend/manage.py shell

# Database shell
docker compose exec db psql -U postgres app_db

# Run tests
docker compose exec web pytest
```

---

## Production Deployment

### Server Preparation

```bash
# Install Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh

# Install Docker Compose plugin
sudo apt-get update
sudo apt-get install docker-compose-plugin

# Install Nginx
sudo apt-get install nginx

# Install Certbot for SSL
sudo apt-get install certbot python3-certbot-nginx
```

### Deploy Application

```bash
# Copy files to server
rsync -avz \
  --exclude 'node_modules' \
  --exclude 'venv' \
  --exclude '.git' \
  ./ user@server:/opt/app/

# SSH into server
ssh user@server
cd /opt/app

# Set up environment
cp .env.production .env
nano .env  # Edit with production values

# Build and deploy
docker compose -f docker-compose.prod.yml up -d

# Check logs
docker compose -f docker-compose.prod.yml logs -f
```

### Host Nginx Configuration

**File: `/etc/nginx/sites-available/your-app`**

```nginx
server {
    listen 80;
    server_name your-domain.com www.your-domain.com;

    root /var/www/app;
    index index.html;

    client_max_body_size 10M;

    # Frontend
    location / {
        try_files $uri $uri/ /index.html;
    }

    # FastAPI
    location /api/ {
        proxy_pass http://127.0.0.1:8020/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    # Django Admin
    location /admin/ {
        proxy_pass http://127.0.0.1:8021/admin/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
```

```bash
# Enable site
sudo ln -s /etc/nginx/sites-available/your-app /etc/nginx/sites-enabled/

# Test configuration
sudo nginx -t

# Reload Nginx
sudo systemctl reload nginx

# Set up SSL
sudo certbot --nginx -d your-domain.com -d www.your-domain.com
```

---

## Environment Variables

### Development (`.env`)

```env
DEBUG=True
SECRET_KEY=dev-secret-key-change-in-production
DB_PASSWORD=postgres123
DATABASE_URL=postgres://postgres:postgres123@db:5432/app_db
ALLOWED_HOSTS=localhost,127.0.0.1
DOMAIN=localhost
```

### Production (`.env.production`)

```env
DEBUG=False
SECRET_KEY=<generate-with-python-secrets-module>
DB_PASSWORD=<strong-random-password>
DATABASE_URL=postgres://postgres:<password>@db:5432/app_db
ALLOWED_HOSTS=your-domain.com,www.your-domain.com
DOMAIN=your-domain.com
```

**Generate SECRET_KEY:**
```python
import secrets
print(secrets.token_urlsafe(50))
```

---

## Troubleshooting

### Container Won't Start

```bash
# Check logs
docker compose logs web
docker compose logs db

# Check container status
docker compose ps

# Inspect container
docker inspect app_web
```

### Database Connection Issues

```bash
# Test database connection
docker compose exec db psql -U postgres -c '\l'

# Check if database is healthy
docker compose ps db
```

### Port Already in Use

```bash
# Find process using port
lsof -i :8000

# Or stop all Docker containers
docker compose down
```

### Rebuild Everything

```bash
# Stop and remove containers, networks, images
docker compose down --rmi all

# Remove volumes (⚠️ deletes data)
docker compose down -v

# Rebuild from scratch
docker compose up --build
```

---

## Performance Optimization

### Production Optimizations

1. **Multi-worker Setup**
   ```bash
   # In docker-entrypoint.sh
   gunicorn --workers 4 --worker-class uvicorn.workers.UvicornWorker
   ```

2. **Resource Limits**
   ```yaml
   services:
     web:
       deploy:
         resources:
           limits:
             cpus: '2'
             memory: 2G
   ```

3. **Health Checks**
   ```yaml
   services:
     web:
       healthcheck:
         test: ["CMD", "curl", "-f", "http://localhost:8000/health"]
         interval: 30s
         timeout: 10s
         retries: 3
   ```

---

## Key Takeaways

### ✅ Docker Best Practices

1. **Multi-stage builds** reduce image size
2. **Health checks** ensure service readiness
3. **Separate configs** for dev/prod environments
4. **Localhost binding** in production for security
5. **Volume persistence** for database data

### 🔄 Development vs Production

| Aspect | Development | Production |
|--------|-------------|------------|
| Port Binding | All exposed | Localhost only |
| Nginx | In Docker | On host |
| SSL | Optional | Required |
| Database | SQLite/Postgres | PostgreSQL |
| Volumes | Source mounted | Build copied |
| Workers | 1-2 | 4+ |

---

**Next:** [03-NEW-PROJECT-TEMPLATE.md](03-NEW-PROJECT-TEMPLATE.md) - Step-by-step guide to start a new project with this stack
