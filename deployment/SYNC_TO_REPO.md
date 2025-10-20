# Files to Sync to Your Local Repository

This document lists all the changes made on the production server that need to be committed to your local repo.

---

## ✅ Files to Commit

### 1. **docker-compose.prod.yml** (NEW)
- **Location:** `/opt/packagesorter/docker-compose.prod.yml`
- **Purpose:** Production Docker Compose configuration
- **Changes:**
  - Ports exposed only on localhost (8020, 8021)
  - No Nginx container (uses host Nginx)
  - No database port exposure
  - Production-ready settings

### 2. **docker-compose.yml** (RESTORED)
- **Location:** `/opt/packagesorter/docker-compose.yml`
- **Purpose:** Development Docker Compose configuration
- **Changes:**
  - Restored to original development config
  - All ports exposed
  - Includes Nginx container
  - Ready for local development

### 3. **deployment/nginx-site.conf** (NEW)
- **Location:** `/opt/packagesorter/deployment/nginx-site.conf`
- **Purpose:** Nginx configuration template for production
- **Use:** Copy to `/etc/nginx/sites-available/` on server
- **Note:** SSL sections will be added by Certbot

### 4. **deployment/PRODUCTION_DEPLOYMENT.md** (NEW)
- **Location:** `/opt/packagesorter/deployment/PRODUCTION_DEPLOYMENT.md`
- **Purpose:** Complete production deployment guide
- **Contains:**
  - Step-by-step deployment instructions
  - Architecture explanation
  - Management commands
  - Troubleshooting guide

### 5. **deployment/SYNC_TO_REPO.md** (NEW - this file)
- **Location:** `/opt/packagesorter/deployment/SYNC_TO_REPO.md`
- **Purpose:** Checklist of files to commit

---

## 🚫 Files to EXCLUDE

### Do NOT commit these:
- `.env` - Contains production secrets
- `/var/www/packagesorter/` - Just copied build artifacts
- `/etc/nginx/sites-*/` - Server configuration files
- SSL certificates - Managed by Certbot
- Docker volumes/data

---

## 📝 Recommended Git Commands

```bash
# On your local machine, pull changes from server
rsync -avz --exclude 'node_modules' \
           --exclude 'venv' \
           --exclude '.git' \
           --exclude '__pycache__' \
           --exclude 'db.sqlite3' \
           --exclude '.env' \
           user@server:/opt/packagesorter/ ./

# Review changes
git status
git diff

# Stage new files
git add docker-compose.prod.yml
git add deployment/

# Restore docker-compose.yml if modified
git add docker-compose.yml

# Commit
git commit -m "Add production deployment configuration

- Add docker-compose.prod.yml for production deployment
- Restore docker-compose.yml for development
- Add Nginx configuration template
- Add comprehensive deployment documentation
- Separate dev and prod environments"

# Push to remote
git push origin main
```

---

## 📋 Summary of Changes

| File | Status | Action |
|------|--------|--------|
| `docker-compose.yml` | Modified | Restored to dev config - commit |
| `docker-compose.prod.yml` | New | Production config - commit |
| `deployment/nginx-site.conf` | New | Nginx template - commit |
| `deployment/PRODUCTION_DEPLOYMENT.md` | New | Deployment docs - commit |
| `deployment/SYNC_TO_REPO.md` | New | This file - commit |
| `.env` | Modified | **DO NOT COMMIT** |

---

## 🎯 What This Achieves

After syncing these files to your repo:

1. **Clear separation** between dev and production environments
2. **Documented deployment** process for future reference
3. **Version control** of production configuration
4. **Easy redeployment** - just follow the guide
5. **Team knowledge** - anyone can deploy using the docs

---

## 🔄 Using in the Future

### Development
```bash
docker compose up
```

### Production
```bash
docker compose -f docker-compose.prod.yml up -d
```

---

## ✨ Current Production Status

Your live site is currently running at:
- **URL:** https://ajp-test-site.com
- **SSL:** Active (Let's Encrypt)
- **Services:** Running with production config
- **Nginx:** Configured and proxying correctly

The production server is using `docker-compose.prod.yml` right now.

---

## Questions?

Refer to `deployment/PRODUCTION_DEPLOYMENT.md` for detailed instructions on:
- Deployment steps
- Management commands
- Troubleshooting
- Security checklist
