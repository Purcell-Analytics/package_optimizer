# PackageSorter - DigitalOcean Deployment Guide

## Pre-Deployment Checklist

Before deploying, I need the following information from you:

### 1. Server Details
- [ ] **Server IP Address**: `___.___.___.___`
- [ ] **SSH Username**: `root` or `ubuntu` or `____`
- [ ] **SSH Port**: `22` (default) or custom
- [ ] **SSH Key**: Do you have SSH key access configured?

### 2. Domain Configuration
- [ ] **Domain Name**: `yourdomain.com` (or subdomain)
- [ ] **DNS Configured**: Are DNS A records pointing to your server IP?
- [ ] **SSL Certificate**: Do you want Let's Encrypt SSL (HTTPS)?

### 3. Server Environment
- [ ] What's currently installed on your server?
  - [ ] Docker & Docker Compose?
  - [ ] Nginx?
  - [ ] PostgreSQL?
  - [ ] Python?
  - [ ] Node.js?

### 4. Deployment Preference
Choose one:
- [ ] **Option A**: Docker Deployment (Recommended - easiest)
- [ ] **Option B**: Traditional Deployment (Manual setup)

### 5. Database
- [ ] Use PostgreSQL on server (Recommended for production)
- [ ] Keep SQLite (Only for testing)

### 6. Secrets
- [ ] **Database Password**: Generate a strong password
- [ ] **Django Secret Key**: Will generate automatically

---

## Deployment Options

### Option A: Docker Deployment (Recommended)

**Pros:**
- ✅ Isolated environment
- ✅ Easy to manage
- ✅ Includes PostgreSQL, Nginx, and all services
- ✅ One-command deployment
- ✅ Easy rollback

**Requirements:**
- Docker
- Docker Compose
- 1GB+ RAM

**Steps:**
1. Install Docker on your server (if not installed)
2. Clone/upload code to server
3. Configure environment variables
4. Run `docker-compose up -d`
5. Done!

### Option B: Traditional Deployment

**Pros:**
- ✅ More control
- ✅ Can use existing services

**Cons:**
- ❌ More complex setup
- ❌ Manual service management

**Requirements:**
- Python 3.11+
- Node.js 18+
- PostgreSQL
- Nginx
- Systemd services

---

## Quick Start (Docker - Recommended)

Once you provide the server details, here's what we'll do:

```bash
# 1. SSH into your server
ssh user@your-server-ip

# 2. Install Docker (if needed)
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo apt-get install docker-compose-plugin

# 3. Clone the repository
git clone <your-repo> /opt/packagesorter
cd /opt/packagesorter

# 4. Configure environment
cp .env.example .env.production
nano .env.production  # Edit with your settings

# 5. Build and deploy
docker-compose up -d --build

# 6. Check status
docker-compose ps
docker-compose logs -f
```

## Files Created for Deployment

I've created these deployment files:

1. **Dockerfile** - Multi-stage build (frontend + backend)
2. **docker-compose.yml** - Full stack orchestration
3. **docker-entrypoint.sh** - Startup script
4. **nginx.conf** - Reverse proxy configuration
5. **.dockerignore** - Optimize Docker builds
6. **DEPLOYMENT.md** - This guide

## What Happens During Deployment

1. **Frontend Build**: React app built to static files
2. **Backend Setup**: Django migrations + admin user creation
3. **Database**: PostgreSQL container with persistent storage
4. **Services**:
   - FastAPI (port 8000)
   - Django (port 8001)
   - Nginx (port 80/443)
   - PostgreSQL (internal)

## URLs After Deployment

- **Main App**: `http://your-domain.com`
- **API Docs**: `http://your-domain.com/docs`
- **Django Admin**: `http://your-domain.com/admin`

## SSL/HTTPS Setup

After basic deployment, we can add Let's Encrypt SSL:

```bash
# Install certbot
sudo apt-get install certbot python3-certbot-nginx

# Get certificate
sudo certbot --nginx -d your-domain.com

# Auto-renewal is configured automatically
```

## Monitoring & Logs

```bash
# View all logs
docker-compose logs -f

# View specific service
docker-compose logs -f web
docker-compose logs -f nginx

# Check status
docker-compose ps

# Restart services
docker-compose restart

# Stop everything
docker-compose down

# Update deployment
git pull
docker-compose up -d --build
```

## Environment Variables (.env.production)

```bash
# Django
DEBUG=False
SECRET_KEY=<generate-strong-key-here>
ALLOWED_HOSTS=your-domain.com,www.your-domain.com

# Database
DB_PASSWORD=<strong-database-password>
DATABASE_URL=postgres://postgres:${DB_PASSWORD}@db:5432/package_optimizer_db

# Domain (for CORS)
DOMAIN=your-domain.com
```

## Default Credentials

After deployment:
- **Admin Username**: `admin`
- **Admin Password**: `admin123`
- **⚠️ IMPORTANT**: Change this immediately after first login!

## Troubleshooting

### Services won't start
```bash
docker-compose logs web
# Check for Python errors
```

### Database connection issues
```bash
docker-compose logs db
# Verify PostgreSQL is running
```

### Nginx errors
```bash
docker-compose logs nginx
# Check nginx.conf syntax
```

### Frontend not loading
```bash
# Rebuild frontend
docker-compose up -d --build
```

## Security Checklist

After deployment:
- [ ] Change admin password
- [ ] Set strong SECRET_KEY
- [ ] Set strong DB_PASSWORD
- [ ] Enable HTTPS/SSL
- [ ] Configure firewall (UFW)
- [ ] Set up backups
- [ ] Update CORS settings in FastAPI

## Backup & Restore

### Backup
```bash
# Backup database
docker-compose exec db pg_dump -U postgres package_optimizer_db > backup.sql

# Backup volumes
docker-compose stop
tar -czf backup.tar.gz /var/lib/docker/volumes/
docker-compose start
```

### Restore
```bash
# Restore database
docker-compose exec -T db psql -U postgres package_optimizer_db < backup.sql
```

## Next Steps

**Please provide the server information above, and I'll:**

1. Generate deployment scripts tailored to your setup
2. Create environment configuration files
3. Provide step-by-step deployment commands
4. Help configure SSL if you have a domain
5. Set up monitoring and backups

**Optional Enhancements:**
- GitHub Actions CI/CD pipeline
- Automated backups to DigitalOcean Spaces
- Redis caching
- Monitoring with Prometheus/Grafana
- Rate limiting and security headers
