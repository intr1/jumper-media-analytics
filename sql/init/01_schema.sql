-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Categories table (lookup table for better performance)
CREATE TABLE IF NOT EXISTS categories (
    category_id SERIAL PRIMARY KEY,
    uuid UUID DEFAULT uuid_generate_v4() UNIQUE NOT NULL,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Authors table
CREATE TABLE IF NOT EXISTS authors (
    author_id SERIAL PRIMARY KEY,
    uuid UUID DEFAULT uuid_generate_v4() UNIQUE NOT NULL,
    name VARCHAR(255) NOT NULL,
    joined_date DATE NOT NULL,
    author_category_id INTEGER NOT NULL REFERENCES categories(category_id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Posts table
CREATE TABLE IF NOT EXISTS posts (
    post_id SERIAL PRIMARY KEY,
    uuid UUID DEFAULT uuid_generate_v4() UNIQUE NOT NULL,
    author_id INTEGER NOT NULL REFERENCES authors(author_id) ON DELETE CASCADE,
    category_id INTEGER NOT NULL REFERENCES categories(category_id),
    publish_timestamp TIMESTAMP NOT NULL,
    title VARCHAR(500) NOT NULL,
    content_length INTEGER NOT NULL DEFAULT 0,
    has_media BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Engagements table
CREATE TABLE IF NOT EXISTS engagements (
    engagement_id SERIAL PRIMARY KEY,
    uuid UUID DEFAULT uuid_generate_v4() UNIQUE NOT NULL,
    post_id INTEGER NOT NULL REFERENCES posts(post_id) ON DELETE CASCADE,
    type VARCHAR(20) NOT NULL CHECK (type IN ('view', 'like', 'comment', 'share')),
    user_id INTEGER,
    engaged_timestamp TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Post metadata table
CREATE TABLE IF NOT EXISTS post_metadata (
    post_id INTEGER PRIMARY KEY REFERENCES posts(post_id) ON DELETE CASCADE,
    tags TEXT[],
    is_promoted BOOLEAN NOT NULL DEFAULT FALSE,
    language VARCHAR(10) NOT NULL DEFAULT 'en',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Users table (optional)
CREATE TABLE IF NOT EXISTS users (
    user_id SERIAL PRIMARY KEY,
    uuid UUID DEFAULT uuid_generate_v4() UNIQUE NOT NULL,
    signup_date DATE NOT NULL,
    country VARCHAR(100),
    user_segment VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Performance Indexes
-- Categories indexes
CREATE INDEX IF NOT EXISTS idx_categories_name ON categories(name);
CREATE INDEX IF NOT EXISTS idx_categories_uuid ON categories(uuid);

-- Authors indexes
CREATE INDEX IF NOT EXISTS idx_authors_category_id ON authors(author_category_id);
CREATE INDEX IF NOT EXISTS idx_authors_joined_date ON authors(joined_date);
CREATE INDEX IF NOT EXISTS idx_authors_uuid ON authors(uuid);

-- Posts indexes
CREATE INDEX IF NOT EXISTS idx_posts_author_id ON posts(author_id);
CREATE INDEX IF NOT EXISTS idx_posts_category_id ON posts(category_id);
-- Timestamp index for time-based analytics (assignment requirement)
CREATE INDEX IF NOT EXISTS idx_posts_publish_timestamp ON posts(publish_timestamp);
-- Composite indexes for common query patterns
CREATE INDEX IF NOT EXISTS idx_posts_author_category ON posts(author_id, category_id);
CREATE INDEX IF NOT EXISTS idx_posts_author_timestamp ON posts(author_id, publish_timestamp);
CREATE INDEX IF NOT EXISTS idx_posts_category_timestamp ON posts(category_id, publish_timestamp);
CREATE INDEX IF NOT EXISTS idx_posts_uuid ON posts(uuid);

-- Engagements indexes
CREATE INDEX IF NOT EXISTS idx_engagements_post_id ON engagements(post_id);
CREATE INDEX IF NOT EXISTS idx_engagements_type ON engagements(type);
CREATE INDEX IF NOT EXISTS idx_engagements_timestamp ON engagements(engaged_timestamp);
CREATE INDEX IF NOT EXISTS idx_engagements_post_type ON engagements(post_id, type);
CREATE INDEX IF NOT EXISTS idx_engagements_timestamp_type ON engagements(engaged_timestamp, type);
CREATE INDEX IF NOT EXISTS idx_engagements_uuid ON engagements(uuid);

-- Post metadata indexes
CREATE INDEX IF NOT EXISTS idx_post_metadata_promoted ON post_metadata(is_promoted);
CREATE INDEX IF NOT EXISTS idx_post_metadata_language ON post_metadata(language);

-- Users indexes
CREATE INDEX IF NOT EXISTS idx_users_country ON users(country);
CREATE INDEX IF NOT EXISTS idx_users_segment ON users(user_segment);
CREATE INDEX IF NOT EXISTS idx_users_signup_date ON users(signup_date);
CREATE INDEX IF NOT EXISTS idx_users_uuid ON users(uuid);

-- Composite indexes for common query patterns
CREATE INDEX IF NOT EXISTS idx_engagements_post_timestamp_type ON engagements(post_id, engaged_timestamp, type);
CREATE INDEX IF NOT EXISTS idx_posts_author_category_timestamp ON posts(author_id, category_id, publish_timestamp);

-- Update triggers for updated_at timestamps
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_authors_updated_at BEFORE UPDATE ON authors
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_posts_updated_at BEFORE UPDATE ON posts
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_post_metadata_updated_at BEFORE UPDATE ON post_metadata
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
