# 🚀 Deploy PackageSorter to ajp-test-site.com

## Server Information
- **IP**: 143.198.141.12
- **Domain**: ajp-test-site.com
- **User**: root
- **Port**: 22 (default)

---

## Quick Deployment (3 Steps)

### Step 1: Test SSH Connection

First, make sure you can connect to your server:

```bash
ssh root@143.198.141.12
```

If it asks for a password, enter it. Once connected, type `exit` to come back.

**Port is most likely 22** (the default). If that doesn't work, DigitalOcean's dashboard will show the correct port.

---

### Step 2: Make Sure DNS is Configured

Before deploying, verify that your domain points to your server:

```bash
# Check DNS (should show 143.198.141.12)
nslookup ajp-test-site.com
# OR
dig ajp-test-site.com
```

**If DNS is not configured yet:**
1. Go to your domain registrar (GoDaddy, Namecheap, etc.)
2. Add an A record:
   - **Host**: `@` (or `ajp-test-site.com`)
   - **Type**: `A`
   - **Value**: `143.198.141.12`
3. Add another A record for www:
   - **Host**: `www`
   - **Type**: `A`
   - **Value**: `143.198.141.12`

DNS propagation can take 5 minutes to 48 hours (usually it's quick).

---

### Step 3: Deploy!

Run the deployment script:

```bash
./scripts/deploy-to-server.sh
```

This script will:
1. ✅ Build the frontend locally
2. ✅ Upload all files to your server via rsync
3. ✅ Install Docker on the server (if needed)
4. ✅ Build and start all containers
5. ✅ Set up PostgreSQL database
6. ✅ Run Django migrations
7. ✅ Create admin user
8. ✅ Start all services

**Time**: ~5-10 minutes

---

## After Deployment

### Access Your Application

- **Main App**: http://ajp-test-site.com or http://143.198.141.12
- **API Docs**: http://ajp-test-site.com/docs
- **Django Admin**: http://ajp-test-site.com/admin

### Default Login

- **Username**: `admin`
- **Password**: `admin123`
- **⚠️ CHANGE THIS IMMEDIATELY!**

To change:
1. Go to http://ajp-test-site.com/admin
2. Login with admin/admin123
3. Click "Users" → "admin"
4. Change password

---

## Optional: Set Up SSL (HTTPS)

Once your app is working on HTTP, add SSL for HTTPS:

```bash
./scripts/setup-ssl.sh
```

This will:
- Install Let's Encrypt SSL certificate
- Configure Nginx for HTTPS
- Set up auto-renewal
- Redirect HTTP → HTTPS

After SSL setup, your site will be at:
- **https://ajp-test-site.com** 🔒

---

## Management Commands

SSH into your server:
```bash
ssh root@143.198.141.12
cd /opt/packagesorter
```

### Check Status
```bash
docker compose ps
docker compose logs -f
```

### Restart Services
```bash
docker compose restart
```

### Stop Everything
```bash
docker compose down
```

### Update Deployment
```bash
# On your local machine, after making changes:
./scripts/deploy-to-server.sh
```

### Backup Database
```bash
docker compose exec db pg_dump -U postgres package_optimizer_db > backup-$(date +%Y%m%d).sql
```

### View Logs
```bash
# All logs
docker compose logs -f

# Specific service
docker compose logs -f web
docker compose logs -f nginx
docker compose logs -f db
```

---

## Troubleshooting

### Can't Connect via SSH
```bash
# Try specifying port explicitly
ssh -p 22 root@143.198.141.12

# Or check DigitalOcean dashboard for correct port
```

### Domain Not Working
```bash
# Check if DNS is propagated
nslookup ajp-test-site.com

# If it doesn't show 143.198.141.12, wait for DNS propagation
# In the meantime, use the IP: http://143.198.141.12
```

### Services Won't Start
```bash
ssh root@143.198.141.12
cd /opt/packagesorter
docker compose logs
```

### Frontend Not Loading
```bash
# Rebuild and redeploy
./scripts/deploy-to-server.sh
```

---

## Files Created for Your Server

✅ `.env.production` - Your domain and database password configured
✅ `nginx.conf` - Web server configured for ajp-test-site.com
✅ `scripts/deploy-to-server.sh` - Automated deployment script
✅ `scripts/setup-ssl.sh` - SSL certificate setup
✅ `docker-compose.yml` - Full stack configuration

---

## What Gets Deployed

### Services
- **Nginx** (Port 80/443) - Web server & reverse proxy
- **FastAPI** (Port 8000) - API server
- **Django** (Port 8001) - Backend & admin
- **PostgreSQL** - Database

### Architecture
```
Internet → Nginx (80/443)
            ├── Frontend (React app)
            ├── /api → FastAPI (8000)
            ├── /packages → FastAPI (8000)
            ├── /docs → FastAPI docs
            └── /admin → Django (8001)
                         ↓
                    PostgreSQL
```

---

## Ready to Deploy?

1. ✅ Test SSH: `ssh root@143.198.141.12`
2. ✅ Run: `./scripts/deploy-to-server.sh`
3. ✅ Wait ~5-10 minutes
4. ✅ Visit: http://ajp-test-site.com
5. ✅ Optional: Run `./scripts/setup-ssl.sh` for HTTPS

**Let's deploy! 🚀**
