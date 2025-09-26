"""
Simple chart generation endpoints
"""

from fastapi import APIRouter, Depends, HTTPException
from fastapi.responses import HTMLResponse
import pandas as pd
import plotly.express as px
import plotly.graph_objects as go
from sqlalchemy import text
from ..database import get_database_connection

router = APIRouter()

@router.get("/engagement-trends")
async def get_engagement_trends_chart(db=Depends(get_database_connection)):
    """Generate engagement trends chart"""
    try:
        # Use SQL query instead of pandas joins to avoid column conflicts
        query = """
        SELECT 
            DATE(e.engaged_timestamp) as engagement_date,
            a.name as author_name,
            c.name as category_name,
            COUNT(e.engagement_id) as engagements
        FROM engagements e
        JOIN posts p ON e.post_id = p.post_id
        JOIN authors a ON p.author_id = a.author_id
        JOIN categories c ON p.category_id = c.category_id
        GROUP BY DATE(e.engaged_timestamp), a.name, c.name
        ORDER BY engagement_date, a.name
        """
        
        df = pd.read_sql(query, db.bind)
        
        # Create the chart
        fig = px.line(df, 
                      x='engagement_date', 
                      y='engagements', 
                      color='author_name',
                      title='Engagement Trends by Author Over Time',
                      labels={'engagements': 'Daily Engagements', 'engagement_date': 'Date'})
        
        fig.update_layout(height=600, showlegend=True)
        
        # Return as HTML
        html_content = fig.to_html(include_plotlyjs=True)
        return HTMLResponse(content=html_content)
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error generating chart: {str(e)}")

@router.get("/engagement-heatmap")
async def get_engagement_heatmap(db=Depends(get_database_connection)):
    """Generate engagement heatmap by hour/day"""
    try:
        query = """
        SELECT 
            EXTRACT(HOUR FROM e.engaged_timestamp) as hour_of_day,
            EXTRACT(DOW FROM e.engaged_timestamp) as day_of_week,
            COUNT(e.engagement_id) as engagements
        FROM engagements e
        GROUP BY EXTRACT(HOUR FROM e.engaged_timestamp), EXTRACT(DOW FROM e.engaged_timestamp)
        ORDER BY day_of_week, hour_of_day
        """
        
        df = pd.read_sql(query, db.bind)
        
        # Create pivot table for heatmap
        heatmap_pivot = df.pivot(index='day_of_week', columns='hour_of_day', values='engagements').fillna(0)
        
        # Create heatmap
        fig = px.imshow(heatmap_pivot, 
                        title='Engagement Heatmap: Day of Week vs Hour',
                        labels={'x': 'Hour of Day', 'y': 'Day of Week', 'color': 'Engagements'})
        
        fig.update_layout(height=600)
        
        # Return as HTML
        html_content = fig.to_html(include_plotlyjs=True)
        return HTMLResponse(content=html_content)
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error generating heatmap: {str(e)}")

@router.get("/post-performance-scatter")
async def get_post_performance_scatter(db=Depends(get_database_connection)):
    """Generate scatter plot: volume vs engagement per post"""
    try:
        query = """
        SELECT 
            p.post_id,
            p.title,
            a.name as author_name,
            c.name as category_name,
            p.content_length,
            COUNT(e.engagement_id) as total_engagements,
            COUNT(CASE WHEN e.type = 'view' THEN 1 END) as views
        FROM posts p
        JOIN authors a ON p.author_id = a.author_id
        JOIN categories c ON p.category_id = c.category_id
        LEFT JOIN engagements e ON p.post_id = e.post_id
        GROUP BY p.post_id, p.title, a.name, c.name, p.content_length
        ORDER BY p.content_length
        """
        
        df = pd.read_sql(query, db.bind)
        
        # Calculate engagement per 100 words
        df['engagement_per_100_words'] = (df['total_engagements'] / df['content_length'] * 100).round(2)
        
        # Create scatter plot
        fig = px.scatter(df, 
                         x='content_length', 
                         y='total_engagements',
                         size='views',
                         color='category_name',
                         hover_data=['title', 'author_name', 'engagement_per_100_words'],
                         title='Post Performance: Content Length vs Engagement',
                         labels={'content_length': 'Content Length (words)', 
                                'total_engagements': 'Total Engagements'})
        
        fig.update_layout(height=600)
        
        # Return as HTML
        html_content = fig.to_html(include_plotlyjs=True)
        return HTMLResponse(content=html_content)
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error generating scatter plot: {str(e)}")

@router.get("/author-performance")
async def get_author_performance_chart(db=Depends(get_database_connection)):
    """Generate author performance comparison chart"""
    try:
        query = """
        SELECT 
            a.name as author_name,
            c.name as category_name,
            COUNT(DISTINCT p.post_id) as post_count,
            COUNT(e.engagement_id) as total_engagements,
            ROUND(COUNT(e.engagement_id)::numeric / NULLIF(COUNT(DISTINCT p.post_id), 0), 2) as avg_engagement_per_post
        FROM authors a
        JOIN categories c ON a.author_category_id = c.category_id
        LEFT JOIN posts p ON a.author_id = p.author_id
        LEFT JOIN engagements e ON p.post_id = e.post_id
        GROUP BY a.name, c.name
        ORDER BY avg_engagement_per_post DESC
        """
        
        df = pd.read_sql(query, db.bind)
        
        # Create bar chart
        fig = px.bar(df, 
                     x='author_name', 
                     y='avg_engagement_per_post',
                     color='category_name',
                     title='Author Performance: Average Engagement per Post',
                     labels={'avg_engagement_per_post': 'Avg Engagement per Post', 'author_name': 'Author'})
        
        fig.update_layout(height=600, xaxis_tickangle=-45)
        
        # Return as HTML
        html_content = fig.to_html(include_plotlyjs=True)
        return HTMLResponse(content=html_content)
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error generating author performance chart: {str(e)}")

@router.get("/category-analysis")
async def get_category_analysis_chart(db=Depends(get_database_connection)):
    """Generate category performance analysis chart"""
    try:
        query = """
        SELECT 
            c.name as category_name,
            COUNT(DISTINCT p.post_id) as post_count,
            COUNT(e.engagement_id) as total_engagements,
            ROUND(COUNT(e.engagement_id)::numeric / NULLIF(COUNT(DISTINCT p.post_id), 0), 2) as avg_engagement_per_post
        FROM categories c
        LEFT JOIN posts p ON c.category_id = p.category_id
        LEFT JOIN engagements e ON p.post_id = e.post_id
        GROUP BY c.name
        ORDER BY total_engagements DESC
        """
        
        df = pd.read_sql(query, db.bind)
        
        # Create pie chart for engagement distribution
        fig = px.pie(df, 
                     values='total_engagements', 
                     names='category_name',
                     title='Engagement Distribution by Category')
        
        fig.update_layout(height=600)
        
        # Return as HTML
        html_content = fig.to_html(include_plotlyjs=True)
        return HTMLResponse(content=html_content)
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error generating category analysis chart: {str(e)}")

@router.get("/dashboard")
async def get_dashboard(db=Depends(get_database_connection)):
    """Generate complete dashboard with all charts"""
    try:
        # Simple dashboard with basic metrics
        query = """
        SELECT 
            'Total Authors' as metric,
            COUNT(DISTINCT a.author_id) as value
        FROM authors a
        UNION ALL
        SELECT 
            'Total Posts' as metric,
            COUNT(DISTINCT p.post_id) as value
        FROM posts p
        UNION ALL
        SELECT 
            'Total Engagements' as metric,
            COUNT(e.engagement_id) as value
        FROM engagements e
        UNION ALL
        SELECT 
            'Avg Engagement per Post' as metric,
            ROUND(COUNT(e.engagement_id)::numeric / NULLIF(COUNT(DISTINCT p.post_id), 0), 2) as value
        FROM posts p
        LEFT JOIN engagements e ON p.post_id = e.post_id
        """
        
        df = pd.read_sql(query, db.bind)
        
        # Create simple dashboard
        fig = go.Figure(data=[
            go.Bar(x=df['metric'], y=df['value'], name='Metrics')
        ])
        
        fig.update_layout(
            title='Jumper Media Analytics Dashboard',
            height=600,
            showlegend=False
        )
        
        # Return as HTML
        html_content = fig.to_html(include_plotlyjs=True)
        return HTMLResponse(content=html_content)
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error generating dashboard: {str(e)}")
