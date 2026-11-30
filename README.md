# Social Media Platform Database

A relational database project for a small social media platform, implemented in MySQL 8. It models user accounts, profiles, posts, comments, likes, and follows, with example SQL for common platform operations and reports.

## Project contents

The project is implemented in the SQL script:

- `Shravan Project/social_media_project.sql` — creates the database and tables, inserts sample records, and demonstrates queries and database features.

## Database schema

The script defines seven tables:

| Table | Purpose |
| --- | --- |
| `users` | User accounts with unique usernames and email addresses |
| `profiles` | Optional one-to-one profile details for a user |
| `posts` | Text posts authored by users |
| `comments` | Comments written by users on posts |
| `likes` | User likes on posts, with one like allowed per user per post |
| `follows` | Directed user-to-user following relationships |
| `user_delete_audit` | Username and user ID snapshot recorded when an account is deleted |

```mermaid
erDiagram
    USERS ||--o| PROFILES : has
    USERS ||--o{ POSTS : authors
    USERS ||--o{ COMMENTS : writes
    POSTS ||--o{ COMMENTS : receives
    USERS ||--o{ LIKES : makes
    POSTS ||--o{ LIKES : receives
    USERS ||--o{ FOLLOWS : follower
    USERS ||--o{ FOLLOWS : followed

    USERS {
        int user_id PK
        varchar username UK
        varchar email UK
        varchar full_name
        datetime created_at
    }
    PROFILES {
        int profile_id PK
        int user_id FK, UK
        varchar bio
        date date_of_birth
        varchar location
        datetime updated_at
    }
    POSTS {
        int post_id PK
        int user_id FK
        varchar content
        datetime created_at
    }
    COMMENTS {
        int comment_id PK
        int post_id FK
        int user_id FK
        varchar content
        datetime created_at
    }
    LIKES {
        int like_id PK
        int user_id FK
        int post_id FK
        datetime created_at
    }
    FOLLOWS {
        int follower_id PK, FK
        int followed_id PK, FK
        datetime created_at
    }
    USER_DELETE_AUDIT {
        int audit_id PK
        int user_id
        varchar username
        datetime deleted_at
    }
```

`likes` and `follows` resolve many-to-many relationships. The pair `(user_id, post_id)` is unique in `likes`; `follows` uses `(follower_id, followed_id)` as its composite primary key. `user_delete_audit` intentionally has no foreign key so the deletion record remains after the user is removed.

## Features demonstrated

- **Constraints and relationships:** primary keys, foreign keys, unique values, and cascading deletes/updates.
- **Sample data and CRUD:** inserts, updates, and deletes across the social media tables.
- **Queries:** 12 examples using joins, aggregation, subqueries, and filtering.
- **Views:** `v_user_stats`, `v_post_summary`, and `v_latest_posts`.
- **Stored procedures:** user registration, post creation, feed retrieval, and user statistics.
- **Triggers:** prevent self-follows and self-likes on insert, refresh profile `updated_at`, and record account deletions.
- **Transactions:** examples of commit, rollback, account deletion, and moving followers.

## Requirements

- MySQL Server 8.0 or later
- MySQL Workbench or the MySQL command-line client

## Run the project

1. Extract the project files and open `social_media_project.sql` in MySQL Workbench, or open a terminal in the folder containing the SQL file.
2. Run the entire script against your MySQL 8 server.

Using the MySQL command-line client from the directory containing the script:

```bash
mysql -u YOUR_MYSQL_USERNAME -p < "Shravan Project/social_media_project.sql"
```

If the SQL file is in the current directory, use:

```bash
mysql -u YOUR_MYSQL_USERNAME -p < social_media_project.sql
```

The script creates and selects a database named `social_media`. It also includes demo updates, deletes, stored-procedure calls, and transactions, so running it demonstrates those operations as well as creating the schema.

> **Important:** The script begins with `DROP DATABASE IF EXISTS social_media`. Running it deletes and recreates an existing `social_media` database. Back up any data you need before running it.

## Business rules represented

- Each username and email must be unique.
- A user can have zero or one profile; each profile belongs to one user.
- A user can like a particular post only once.
- Self-following and liking one’s own post are blocked by insert triggers.
- Deleting a user cascades to their profiles, posts, comments, likes, and follows; the audit trigger records a user snapshot before deletion.
- Deleting a post cascades to its comments and likes.

## Notes

- The self-follow and self-like checks are implemented for inserts. The SQL script does not include corresponding checks for updates to those key columns.
- The project is database-only; it does not include a web or mobile application interface.
