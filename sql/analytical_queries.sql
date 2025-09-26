-- assignment questions: top authors, time patterns, opportunity areas

-- ============================================================================
-- QUESTION A: top authors/categories by engagement over recent periods
-- ============================================================================

-- A1. Top authors by total engagement (last 30 days)
SELECT 
    a.author_id,
    a.name,
    c.name as category_name,
    COUNT(DISTINCT p.post_id) as post_count,
    COUNT(e.engagement_id) as total_engagements,
    COUNT(CASE WHEN e.type = 'view' THEN 1 END) as views,
    COUNT(CASE WHEN e.type = 'like' THEN 1 END) as likes,
    COUNT(CASE WHEN e.type = 'comment' THEN 1 END) as comments,
    COUNT(CASE WHEN e.type = 'share' THEN 1 END) as shares,
    ROUND(COUNT(e.engagement_id)::numeric / NULLIF(COUNT(DISTINCT p.post_id), 0), 2) as avg_engagement_per_post
FROM authors a
LEFT JOIN categories c ON a.author_category_id = c.category_id
LEFT JOIN posts p ON a.author_id = p.author_id 
    AND p.publish_timestamp >= NOW() - INTERVAL '30 days'
LEFT JOIN engagements e ON p.post_id = e.post_id
GROUP BY a.author_id, a.name, c.name
ORDER BY total_engagements DESC
LIMIT 10;

-- A2. Top categories by engagement (last 30 days)
SELECT 
    c.category_id,
    c.name as category_name,
    COUNT(DISTINCT p.post_id) as post_count,
    COUNT(e.engagement_id) as total_engagements,
    COUNT(CASE WHEN e.type = 'view' THEN 1 END) as views,
    COUNT(CASE WHEN e.type = 'like' THEN 1 END) as likes,
    COUNT(CASE WHEN e.type = 'comment' THEN 1 END) as comments,
    COUNT(CASE WHEN e.type = 'share' THEN 1 END) as shares,
    ROUND(COUNT(e.engagement_id)::numeric / NULLIF(COUNT(DISTINCT p.post_id), 0), 2) as avg_engagement_per_post
FROM categories c
LEFT JOIN posts p ON c.category_id = p.category_id 
    AND p.publish_timestamp >= NOW() - INTERVAL '30 days'
LEFT JOIN engagements e ON p.post_id = e.post_id
GROUP BY c.category_id, c.name
ORDER BY total_engagements DESC;

-- A3. Top authors by engagement (last 90 days)
SELECT 
    a.author_id,
    a.name,
    c.name as category_name,
    COUNT(DISTINCT p.post_id) as post_count,
    COUNT(e.engagement_id) as total_engagements,
    ROUND(COUNT(e.engagement_id)::numeric / NULLIF(COUNT(DISTINCT p.post_id), 0), 2) as avg_engagement_per_post
FROM authors a
LEFT JOIN categories c ON a.author_category_id = c.category_id
LEFT JOIN posts p ON a.author_id = p.author_id 
    AND p.publish_timestamp >= NOW() - INTERVAL '90 days'
LEFT JOIN engagements e ON p.post_id = e.post_id
GROUP BY a.author_id, a.name, c.name
ORDER BY total_engagements DESC
LIMIT 10;

-- ============================================================================
-- QUESTION B: Time-of-day / day-of-week patterns in engagement
-- ============================================================================

-- B1. Engagement by hour of day
SELECT 
    EXTRACT(HOUR FROM e.engaged_timestamp) as hour_of_day,
    COUNT(e.engagement_id) as total_engagements,
    COUNT(CASE WHEN e.type = 'view' THEN 1 END) as views,
    COUNT(CASE WHEN e.type = 'like' THEN 1 END) as likes,
    COUNT(CASE WHEN e.type = 'comment' THEN 1 END) as comments,
    COUNT(CASE WHEN e.type = 'share' THEN 1 END) as shares
FROM engagements e
WHERE e.engaged_timestamp >= NOW() - INTERVAL '30 days'
GROUP BY EXTRACT(HOUR FROM e.engaged_timestamp)
ORDER BY hour_of_day;

-- B2. Engagement by day of week
SELECT 
    EXTRACT(DOW FROM e.engaged_timestamp) as day_of_week,
    CASE EXTRACT(DOW FROM e.engaged_timestamp)
        WHEN 0 THEN 'Sunday'
        WHEN 1 THEN 'Monday'
        WHEN 2 THEN 'Tuesday'
        WHEN 3 THEN 'Wednesday'
        WHEN 4 THEN 'Thursday'
        WHEN 5 THEN 'Friday'
        WHEN 6 THEN 'Saturday'
    END as day_name,
    COUNT(e.engagement_id) as total_engagements,
    COUNT(CASE WHEN e.type = 'view' THEN 1 END) as views,
    COUNT(CASE WHEN e.type = 'like' THEN 1 END) as likes,
    COUNT(CASE WHEN e.type = 'comment' THEN 1 END) as comments,
    COUNT(CASE WHEN e.type = 'share' THEN 1 END) as shares
FROM engagements e
WHERE e.engaged_timestamp >= NOW() - INTERVAL '30 days'
GROUP BY EXTRACT(DOW FROM e.engaged_timestamp)
ORDER BY day_of_week;

-- B3. Engagement patterns by hour and day (heatmap data)
SELECT 
    EXTRACT(DOW FROM e.engaged_timestamp) as day_of_week,
    EXTRACT(HOUR FROM e.engaged_timestamp) as hour_of_day,
    COUNT(e.engagement_id) as total_engagements
FROM engagements e
WHERE e.engaged_timestamp >= NOW() - INTERVAL '30 days'
GROUP BY EXTRACT(DOW FROM e.engaged_timestamp), EXTRACT(HOUR FROM e.engaged_timestamp)
ORDER BY day_of_week, hour_of_day;

-- ============================================================================
-- QUESTION C: High volume, low engagement authors/categories (opportunity areas)
-- ============================================================================

-- C1. Authors with high posting volume but low engagement per post
WITH author_metrics AS (
    SELECT 
        a.author_id,
        a.name,
        c.name as category_name,
        COUNT(DISTINCT p.post_id) as post_count,
        COUNT(e.engagement_id) as total_engagements,
        ROUND(COUNT(e.engagement_id)::numeric / NULLIF(COUNT(DISTINCT p.post_id), 0), 2) as avg_engagement_per_post
    FROM authors a
    LEFT JOIN categories c ON a.author_category_id = c.category_id
    LEFT JOIN posts p ON a.author_id = p.author_id 
        AND p.publish_timestamp >= NOW() - INTERVAL '30 days'
    LEFT JOIN engagements e ON p.post_id = e.post_id
    GROUP BY a.author_id, a.name, c.name
)
SELECT 
    author_id,
    name,
    category_name,
    post_count,
    total_engagements,
    avg_engagement_per_post,
    -- Calculate opportunity score (high posts, low engagement)
    ROUND((post_count * 0.7) - (avg_engagement_per_post * 0.3), 2) as opportunity_score
FROM author_metrics
WHERE post_count >= 2  -- At least 2 posts
    AND avg_engagement_per_post < 5  -- Low engagement per post
ORDER BY opportunity_score DESC, post_count DESC;

-- C2. Categories with high volume but low engagement per post
WITH category_metrics AS (
    SELECT 
        c.category_id,
        c.name as category_name,
        COUNT(DISTINCT p.post_id) as post_count,
        COUNT(e.engagement_id) as total_engagements,
        ROUND(COUNT(e.engagement_id)::numeric / NULLIF(COUNT(DISTINCT p.post_id), 0), 2) as avg_engagement_per_post
    FROM categories c
    LEFT JOIN posts p ON c.category_id = p.category_id 
        AND p.publish_timestamp >= NOW() - INTERVAL '30 days'
    LEFT JOIN engagements e ON p.post_id = e.post_id
    GROUP BY c.category_id, c.name
)
SELECT 
    category_id,
    category_name,
    post_count,
    total_engagements,
    avg_engagement_per_post,
    -- Calculate opportunity score
    ROUND((post_count * 0.7) - (avg_engagement_per_post * 0.3), 2) as opportunity_score
FROM category_metrics
WHERE post_count >= 2  -- At least 2 posts
    AND avg_engagement_per_post < 5  -- Low engagement per post
ORDER BY opportunity_score DESC, post_count DESC;

-- C3. Posts with high content length but low engagement (content quality analysis)
SELECT 
    p.post_id,
    p.title,
    a.name as author_name,
    c.name as category_name,
    p.content_length,
    p.has_media,
    COUNT(e.engagement_id) as total_engagements,
    ROUND(COUNT(e.engagement_id)::numeric / NULLIF(p.content_length, 0) * 100, 2) as engagement_per_100_words
FROM posts p
LEFT JOIN authors a ON p.author_id = a.author_id
LEFT JOIN categories c ON p.category_id = c.category_id
LEFT JOIN engagements e ON p.post_id = e.post_id
WHERE p.publish_timestamp >= NOW() - INTERVAL '30 days'
GROUP BY p.post_id, p.title, a.name, c.name, p.content_length, p.has_media
HAVING p.content_length > 800  -- Long content
    AND COUNT(e.engagement_id) < 3  -- Low engagement
ORDER BY p.content_length DESC, total_engagements ASC;

-- ============================================================================
-- BONUS: Additional insights for deeper analysis
-- ============================================================================

-- D1. Engagement trends over time (daily)
SELECT 
    DATE(e.engaged_timestamp) as engagement_date,
    COUNT(e.engagement_id) as total_engagements,
    COUNT(CASE WHEN e.type = 'view' THEN 1 END) as views,
    COUNT(CASE WHEN e.type = 'like' THEN 1 END) as likes,
    COUNT(CASE WHEN e.type = 'comment' THEN 1 END) as comments,
    COUNT(CASE WHEN e.type = 'share' THEN 1 END) as shares
FROM engagements e
WHERE e.engaged_timestamp >= NOW() - INTERVAL '30 days'
GROUP BY DATE(e.engaged_timestamp)
ORDER BY engagement_date;

-- D2. Author performance comparison (engagement rate)
SELECT 
    a.author_id,
    a.name,
    c.name as category_name,
    COUNT(DISTINCT p.post_id) as post_count,
    COUNT(e.engagement_id) as total_engagements,
    ROUND(COUNT(e.engagement_id)::numeric / NULLIF(COUNT(DISTINCT p.post_id), 0), 2) as avg_engagement_per_post,
    -- Engagement rate calculation
    ROUND(COUNT(e.engagement_id)::numeric / NULLIF(COUNT(DISTINCT p.post_id), 0) / 10 * 100, 2) as engagement_rate_percent
FROM authors a
LEFT JOIN categories c ON a.author_category_id = c.category_id
LEFT JOIN posts p ON a.author_id = p.author_id 
    AND p.publish_timestamp >= NOW() - INTERVAL '30 days'
LEFT JOIN engagements e ON p.post_id = e.post_id
GROUP BY a.author_id, a.name, c.name
ORDER BY avg_engagement_per_post DESC;
