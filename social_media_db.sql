-- PostgreSQL Practical Assessment: Social Media Database
-- Beginner guide and complete psql script.
-- Run this file with: psql -U postgres -f PostgreSQL_Practical_Assessment.sql
-- The database creation section uses psql commands. In pgAdmin, create the database
-- manually first, then open this file in Query Tool connected to social_media_db
-- and run from the DROP TABLE line onward.
-- WARNING: The DROP TABLE statements below reset these four practice tables each run.

-- TASK 1: Create and connect to the database.
\connect postgres
SELECT format('CREATE DATABASE %I', 'social_media_db')
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'social_media_db')\gexec
\connect social_media_db

-- TASK 2: Create tables.
-- CASCADE means deleting a post also deletes its comments and likes.
DROP TABLE IF EXISTS likes, comments, posts, users CASCADE;

CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    full_name VARCHAR(100) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE posts (
    post_id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    content TEXT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE comments (
    comment_id SERIAL PRIMARY KEY,
    post_id INTEGER NOT NULL REFERENCES posts(post_id) ON DELETE CASCADE,
    user_id INTEGER NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    comment_text TEXT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE likes (
    like_id SERIAL PRIMARY KEY,
    post_id INTEGER NOT NULL REFERENCES posts(post_id) ON DELETE CASCADE,
    user_id INTEGER NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (post_id, user_id) -- one like per user per post
);

-- TASK 3: Insert sample data.
-- IDs are specified so the relationships are easy to follow in a first exercise.
INSERT INTO users (user_id, username, email, full_name, created_at) VALUES
(1, 'amina_k', 'amina@example.com', 'Amina Kamau', '2025-01-05 09:00:00'),
(2, 'brian_m', 'brian@example.com', 'Brian Mwangi', '2025-01-06 10:00:00'),
(3, 'alice_w', 'alice@example.com', 'Alice Wanjiku', '2025-01-07 11:00:00'),
(4, 'david_o', 'david@example.com', 'David Otieno', '2025-01-08 12:00:00'),
(5, 'faith_n', 'faith@example.com', 'Faith Njeri', '2025-01-09 13:00:00');

INSERT INTO posts (post_id, user_id, content, created_at) VALUES
(1, 1, 'Hello everyone! I am excited to join this community.', '2025-02-01 08:00:00'),
(2, 2, 'Learning PostgreSQL one query at a time.', '2025-02-02 09:30:00'),
(3, 3, 'A beautiful morning for a walk.', '2025-02-03 07:15:00'),
(4, 1, 'Today I learned how foreign keys connect tables.', '2025-02-04 18:20:00'),
(5, 4, 'Sharing a simple recipe I tried this weekend.', '2025-02-05 12:00:00'),
(6, 4, 'What is everyone reading this week?', '2025-02-06 14:45:00'),
(7, 2, 'Small steps every day lead to big progress.', '2025-02-07 16:10:00'),
(8, 3, 'Enjoying a quiet afternoon offline.', '2025-02-08 15:00:00');

INSERT INTO comments (comment_id, post_id, user_id, comment_text, created_at) VALUES
(1, 1, 2, 'Welcome to the community!', '2025-02-01 08:30:00'),
(2, 1, 3, 'Great to have you here.', '2025-02-01 08:45:00'),
(3, 2, 1, 'Keep going, you are doing great.', '2025-02-02 10:00:00'),
(4, 2, 4, 'PostgreSQL is fun to learn.', '2025-02-02 10:20:00'),
(5, 3, 5, 'That sounds lovely.', '2025-02-03 08:00:00'),
(6, 4, 2, 'Foreign keys help protect related data.', '2025-02-04 19:00:00'),
(7, 4, 3, 'That was useful to learn too.', '2025-02-04 19:15:00'),
(8, 5, 1, 'Please share the recipe!', '2025-02-05 12:30:00'),
(9, 6, 4, 'I am reading a mystery novel.', '2025-02-06 15:00:00'),
(10, 7, 5, 'A good reminder.', '2025-02-07 17:00:00');

INSERT INTO likes (like_id, post_id, user_id, created_at) VALUES
(1, 1, 2, '2025-02-01 08:35:00'),
(2, 1, 3, '2025-02-01 08:40:00'),
(3, 1, 4, '2025-02-01 09:00:00'),
(4, 2, 1, '2025-02-02 10:00:00'),
(5, 2, 3, '2025-02-02 10:05:00'),
(6, 2, 5, '2025-02-02 10:10:00'),
(7, 3, 1, '2025-02-03 08:10:00'),
(8, 3, 2, '2025-02-03 08:15:00'),
(9, 4, 2, '2025-02-04 20:00:00'),
(10, 5, 3, '2025-02-05 13:00:00'),
(11, 6, 1, '2025-02-06 15:30:00'),
(12, 7, 4, '2025-02-07 18:00:00'),
(13, 8, 1, '2025-02-08 15:30:00');

-- Keep each SERIAL counter ready for the next automatically generated ID.
SELECT setval(pg_get_serial_sequence('users', 'user_id'), (SELECT MAX(user_id) FROM users));
SELECT setval(pg_get_serial_sequence('posts', 'post_id'), (SELECT MAX(post_id) FROM posts));
SELECT setval(pg_get_serial_sequence('comments', 'comment_id'), (SELECT MAX(comment_id) FROM comments));
SELECT setval(pg_get_serial_sequence('likes', 'like_id'), (SELECT MAX(like_id) FROM likes));

-- TASK 4: Retrieve data.
-- 1. Show all users.
SELECT * FROM users ORDER BY user_id;

-- 2. Show all posts.
SELECT * FROM posts ORDER BY post_id;

-- 3. Show all comments.
SELECT * FROM comments ORDER BY comment_id;

-- 4. Show posts by one particular user (here, username amina_k).
SELECT * FROM posts WHERE user_id = (SELECT user_id FROM users WHERE username = 'amina_k');

-- 5. Usernames that start with the letter a (ILIKE ignores case).
SELECT * FROM users WHERE username ILIKE 'a%';

-- 6. Posts created after a chosen date.
SELECT * FROM posts WHERE created_at > TIMESTAMP '2025-02-04 00:00:00';

-- 7. Posts newest first.
SELECT * FROM posts ORDER BY created_at DESC;

-- 8-10. Counts.
SELECT COUNT(*) AS total_users FROM users;
SELECT COUNT(*) AS total_posts FROM posts;
SELECT COUNT(*) AS total_comments FROM comments;

-- TASK 5: Combine data using JOIN.
-- 1. Each post with its author's username.
SELECT p.post_id, p.content, u.username, p.created_at
FROM posts AS p JOIN users AS u ON u.user_id = p.user_id
ORDER BY p.post_id;

-- 2. Each comment with the commenter's username.
SELECT c.comment_id, c.comment_text, u.username, c.created_at
FROM comments AS c JOIN users AS u ON u.user_id = c.user_id
ORDER BY c.comment_id;

-- 3. Each comment with the post it belongs to.
SELECT c.comment_id, c.comment_text, p.post_id, p.content AS post_content
FROM comments AS c JOIN posts AS p ON p.post_id = c.post_id
ORDER BY c.comment_id;

-- 4. All posts and any comments. LEFT JOIN keeps posts with no comments.
SELECT p.post_id, p.content, c.comment_id, c.comment_text
FROM posts AS p LEFT JOIN comments AS c ON c.post_id = p.post_id
ORDER BY p.post_id, c.comment_id;

-- 5. Each post and its like count. LEFT JOIN shows posts with zero likes too.
SELECT p.post_id, p.content, COUNT(l.like_id) AS like_count
FROM posts AS p LEFT JOIN likes AS l ON l.post_id = p.post_id
GROUP BY p.post_id, p.content
ORDER BY p.post_id;

-- 6. Usernames alongside their posts.
SELECT u.username, p.post_id, p.content
FROM users AS u JOIN posts AS p ON p.user_id = u.user_id
ORDER BY u.username, p.post_id;

-- TASK 6: Update and delete data.
-- These examples change the sample data when run. Change the IDs/values as needed.
UPDATE users SET full_name = 'Amina K. Kamau' WHERE user_id = 1;
UPDATE posts SET content = 'Learning PostgreSQL with practice and patience.' WHERE post_id = 2;
DELETE FROM comments WHERE comment_id = 10;
-- Because of ON DELETE CASCADE, deleting this post also removes its comments/likes.
DELETE FROM posts WHERE post_id = 8;

-- TASK 7: Modify the database.
ALTER TABLE users ADD COLUMN bio TEXT;
ALTER TABLE users ADD COLUMN profile_picture TEXT;
ALTER TABLE users ALTER COLUMN username TYPE VARCHAR(100);
CREATE INDEX idx_posts_user_id ON posts(user_id);

-- TASK 8: Final challenge.
-- 1. Count posts per user, including users with zero posts.
SELECT u.username, COUNT(p.post_id) AS post_count
FROM users AS u LEFT JOIN posts AS p ON p.user_id = u.user_id
GROUP BY u.user_id, u.username
ORDER BY u.username;

-- 2. Five most-liked posts, including author and like count.
SELECT p.content, u.username, COUNT(l.like_id) AS like_count
FROM posts AS p
JOIN users AS u ON u.user_id = p.user_id
LEFT JOIN likes AS l ON l.post_id = p.post_id
GROUP BY p.post_id, p.content, u.username
ORDER BY like_count DESC, p.post_id
LIMIT 5;

-- 3. Users who have never created a post.
SELECT u.user_id, u.username
FROM users AS u LEFT JOIN posts AS p ON p.user_id = u.user_id
WHERE p.post_id IS NULL;

-- 4. Username, post content and each comment for posts that have comments.
SELECT u.username, p.content AS post_content, c.comment_text
FROM posts AS p
JOIN users AS u ON u.user_id = p.user_id
JOIN comments AS c ON c.post_id = p.post_id
ORDER BY p.post_id, c.comment_id;

