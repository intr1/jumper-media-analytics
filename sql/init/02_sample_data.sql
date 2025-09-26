-- Sample data for Jumper Media Analytics
-- This data will be used for analysis and testing

-- Insert categories first
INSERT INTO categories (category_id, name, description) VALUES
(1, 'Tech', 'Technology and software development content'),
(2, 'Lifestyle', 'Personal development and wellness content'),
(3, 'Business', 'Business strategy and entrepreneurship content');

-- Insert sample authors
INSERT INTO authors (author_id, name, joined_date, author_category_id) VALUES
(1, 'Alice Johnson', '2020-01-14', 1),
(2, 'Bob Smith', '2019-06-30', 2),
(3, 'Carlos Rodriguez', '2021-11-05', 1),
(4, 'Diana Chen', '2020-08-22', 3),
(5, 'Emma Wilson', '2021-03-15', 2),
(6, 'Frank Miller', '2019-12-10', 1),
(7, 'Grace Lee', '2022-01-20', 3),
(8, 'Henry Brown', '2020-05-08', 2);

-- Insert sample posts
INSERT INTO posts (post_id, author_id, category_id, publish_timestamp, title, content_length, has_media) VALUES
(101, 1, 1, '2025-08-01 10:15:00', 'Deep Dive into PostgreSQL Optimization', 1200, true),
(102, 2, 2, '2025-08-02 17:30:00', '5 Morning Routines That Changed My Life', 800, false),
(103, 3, 1, '2025-08-03 08:45:00', 'Why We Love SQL: A Developer''s Perspective', 950, true),
(104, 4, 3, '2025-08-04 14:20:00', 'Data-Driven Decision Making in 2025', 1100, true),
(105, 5, 2, '2025-08-05 09:30:00', 'Sustainable Living: Small Changes, Big Impact', 750, false),
(106, 1, 1, '2025-08-06 16:45:00', 'Building Scalable APIs with FastAPI', 1300, true),
(107, 6, 1, '2025-08-07 11:15:00', 'Machine Learning for Beginners', 1000, true),
(108, 7, 3, '2025-08-08 13:30:00', 'Remote Work Best Practices', 900, false),
(109, 8, 2, '2025-08-09 15:00:00', 'Digital Detox: Finding Balance', 650, true),
(110, 2, 2, '2025-08-10 12:00:00', 'Healthy Eating on a Budget', 700, false);

-- Insert sample engagements
INSERT INTO engagements (engagement_id, post_id, type, user_id, engaged_timestamp) VALUES
-- Post 101 engagements
(2001, 101, 'view', 501, '2025-08-01 10:16:00'),
(2002, 101, 'like', 502, '2025-08-01 10:17:00'),
(2003, 101, 'view', 503, '2025-08-01 10:18:00'),
(2004, 101, 'share', 504, '2025-08-01 11:00:00'),
(2005, 101, 'comment', 505, '2025-08-01 11:15:00'),
(2006, 101, 'like', 506, '2025-08-01 11:20:00'),
(2007, 101, 'view', 507, '2025-08-01 12:00:00'),

-- Post 102 engagements
(2008, 102, 'view', 508, '2025-08-02 17:45:00'),
(2009, 102, 'like', 509, '2025-08-02 18:00:00'),
(2010, 102, 'comment', 510, '2025-08-02 18:15:00'),
(2011, 102, 'view', 511, '2025-08-02 19:00:00'),
(2012, 102, 'share', 512, '2025-08-02 19:30:00'),

-- Post 103 engagements
(2013, 103, 'view', 513, '2025-08-03 09:00:00'),
(2014, 103, 'like', 514, '2025-08-03 09:15:00'),
(2015, 103, 'view', 515, '2025-08-03 10:00:00'),
(2016, 103, 'comment', 516, '2025-08-03 10:30:00'),
(2017, 103, 'like', 517, '2025-08-03 11:00:00'),
(2018, 103, 'share', 518, '2025-08-03 11:30:00'),

-- Post 104 engagements
(2019, 104, 'view', 519, '2025-08-04 14:30:00'),
(2020, 104, 'like', 520, '2025-08-04 15:00:00'),
(2021, 104, 'view', 521, '2025-08-04 15:30:00'),
(2022, 104, 'comment', 522, '2025-08-04 16:00:00'),
(2023, 104, 'share', 523, '2025-08-04 16:30:00'),

-- Post 105 engagements
(2024, 105, 'view', 524, '2025-08-05 10:00:00'),
(2025, 105, 'like', 525, '2025-08-05 10:15:00'),
(2026, 105, 'view', 526, '2025-08-05 11:00:00'),

-- Post 106 engagements
(2027, 106, 'view', 527, '2025-08-06 17:00:00'),
(2028, 106, 'like', 528, '2025-08-06 17:15:00'),
(2029, 106, 'view', 529, '2025-08-06 18:00:00'),
(2030, 106, 'comment', 530, '2025-08-06 18:30:00'),
(2031, 106, 'share', 531, '2025-08-06 19:00:00'),
(2032, 106, 'like', 532, '2025-08-06 19:15:00'),

-- Post 107 engagements
(2033, 107, 'view', 533, '2025-08-07 11:30:00'),
(2034, 107, 'like', 534, '2025-08-07 12:00:00'),
(2035, 107, 'view', 535, '2025-08-07 12:30:00'),
(2036, 107, 'comment', 536, '2025-08-07 13:00:00'),

-- Post 108 engagements
(2037, 108, 'view', 537, '2025-08-08 14:00:00'),
(2038, 108, 'like', 538, '2025-08-08 14:15:00'),
(2039, 108, 'view', 539, '2025-08-08 15:00:00'),
(2040, 108, 'share', 540, '2025-08-08 15:30:00'),

-- Post 109 engagements
(2041, 109, 'view', 541, '2025-08-09 15:30:00'),
(2042, 109, 'like', 542, '2025-08-09 16:00:00'),
(2043, 109, 'view', 543, '2025-08-09 16:30:00'),

-- Post 110 engagements
(2044, 110, 'view', 544, '2025-08-10 12:30:00'),
(2045, 110, 'like', 545, '2025-08-10 13:00:00'),
(2046, 110, 'view', 546, '2025-08-10 13:30:00'),
(2047, 110, 'comment', 547, '2025-08-10 14:00:00');

-- Insert sample post metadata
INSERT INTO post_metadata (post_id, tags, is_promoted, language) VALUES
(101, ARRAY['SQL', 'Optimization', 'Database'], false, 'en'),
(102, ARRAY['Wellness', 'Morning', 'Routine'], true, 'en'),
(103, ARRAY['SQL', 'Postgres', 'Tips'], false, 'en'),
(104, ARRAY['Business', 'Analytics', 'Data'], true, 'en'),
(105, ARRAY['Sustainability', 'Lifestyle', 'Environment'], false, 'en'),
(106, ARRAY['API', 'FastAPI', 'Python'], false, 'en'),
(107, ARRAY['Machine Learning', 'AI', 'Tutorial'], true, 'en'),
(108, ARRAY['Remote Work', 'Productivity', 'Business'], false, 'en'),
(109, ARRAY['Digital Detox', 'Wellness', 'Balance'], false, 'en'),
(110, ARRAY['Health', 'Budget', 'Nutrition'], false, 'en');

-- Insert sample users
INSERT INTO users (user_id, signup_date, country, user_segment) VALUES
(501, '2025-01-10', 'US', 'free'),
(502, '2025-02-12', 'UK', 'subscriber'),
(503, '2024-12-05', 'US', 'trial'),
(504, '2025-03-15', 'CA', 'subscriber'),
(505, '2025-03-20', 'GE', 'free');
