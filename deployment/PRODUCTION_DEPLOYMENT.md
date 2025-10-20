# Production Deployment Guide

This guide explains how to deploy PackageSorter to a production server with host Nginx and SSL.

## Architecture

**Production Setup:**
- Host Nginx (port 80/443) → FastAPI (localhost:8020) + Django (localhost:8021)
- PostgreSQL in Docker
- Frontend served from `/var/www/packagesorter`
- SSL managed by Certbot

**Development Setup:**
- Docker Nginx (port 80/443) → FastAPI (8000) + Django (8001)
- All ports exposed for easy access
- Frontend served from Docker Nginx

---

## Files Overview

| File | Purpose |
|------|---------|
| `docker-compose.yml` | Development configuration (all ports exposed, includes Nginx) |
| `docker-compose.prod.yml` | Production configuration (localhost-only ports, no Nginx) |
| `deployment/nginx-site.conf` | Host Nginx configuration template |

---

## Production Deployment Steps

### 1. Prepare the Server

```bash
# Install Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh

# Install Nginx
sudo apt update
sudo apt install nginx

# Install Certbot for SSL
sudo apt install certbot python3-certbot-nginx
```

### 2. Deploy Application Files

```bash
# On your local machine, build frontend
cd frontend
npm install
npm run build
cd ..

# Copy files to server (adjust server details)
rsync -avz --exclude 'node_modules' \
           --exclude 'venv' \
           --exclude '.git' \
           --exclude '__pycache__' \
           ./ user@server:/opt/packagesorter/
```

### 3. Set Up Environment

```bash
# On the server
cd /opt/packagesorter

# Copy production environment
cp .env.production .env

# Edit .env with your settings
nano .env
```

**Required settings in `.env`:**
```env
DEBUG=False
SECRET_KEY=<generate-a-long-random-string>
DB_PASSWORD=<strong-database-password>
ALLOWED_HOSTS=your-domain.com,www.your-domain.com,your-server-ip
DOMAIN=your-domain.com
```

### 4. Start Docker Services

```bash
# Use production docker-compose file
docker compose -f docker-compose.prod.yml up -d

# Verify services are running
docker compose -f docker-compose.prod.yml ps

# Check logs
docker compose -f docker-compose.prod.yml logs -f
```

### 5. Deploy Frontend Files

```bash
# Create web directory
sudo mkdir -p /var/www/packagesorter

# Copy built frontend
sudo cp -r frontend/dist/* /var/www/packagesorter/

# Set permissions
sudo chown -R www-data:www-data /var/www/packagesorter
```

### 6. Configure Nginx

```bash
# Copy nginx configuration
sudo cp deployment/nginx-site.conf /etc/nginx/sites-available/your-site

# Edit domain name in the config
sudo nano /etc/nginx/sites-available/your-site
# Change: server_name your-domain.com www.your-domain.com;

# Enable site
sudo ln -s /etc/nginx/sites-available/your-site /etc/nginx/sites-enabled/

# Test configuration
sudo nginx -t

# Reload Nginx
sudo systemctl reload nginx
```

### 7. Set Up SSL with Certbot

```bash
# Obtain SSL certificate (Certbot will auto-configure Nginx)
sudo certbot --nginx -d your-domain.com -d www.your-domain.com

# Test auto-renewal
sudo certbot renew --dry-run
```

---

## Accessing Your Application

- **Frontend:** https://your-domain.com
- **API Docs:** https://your-domain.com/docs
- **Django Admin:** https://your-domain.com/admin
  - Username: `admin`
  - Password: `admin123` (⚠️ **Change immediately!**)

---

## Management Commands

### View Logs
```bash
docker compose -f docker-compose.prod.yml logs -f
docker compose -f docker-compose.prod.yml logs -f web
```

### Restart Services
```bash
docker compose -f docker-compose.prod.yml restart
```

### Stop Services
```bash
docker compose -f docker-compose.prod.yml down
```

### Update Deployment
```bash
# After making changes, rebuild and restart
docker compose -f docker-compose.prod.yml down
docker compose -f docker-compose.prod.yml build
docker compose -f docker-compose.prod.yml up -d
```

### Database Backup
```bash
docker compose -f docker-compose.prod.yml exec db pg_dump -U postgres package_optimizer_db > backup-$(date +%Y%m%d).sql
```

### Database Restore
```bash
cat backup.sql | docker compose -f docker-compose.prod.yml exec -T db psql -U postgres package_optimizer_db
```

---

## Port Configuration

### Development (docker-compose.yml)
- PostgreSQL: `5432` (exposed)
- FastAPI: `8000` (exposed)
- Django: `8001` (exposed)
- Nginx: `80`, `443` (exposed)

### Production (docker-compose.prod.yml)
- PostgreSQL: Internal only
- FastAPI: `127.0.0.1:8020` (localhost only)
- Django: `127.0.0.1:8021` (localhost only)
- Host Nginx: `80`, `443` (public)

---

## Security Checklist

- [ ] Change Django admin password
- [ ] Use strong `SECRET_KEY` in `.env`
- [ ] Use strong `DB_PASSWORD` in `.env`
- [ ] Verify `DEBUG=False` in production
- [ ] SSL certificate installed and auto-renewing
- [ ] Firewall configured (allow 80, 443, 22 only)
- [ ] Regular backups scheduled
- [ ] `.env` file not committed to git

---

## Troubleshooting

### Services won't start
```bash
docker compose -f docker-compose.prod.yml logs
```

### Nginx errors
```bash
sudo nginx -t
sudo tail -f /var/log/nginx/error.log
```

### Database connection issues
```bash
# Check database is healthy
docker compose -f docker-compose.prod.yml ps
docker compose -f docker-compose.prod.yml exec db psql -U postgres -c '\l'
```

### Frontend not loading
```bash
# Verify files are in place
ls -la /var/www/packagesorter/
# Check Nginx is serving them
curl http://localhost/
```

---

## DNS Configuration

Before deployment, ensure your domain points to your server:

```bash
# Check DNS propagation
dig +short your-domain.com

# Should return your server's IP address
```

Add these DNS records at your registrar:
- **A Record:** `@` → `your-server-ip`
- **A Record:** `www` → `your-server-ip`

---

## Development vs Production

### Run Development
```bash
docker compose up
```
Access at: http://localhost

### Run Production (locally)
```bash
docker compose -f docker-compose.prod.yml up
```
Requires host Nginx configuration.

---

## Notes

- Production uses host Nginx for better performance and easier SSL management
- Development includes all services in Docker for portability
- Backend ports are only on localhost in production for security
- Certbot automatically renews SSL certificates
- Frontend is served as static files (pre-built)
