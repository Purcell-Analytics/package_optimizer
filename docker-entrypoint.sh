#!/bin/bash
set -e

echo "🚀 Starting PackageSorter..."

# Run Django migrations
echo "Running database migrations..."
cd /app/backend
python manage.py migrate --noinput

# Create superuser if it doesn't exist
echo "Setting up admin user..."
python manage.py shell << EOF
from django.contrib.auth import get_user_model
User = get_user_model()
if not User.objects.filter(username='admin').exists():
    User.objects.create_superuser('admin', 'admin@example.com', 'admin123')
    print('✓ Superuser created')
else:
    print('✓ Superuser already exists')
EOF

cd /app

# Start Django in background
echo "Starting Django backend..."
cd backend
gunicorn thoughtful.wsgi:application --bind 0.0.0.0:8001 --workers 2 --daemon --access-logfile - --error-logfile -
cd ..

# Start FastAPI (foreground)
echo "Starting FastAPI server..."
cd api
exec uvicorn main:app --host 0.0.0.0 --port 8000 --workers 2
