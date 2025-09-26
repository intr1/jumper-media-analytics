"""
Health check endpoints
"""

from fastapi import APIRouter, Depends
from sqlalchemy import text
from ..database import get_database_connection

router = APIRouter()


@router.get("/")
async def health_check():
    """Basic health check"""
    return {
        "status": "healthy",
        "service": "jumper-media-analytics",
        "version": "1.0.0"
    }


@router.get("/database")
async def database_health(db=Depends(get_database_connection)):
    """Database connectivity check"""
    try:
        # Test database connection
        result = db.execute(text("SELECT 1 as test"))
        test_value = result.fetchone()[0]
        
        if test_value == 1:
            return {
                "status": "healthy",
                "database": "connected",
                "message": "Database connection successful"
            }
        else:
            return {
                "status": "unhealthy",
                "database": "error",
                "message": "Database query failed"
            }
    except Exception as e:
        return {
            "status": "unhealthy",
            "database": "error",
            "message": f"Database connection failed: {str(e)}"
        }
