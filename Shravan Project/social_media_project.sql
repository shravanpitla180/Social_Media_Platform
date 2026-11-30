-- ============================================================
-- SOCIAL MEDIA DATABASE PROJECT
-- Pure MySQL 8.x - no other technology used
-- ============================================================
--
-- REQUIREMENT ANALYSIS
-- --------------------
-- The database stores a small social media platform:
--   * users      - accounts (unique username and email)
--   * profiles   - one profile per user (bio, birth date, location)
--   * posts      - text posts written by users
--   * comments   - comments on posts
--   * likes      - users liking posts (one like per user per post)
--   * follows    - users following other users (no self follow)
--
-- Rules:
--   - username and email must be unique
--   - a user can like a post only once
--   - a user cannot follow themselves or like their own post
--   - deleting a user removes their posts, comments, likes and follows
--   - deleting a post removes its comments and likes
--   - profile updated_at is refreshed automatically
--
-- ER DIAGRAM (text version)
-- -------------------------
--   users 1 --- 1 profiles
--   users 1 --- N posts
--   users 1 --- N comments
--   posts 1 --- N comments
--   users M --- N posts    (through likes)
--   users M --- N users    (through follows)
--
--   users(user_id PK, username, email, full_name, created_at)
--   profiles(profile_id PK, user_id FK UNIQUE, bio, date_of_birth,
--            location, updated_at)
--   posts(post_id PK, user_id FK, content, created_at)
--   comments(comment_id PK, post_id FK, user_id FK, content, created_at)
--   likes(like_id PK, user_id FK, post_id FK, created_at,
--         UNIQUE(user_id, post_id))
--   follows(follower_id FK, followed_id FK, created_at,
--           PRIMARY KEY(follower_id, followed_id))
-- ============================================================


-- ============================================================
-- 1. DATABASE AND TABLES
-- ============================================================

DROP DATABASE IF EXISTS social_media;
CREATE DATABASE social_media;
USE social_media;

-- users table
CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(30) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    full_name VARCHAR(80) NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- profiles table (one profile per user)
CREATE TABLE profiles (
    profile_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL UNIQUE,
    bio VARCHAR(255),
    date_of_birth DATE,
    location VARCHAR(80),
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_profiles_user FOREIGN KEY (user_id)
        REFERENCES users(user_id) ON DELETE CASCADE ON UPDATE CASCADE
);

-- posts table
CREATE TABLE posts (
    post_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    content VARCHAR(500) NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_posts_user FOREIGN KEY (user_id)
        REFERENCES users(user_id) ON DELETE CASCADE ON UPDATE CASCADE,
    INDEX idx_posts_user (user_id)
);

-- comments table
CREATE TABLE comments (
    comment_id INT AUTO_INCREMENT PRIMARY KEY,
    post_id INT NOT NULL,
    user_id INT NOT NULL,
    content VARCHAR(500) NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_comments_post FOREIGN KEY (post_id)
        REFERENCES posts(post_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_comments_user FOREIGN KEY (user_id)
        REFERENCES users(user_id) ON DELETE CASCADE ON UPDATE CASCADE,
    INDEX idx_comments_post (post_id)
);

-- likes table (one like per user per post)
CREATE TABLE likes (
    like_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    post_id INT NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_like UNIQUE (user_id, post_id),
    CONSTRAINT fk_likes_user FOREIGN KEY (user_id)
        REFERENCES users(user_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_likes_post FOREIGN KEY (post_id)
        REFERENCES posts(post_id) ON DELETE CASCADE ON UPDATE CASCADE
);

-- follows table (users following other users)
-- self follow is blocked by the trigger further down
CREATE TABLE follows (
    follower_id INT NOT NULL,
    followed_id INT NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (follower_id, followed_id),
    CONSTRAINT fk_follows_follower FOREIGN KEY (follower_id)
        REFERENCES users(user_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_follows_followed FOREIGN KEY (followed_id)
        REFERENCES users(user_id) ON DELETE CASCADE ON UPDATE CASCADE
);


-- ============================================================
-- 2. SAMPLE DATA (INSERT / UPDATE / DELETE)
-- ============================================================

-- users
INSERT INTO users (username, email, full_name) VALUES
('arjun',  'arjun@mail.com',  'Arjun Sharma'),
('priya',  'priya@mail.com',  'Priya Patel'),
('rahul',  'rahul@mail.com',  'Rahul Verma'),
('sneha',  'sneha@mail.com',  'Sneha Iyer'),
('amit',   'amit@mail.com',   'Amit Gupta'),
('kavita', 'kavita@mail.com', 'Kavita Rao');

-- profiles
INSERT INTO profiles (user_id, bio, date_of_birth, location) VALUES
(1, 'Full-stack learner. Coffee lover.', '2001-04-12', 'Mumbai'),
(2, 'Photography enthusiast and traveller.', '1999-11-02', 'Delhi'),
(3, 'Cricket fan. Foodie.', '2000-07-25', 'Bengaluru'),
(4, 'Designer by day, writer by night.', '2002-01-15', 'Pune'),
(5, 'Gym rat. Tech geek.', '1998-09-30', 'Chennai'),
(6, NULL, NULL, 'Kolkata');

-- posts
INSERT INTO posts (user_id, content) VALUES
(1, 'Hello world! My first post on this platform.'),
(1, 'Learning MySQL is fun, joins are powerful.'),
(2, 'Sunset from the hills today.'),
(3, 'Anyone up for a cricket match this weekend?'),
(4, 'New design drop coming soon!'),
(2, 'Travel tips: always carry a paper map.'),
(5, 'Leg day done. Feeling strong.'),
(1, 'Stored procedures make reusable logic easy.');

-- comments
INSERT INTO comments (post_id, user_id, content) VALUES
(1, 2, 'Welcome!'),
(1, 3, 'Great first post!'),
(3, 1, 'Beautiful capture!'),
(4, 5, 'Count me in.'),
(4, 2, 'Which ground?'),
(6, 3, 'Good advice.'),
(8, 4, 'Agreed, triggers are cool too.');

-- likes
INSERT INTO likes (user_id, post_id) VALUES
(2, 1), (3, 1), (4, 1),
(1, 3), (3, 3),
(1, 4), (5, 4),
(5, 2), (6, 2),
(3, 6),
(2, 5), (4, 5),
(1, 7),
(4, 8), (5, 8);

-- follows
INSERT INTO follows (follower_id, followed_id) VALUES
(2, 1), (3, 1), (4, 1), (5, 1), (6, 1),
(1, 2), (3, 2),
(1, 3), (4, 3),
(2, 4),
(1, 5),
(1, 6), (2, 6);

-- updates
UPDATE profiles SET bio = 'Full-stack learner. Coffee lover. MySQL fan.'
WHERE user_id = 1;

UPDATE posts SET content = 'Stored procedures make reusable logic easy. #MySQL'
WHERE post_id = 8;

UPDATE profiles SET location = 'Mumbai, India' WHERE location = 'Mumbai';

-- deletes
DELETE FROM comments WHERE comment_id = 5;

DELETE FROM likes WHERE user_id = 6 AND post_id = 2;

DELETE FROM follows WHERE follower_id = 4 AND followed_id = 3;


-- ============================================================
-- 3. SELECT QUERIES, JOINS AND SUBQUERIES
-- ============================================================

-- 1. all users, newest first
SELECT user_id, username, full_name, created_at
FROM users
ORDER BY created_at DESC;

-- 2. users with more than one post
SELECT u.username, COUNT(p.post_id) AS total_posts
FROM users u
JOIN posts p ON p.user_id = u.user_id
GROUP BY u.username
HAVING COUNT(p.post_id) > 1
ORDER BY total_posts DESC;

-- 3. posts with like counts, most liked first
SELECT p.post_id, p.content, u.username, COUNT(l.like_id) AS like_count
FROM posts p
JOIN users u ON u.user_id = p.user_id
LEFT JOIN likes l ON l.post_id = p.post_id
GROUP BY p.post_id, p.content, u.username
ORDER BY like_count DESC;

-- 4. users who have never posted
SELECT u.user_id, u.username, u.full_name
FROM users u
LEFT JOIN posts p ON p.user_id = u.user_id
WHERE p.post_id IS NULL;

-- 5. follower and following count for every user
SELECT u.username,
       (SELECT COUNT(*) FROM follows f WHERE f.followed_id = u.user_id) AS followers,
       (SELECT COUNT(*) FROM follows f WHERE f.follower_id = u.user_id) AS following
FROM users u
ORDER BY followers DESC;

-- 6. users who liked post 1
SELECT p.post_id, p.content, u.username, l.created_at AS liked_at
FROM likes l
JOIN users u ON u.user_id = l.user_id
JOIN posts p ON p.post_id = l.post_id
WHERE p.post_id = 1
ORDER BY l.created_at;

-- 7. same thing using a subquery
SELECT username
FROM users
WHERE user_id IN (SELECT user_id FROM likes WHERE post_id = 1);

-- 8. users who commented on someone else's post
SELECT DISTINCT u.username
FROM users u
WHERE EXISTS (
    SELECT 1
    FROM comments c
    WHERE c.user_id = u.user_id
      AND c.post_id IN (SELECT post_id FROM posts WHERE user_id <> u.user_id)
);

-- 9. average number of posts per user
SELECT ROUND(AVG(post_count), 2) AS avg_posts_per_user
FROM (
    SELECT user_id, COUNT(*) AS post_count
    FROM posts
    GROUP BY user_id
) AS user_posts;

-- 10. feed of user 1 (posts from people he follows)
SELECT u.username, p.content, p.created_at
FROM posts p
JOIN users u ON u.user_id = p.user_id
JOIN follows f ON f.followed_id = p.user_id
WHERE f.follower_id = 1
ORDER BY p.created_at DESC
LIMIT 10;

-- 11. comment count for each post
SELECT p.post_id, p.content, COUNT(c.comment_id) AS comment_count
FROM posts p
LEFT JOIN comments c ON c.post_id = p.post_id
GROUP BY p.post_id, p.content
ORDER BY comment_count DESC;

-- 12. top 5 most active users (posts + comments + likes given)
SELECT u.username,
       (SELECT COUNT(*) FROM posts p WHERE p.user_id = u.user_id) +
       (SELECT COUNT(*) FROM comments c WHERE c.user_id = u.user_id) +
       (SELECT COUNT(*) FROM likes l WHERE l.user_id = u.user_id) AS activity_score
FROM users u
ORDER BY activity_score DESC
LIMIT 5;


-- ============================================================
-- 4. VIEWS
-- ============================================================

-- user stats: posts, followers, following and likes received
CREATE VIEW v_user_stats AS
SELECT u.user_id,
       u.username,
       u.full_name,
       (SELECT COUNT(*) FROM posts p WHERE p.user_id = u.user_id) AS total_posts,
       (SELECT COUNT(*) FROM follows f WHERE f.followed_id = u.user_id) AS followers,
       (SELECT COUNT(*) FROM follows f WHERE f.follower_id = u.user_id) AS following,
       (SELECT COUNT(*) FROM likes l
        JOIN posts p ON p.post_id = l.post_id
        WHERE p.user_id = u.user_id) AS likes_received
FROM users u;

-- post summary with author, like count and comment count
CREATE VIEW v_post_summary AS
SELECT p.post_id,
       u.username,
       LEFT(p.content, 60) AS content_preview,
       p.created_at,
       (SELECT COUNT(*) FROM likes l WHERE l.post_id = p.post_id) AS like_count,
       (SELECT COUNT(*) FROM comments c WHERE c.post_id = p.post_id) AS comment_count
FROM posts p
JOIN users u ON u.user_id = p.user_id;

-- latest 10 posts
CREATE VIEW v_latest_posts AS
SELECT p.post_id, u.username, p.content, p.created_at
FROM posts p
JOIN users u ON u.user_id = p.user_id
ORDER BY p.created_at DESC
LIMIT 10;

-- quick checks
SELECT * FROM v_user_stats ORDER BY followers DESC;
SELECT * FROM v_post_summary ORDER BY like_count DESC;
SELECT * FROM v_latest_posts;


-- ============================================================
-- 5. STORED PROCEDURES
-- ============================================================

-- registers a user and creates the profile in one go
DELIMITER $$
CREATE PROCEDURE sp_register_user(
    IN p_username VARCHAR(30),
    IN p_email VARCHAR(100),
    IN p_fullname VARCHAR(80),
    IN p_bio VARCHAR(255)
)
BEGIN
    DECLARE v_user_id INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_username IS NULL OR TRIM(p_username) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Username cannot be empty';
    END IF;

    START TRANSACTION;

    INSERT INTO users (username, email, full_name)
    VALUES (p_username, p_email, p_fullname);

    SET v_user_id = LAST_INSERT_ID();

    INSERT INTO profiles (user_id, bio) VALUES (v_user_id, p_bio);

    COMMIT;

    SELECT v_user_id AS new_user_id, p_username AS username, 'Registered OK' AS status;
END$$
DELIMITER ;

-- adds a post for a user
DELIMITER $$
CREATE PROCEDURE sp_create_post(
    IN p_user_id INT,
    IN p_content VARCHAR(500)
)
BEGIN
    DECLARE v_post_id INT;

    IF NOT EXISTS (SELECT 1 FROM users WHERE user_id = p_user_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'User does not exist';
    END IF;

    IF p_content IS NULL OR TRIM(p_content) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Post content cannot be empty';
    END IF;

    INSERT INTO posts (user_id, content) VALUES (p_user_id, p_content);
    SET v_post_id = LAST_INSERT_ID();

    SELECT v_post_id AS new_post_id, p_user_id AS posted_by, 'Post created OK' AS status;
END$$
DELIMITER ;

-- feed for a user: posts from people they follow
DELIMITER $$
CREATE PROCEDURE sp_get_feed(IN p_user_id INT)
BEGIN
    SELECT u.username, p.content, p.created_at
    FROM posts p
    JOIN users u ON u.user_id = p.user_id
    JOIN follows f ON f.followed_id = p.user_id
    WHERE f.follower_id = p_user_id
    ORDER BY p.created_at DESC
    LIMIT 20;
END$$
DELIMITER ;

-- stats for one user, reuses the view
DELIMITER $$
CREATE PROCEDURE sp_user_stats(IN p_user_id INT)
BEGIN
    SELECT * FROM v_user_stats WHERE user_id = p_user_id;
END$$
DELIMITER ;

-- test calls
CALL sp_register_user('rohan', 'rohan@mail.com', 'Rohan Das', 'New here!');
CALL sp_create_post(1, 'Calling a stored procedure works!');
CALL sp_get_feed(1);
CALL sp_user_stats(1);


-- ============================================================
-- 6. TRIGGERS
-- ============================================================

-- stop users from following themselves
DELIMITER $$
CREATE TRIGGER trg_no_self_follow
BEFORE INSERT ON follows
FOR EACH ROW
BEGIN
    IF NEW.follower_id = NEW.followed_id THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A user cannot follow themselves';
    END IF;
END$$
DELIMITER ;

-- stop users from liking their own post
DELIMITER $$
CREATE TRIGGER trg_no_self_like
BEFORE INSERT ON likes
FOR EACH ROW
BEGIN
    DECLARE v_owner INT;

    SELECT user_id INTO v_owner FROM posts WHERE post_id = NEW.post_id;

    IF v_owner = NEW.user_id THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A user cannot like their own post';
    END IF;
END$$
DELIMITER ;

-- keep updated_at fresh whenever a profile is edited
DELIMITER $$
CREATE TRIGGER trg_profile_touch
BEFORE UPDATE ON profiles
FOR EACH ROW
BEGIN
    SET NEW.updated_at = CURRENT_TIMESTAMP;
END$$
DELIMITER ;

-- small audit table for deleted accounts
CREATE TABLE user_delete_audit (
    audit_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    username VARCHAR(30) NOT NULL,
    deleted_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- log the username before the account is deleted
DELIMITER $$
CREATE TRIGGER trg_audit_user_delete
BEFORE DELETE ON users
FOR EACH ROW
BEGIN
    INSERT INTO user_delete_audit (user_id, username)
    VALUES (OLD.user_id, OLD.username);
END$$
DELIMITER ;

-- demo: update a profile, then check the audit table
UPDATE profiles SET bio = 'Updated bio via trigger demo.' WHERE user_id = 2;

SELECT * FROM user_delete_audit;


-- ============================================================
-- 7. TRANSACTIONS
-- ============================================================

-- 1. register a user and profile together
-- if the profile insert fails, the user insert is rolled back too
START TRANSACTION;

INSERT INTO users (username, email, full_name)
VALUES ('neha_tx', 'neha_tx@mail.com', 'Neha Transaction Demo');

INSERT INTO profiles (user_id, bio)
VALUES (LAST_INSERT_ID(), 'Created inside a transaction');

COMMIT;

SELECT * FROM users WHERE username = 'neha_tx';

-- 2. rollback demo - this user should not exist afterwards
START TRANSACTION;

INSERT INTO users (username, email, full_name)
VALUES ('ghost_user', 'ghost@mail.com', 'Should not exist');

ROLLBACK;

SELECT * FROM users WHERE username = 'ghost_user';  -- 0 rows

-- 3. delete an account as one unit
-- posts, comments, likes and follows go away through ON DELETE CASCADE
SELECT 'before' AS stage,
       (SELECT COUNT(*) FROM users) AS users,
       (SELECT COUNT(*) FROM posts) AS posts,
       (SELECT COUNT(*) FROM comments) AS comments,
       (SELECT COUNT(*) FROM likes) AS likes;

START TRANSACTION;
DELETE FROM users WHERE username = 'kavita';
COMMIT;

SELECT 'after' AS stage,
       (SELECT COUNT(*) FROM users) AS users,
       (SELECT COUNT(*) FROM posts) AS posts,
       (SELECT COUNT(*) FROM comments) AS comments,
       (SELECT COUNT(*) FROM likes) AS likes;

-- the delete trigger should have logged kavita here
SELECT * FROM user_delete_audit;

-- 4. move rahul's followers over to sneha in one transaction
SET @rahul_id = (SELECT user_id FROM users WHERE username = 'rahul');
SET @sneha_id = (SELECT user_id FROM users WHERE username = 'sneha');

START TRANSACTION;

-- skip anyone who already follows sneha, and skip sneha herself
INSERT INTO follows (follower_id, followed_id)
SELECT f.follower_id, @sneha_id
FROM follows f
WHERE f.followed_id = @rahul_id
  AND f.follower_id <> @sneha_id
  AND NOT EXISTS (
      SELECT 1 FROM follows x
      WHERE x.follower_id = f.follower_id
        AND x.followed_id = @sneha_id
  );

DELETE FROM follows WHERE followed_id = @rahul_id;

COMMIT;

SELECT u1.username AS follower, u2.username AS followed
FROM follows f
JOIN users u1 ON u1.user_id = f.follower_id
JOIN users u2 ON u2.user_id = f.followed_id
ORDER BY u1.username, u2.username;
