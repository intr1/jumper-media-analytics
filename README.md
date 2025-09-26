# Jumper Media Analytics
mini project for Jumper Media home assignment. i used FastAPI for API, PostgreSQL for database and plotly for generating charts and dashboard.

Simple analytics project using FastAPI + PostgreSQL + Plotly.

## Quick Start

```bash
# Start services
docker-compose up -d

# Access API
curl http://localhost:8000/health
```

## API Endpoints

- `GET /api/v1/engagement/trends` - Engagement trends
- `GET /api/v1/authors/top` - Top authors by engagement  
- `GET /api/v1/posts/performance` - Post performance metrics

### Charts
- `GET /api/v1/charts/engagement-trends` - Engagement trends chart
- `GET /api/v1/charts/engagement-heatmap` - Time pattern heatmap
- `GET /api/v1/charts/post-performance-scatter` - Performance scatter plot
- `GET /api/v1/charts/author-performance` - Author performance chart
- `GET /api/v1/charts/dashboard` - Complete dashboard

## Files

- `sql/` - Database schema and queries
- `src/api/` - FastAPI application
- `reasoning_behind_solutions.md` - Design decisions
