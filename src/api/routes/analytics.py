"""
Analytics endpoints for engagement data
"""

from fastapi import APIRouter, Depends, Query, HTTPException
from typing import List, Optional
from datetime import datetime, timedelta
from sqlalchemy import text
from ..database import get_database_connection

router = APIRouter()


@router.get("/engagement/trends")
async def get_engagement_trends(
    post_id: Optional[int] = None,
    author_id: Optional[int] = None,
    days: int = Query(7, ge=1, le=365, description="Number of days to analyze"),
    db=Depends(get_database_connection)
):
    """
    Get engagement trends for the given post or author over time
    """
    try:
        # Query for engagement trends over time
        query = """
        SELECT 
            DATE(engaged_timestamp) as date,
            type,
            COUNT(*) as count
        FROM engagements 
        WHERE engaged_timestamp >= NOW() - INTERVAL '%s days'
        """
        
        params = [days]
        
        if post_id:
            query += " AND post_id = %s"
            params.append(post_id)
        elif author_id:
            query += """
            AND post_id IN (
                SELECT post_id FROM posts WHERE author_id = %s
            )
            """
            params.append(author_id)
        
        query += """
        GROUP BY DATE(engaged_timestamp), type
        ORDER BY date, type
        """
        
        result = db.execute(text(query), params)
        rows = result.fetchall()
        
        # Format response
        trends = {}
        for row in rows:
            date_str = row[0].strftime('%Y-%m-%d')
            if date_str not in trends:
                trends[date_str] = {}
            trends[date_str][row[1]] = row[2]
        
        return {
            "period_days": days,
            "post_id": post_id,
            "author_id": author_id,
            "trends": trends
        }
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error fetching engagement trends: {str(e)}")


@router.get("/authors/top")
async def get_top_authors(
    limit: int = Query(10, ge=1, le=100),
    period_days: int = Query(30, ge=1, le=365),
    db=Depends(get_database_connection)
):
    """
    Get top authors by engagement metrics
    """
    try:
        query = """
        SELECT 
            a.author_id,
            a.name,
            a.author_category,
            COUNT(DISTINCT p.post_id) as post_count,
            COUNT(e.engagement_id) as total_engagements,
            COUNT(CASE WHEN e.type = 'view' THEN 1 END) as views,
            COUNT(CASE WHEN e.type = 'like' THEN 1 END) as likes,
            COUNT(CASE WHEN e.type = 'comment' THEN 1 END) as comments,
            COUNT(CASE WHEN e.type = 'share' THEN 1 END) as shares
        FROM authors a
        LEFT JOIN posts p ON a.author_id = p.author_id 
            AND p.publish_timestamp >= NOW() - INTERVAL '%s days'
        LEFT JOIN engagements e ON p.post_id = e.post_id
        GROUP BY a.author_id, a.name, a.author_category
        ORDER BY total_engagements DESC
        LIMIT %s
        """
        
        result = db.execute(text(query), [period_days, limit])
        authors = []
        
        for row in result.fetchall():
            authors.append({
                "author_id": row[0],
                "name": row[1],
                "category": row[2],
                "post_count": row[3],
                "total_engagements": row[4],
                "views": row[5],
                "likes": row[6],
                "comments": row[7],
                "shares": row[8]
            })
        
        return {
            "period_days": period_days,
            "limit": limit,
            "authors": authors
        }
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error fetching top authors: {str(e)}")


@router.get("/posts/performance")
async def get_post_performance(
    limit: int = Query(20, ge=1, le=100),
    period_days: int = Query(30, ge=1, le=365),
    db=Depends(get_database_connection)
):
    """
    Get post performance metrics
    """
    try:
        query = """
        SELECT 
            p.post_id,
            p.title,
            p.category,
            a.name as author_name,
            p.content_length,
            p.has_media,
            p.publish_timestamp,
            COUNT(e.engagement_id) as total_engagements,
            COUNT(CASE WHEN e.type = 'view' THEN 1 END) as views,
            COUNT(CASE WHEN e.type = 'like' THEN 1 END) as likes,
            COUNT(CASE WHEN e.type = 'comment' THEN 1 END) as comments,
            COUNT(CASE WHEN e.type = 'share' THEN 1 END) as shares
        FROM posts p
        JOIN authors a ON p.author_id = a.author_id
        LEFT JOIN engagements e ON p.post_id = e.post_id
        WHERE p.publish_timestamp >= NOW() - INTERVAL '%s days'
        GROUP BY p.post_id, p.title, p.category, a.name, p.content_length, p.has_media, p.publish_timestamp
        ORDER BY total_engagements DESC
        LIMIT %s
        """
        
        result = db.execute(text(query), [period_days, limit])
        posts = []
        
        for row in result.fetchall():
            posts.append({
                "post_id": row[0],
                "title": row[1],
                "category": row[2],
                "author_name": row[3],
                "content_length": row[4],
                "has_media": row[5],
                "publish_timestamp": row[6].isoformat() if row[6] else None,
                "total_engagements": row[7],
                "views": row[8],
                "likes": row[9],
                "comments": row[10],
                "shares": row[11]
            })
        
        return {
            "period_days": period_days,
            "limit": limit,
            "posts": posts
        }
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error fetching post performance: {str(e)}")
