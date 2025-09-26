#!/bin/bash

# Jumper Media Analytics - Startup Script
echo "🚀 Starting Jumper Media Analytics Environment..."

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "❌ Docker is not running. Please start Docker and try again."
    exit 1
fi

# Start services
echo "🐳 Starting Docker services..."
docker-compose up -d

# Wait for services to be healthy
echo "⏳ Waiting for services to be ready..."
sleep 10

# Check service health
echo "🔍 Checking service health..."

# Check PostgreSQL
if docker-compose exec postgres pg_isready -U jumper_user -d jumper_media > /dev/null 2>&1; then
    echo "✅ PostgreSQL is ready"
else
    echo "❌ PostgreSQL is not ready"
fi

# Check API
if curl -f http://localhost:8000/health > /dev/null 2>&1; then
    echo "✅ API is ready"
else
    echo "⏳ API is starting up..."
fi

echo ""
echo "🎉 Environment is ready!"
echo ""
echo "📊 Services:"
echo "  • PostgreSQL: localhost:5432"
echo "  • FastAPI: http://localhost:8000"
echo ""
echo "🔗 Quick Links:"
echo "  • API Docs: http://localhost:8000/docs"
echo "  • Health Check: http://localhost:8000/health"
echo "  • Dashboard: http://localhost:8000/api/v1/charts/dashboard"
echo ""
echo "📝 Database Credentials:"
echo "  • Database: jumper_media"
echo "  • Username: jumper_user"
echo "  • Password: jumper_password"
echo ""
echo "🔧 To stop services: docker-compose down"
echo "📊 To view logs: docker-compose logs -f"