"""
Jumper Media Analytics API
FastAPI application for engagement analytics
"""

from fastapi import FastAPI, HTTPException, Depends
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
import os
from contextlib import asynccontextmanager

from .routes import analytics, health, charts_simple as charts
from .database import get_database_connection


@asynccontextmanager
async def lifespan(app: FastAPI):
    """Application lifespan events"""
    # Startup
    print("🚀 Starting Jumper Media Analytics API...")
    yield
    # Shutdown
    print("🛑 Shutting down Jumper Media Analytics API...")


# Create FastAPI app
app = FastAPI(
    title="Jumper Media Analytics API",
    description="API for analyzing content engagement and author performance",
    version="1.0.0",
    lifespan=lifespan
)

# Add CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Configure appropriately for production
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Include routers
app.include_router(health.router, prefix="/health", tags=["health"])
app.include_router(analytics.router, prefix="/api/v1", tags=["analytics"])
app.include_router(charts.router, prefix="/api/v1/charts", tags=["charts"])


@app.get("/")
async def root():
    """Root endpoint with API information"""
    return {
        "message": "Jumper Media Analytics API",
        "version": "1.0.0",
        "docs": "/docs",
        "health": "/health"
    }


@app.exception_handler(Exception)
async def global_exception_handler(request, exc):
    """Global exception handler"""
    return JSONResponse(
        status_code=500,
        content={"detail": f"Internal server error: {str(exc)}"}
    )


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(
        "main:app",
        host="0.0.0.0",
        port=8000,
        reload=True
    )
