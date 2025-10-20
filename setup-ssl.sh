#!/bin/bash
# Set up Let's Encrypt SSL for ajp-test-site.com
# Run this AFTER successful deployment

SERVER_IP="143.198.141.12"
SERVER_USER="root"
DOMAIN="ajp-test-site.com"

echo "🔒 Setting up SSL for $DOMAIN"
echo "=========================================="
echo ""

echo "This will:"
echo "  1. Install Certbot"
echo "  2. Get SSL certificate from Let's Encrypt"
echo "  3. Configure Nginx for HTTPS"
echo "  4. Set up auto-renewal"
echo ""

read -p "Continue? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    exit 0
fi

ssh $SERVER_USER@$SERVER_IP << 'ENDSSH'
cd /opt/packagesorter

echo "Installing Certbot..."
apt-get update
apt-get install -y certbot python3-certbot-nginx

echo ""
echo "Getting SSL certificate..."
certbot certonly --standalone \
  -d ajp-test-site.com \
  -d www.ajp-test-site.com \
  --non-interactive \
  --agree-tos \
  --email admin@ajp-test-site.com \
  --pre-hook "docker compose down" \
  --post-hook "docker compose up -d"

echo ""
echo "Updating Nginx configuration for SSL..."

# Create SSL-enabled nginx config
cat > nginx-ssl.conf << 'EOF'
events {
    worker_connections 1024;
}

http {
    include /etc/nginx/mime.types;
    default_type application/octet-stream;

    upstream fastapi {
        server web:8000;
    }

    upstream django {
        server web:8001;
    }

    # HTTP - Redirect to HTTPS
    server {
        listen 80;
        server_name ajp-test-site.com www.ajp-test-site.com;
        return 301 https://$server_name$request_uri;
    }

    # HTTPS Server
    server {
        listen 443 ssl http2;
        server_name ajp-test-site.com www.ajp-test-site.com;

        ssl_certificate /etc/letsencrypt/live/ajp-test-site.com/fullchain.pem;
        ssl_certificate_key /etc/letsencrypt/live/ajp-test-site.com/privkey.pem;
        ssl_protocols TLSv1.2 TLSv1.3;
        ssl_ciphers HIGH:!aNULL:!MD5;

        client_max_body_size 10M;

        # Frontend
        location / {
            root /usr/share/nginx/html;
            try_files $uri $uri/ /index.html;

            location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg|woff|woff2|ttf|eot)$ {
                expires 1y;
                add_header Cache-Control "public, immutable";
            }
        }

        # FastAPI
        location /api/ {
            proxy_pass http://fastapi/;
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
        }

        location /packages/ {
            proxy_pass http://fastapi/packages/;
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
        }

        location /docs {
            proxy_pass http://fastapi/docs;
            proxy_set_header Host $host;
        }

        location /openapi.json {
            proxy_pass http://fastapi/openapi.json;
            proxy_set_header Host $host;
        }

        # Django Admin
        location /admin/ {
            proxy_pass http://django/admin/;
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
        }

        location /static/ {
            proxy_pass http://django/static/;
            expires 1y;
            add_header Cache-Control "public, immutable";
        }
    }
}
EOF

# Update docker-compose to mount SSL certs
cat > docker-compose.override.yml << 'EOFDC'
version: '3.8'
services:
  nginx:
    volumes:
      - ./nginx-ssl.conf:/etc/nginx/nginx.conf:ro
      - /etc/letsencrypt:/etc/letsencrypt:ro
EOFDC

# Restart with new config
docker compose down
docker compose up -d

echo ""
echo "✅ SSL Certificate installed!"
echo ""
echo "Your site is now secured with HTTPS:"
echo "  https://ajp-test-site.com"
echo ""
echo "Certificate will auto-renew every 90 days"
ENDSSH

echo ""
echo "🎉 SSL Setup Complete!"
echo ""
echo "Your site is now available at:"
echo "  https://ajp-test-site.com"
echo ""
