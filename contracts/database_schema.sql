-- Database Schema Contract for Python SQLite Todo App
-- Version: 1.0
-- Created: 2025-09-04
-- PEP8 Compliant: Database naming follows Python conventions

-- ============================================================================
-- SCHEMA DEFINITION
-- ============================================================================

-- Main tasks table
CREATE TABLE IF NOT EXISTS tasks (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    title TEXT NOT NULL 
        CHECK(length(trim(title)) > 0 AND length(title) <= 200),
    description TEXT 
        CHECK(description IS NULL OR length(description) <= 1000),
    completed BOOLEAN NOT NULL DEFAULT 0
        CHECK(completed IN (0, 1)),
    created_at TEXT NOT NULL 
        DEFAULT (datetime('now', 'localtime'))
        CHECK(datetime(created_at) IS NOT NULL),
    updated_at TEXT NOT NULL 
        DEFAULT (datetime('now', 'localtime'))
        CHECK(datetime(updated_at) IS NOT NULL)
);

-- ============================================================================
-- INDEXES FOR PERFORMANCE
-- ============================================================================

-- Index for filtering by completion status
CREATE INDEX IF NOT EXISTS idx_tasks_completed 
    ON tasks(completed);

-- Index for chronological ordering
CREATE INDEX IF NOT EXISTS idx_tasks_created_at 
    ON tasks(created_at DESC);

-- Composite index for common queries (completed + created_at)
CREATE INDEX IF NOT EXISTS idx_tasks_completed_created 
    ON tasks(completed, created_at DESC);

-- ============================================================================
-- TRIGGERS FOR DATA INTEGRITY
-- ============================================================================

-- Auto-update updated_at timestamp on any update
CREATE TRIGGER IF NOT EXISTS trg_tasks_updated_at 
    AFTER UPDATE ON tasks
    FOR EACH ROW
    WHEN NEW.updated_at = OLD.updated_at  -- Only if not manually set
BEGIN
    UPDATE tasks 
    SET updated_at = datetime('now', 'localtime') 
    WHERE id = NEW.id;
END;

-- Validate title is not just whitespace on insert/update
CREATE TRIGGER IF NOT EXISTS trg_tasks_validate_title
    BEFORE INSERT ON tasks
    FOR EACH ROW
    WHEN length(trim(NEW.title)) = 0
BEGIN
    SELECT RAISE(ABORT, 'Task title cannot be empty or whitespace only');
END;

CREATE TRIGGER IF NOT EXISTS trg_tasks_validate_title_update
    BEFORE UPDATE ON tasks
    FOR EACH ROW
    WHEN length(trim(NEW.title)) = 0
BEGIN
    SELECT RAISE(ABORT, 'Task title cannot be empty or whitespace only');
END;

-- ============================================================================
-- DATABASE VERSIONING
-- ============================================================================

-- Version tracking table
CREATE TABLE IF NOT EXISTS schema_version (
    version TEXT PRIMARY KEY,
    description TEXT NOT NULL,
    applied_at TEXT NOT NULL DEFAULT (datetime('now', 'localtime'))
);

-- Record initial schema version
INSERT OR IGNORE INTO schema_version (version, description) 
VALUES ('1.0.0', 'Initial schema with tasks table and basic indexes');

-- ============================================================================
-- SAMPLE DATA FOR TESTING (Optional - for development only)
-- ============================================================================

-- Uncomment for development testing
-- INSERT OR IGNORE INTO tasks (id, title, description, completed) VALUES
-- (1, 'Learn Python', 'Study Python programming basics', 0),
-- (2, 'Build Todo App', 'Create a CLI todo application with SQLite', 0),
-- (3, 'Write Tests', 'Add comprehensive test coverage', 1);

-- ============================================================================
-- VALIDATION QUERIES
-- ============================================================================

-- These queries can be used to validate schema integrity

-- 1. Verify table exists and has correct structure
-- SELECT sql FROM sqlite_master WHERE type='table' AND name='tasks';

-- 2. Verify all indexes exist
-- SELECT name FROM sqlite_master WHERE type='index' AND tbl_name='tasks';

-- 3. Verify triggers exist
-- SELECT name FROM sqlite_master WHERE type='trigger' AND tbl_name='tasks';

-- 4. Check current schema version
-- SELECT * FROM schema_version ORDER BY applied_at DESC;

-- 5. Validate data integrity
-- SELECT COUNT(*) as invalid_tasks FROM tasks 
-- WHERE title IS NULL OR trim(title) = '' OR length(title) > 200;

-- ============================================================================
-- MIGRATION SUPPORT
-- ============================================================================

-- Template for future migrations:
-- 
-- BEGIN TRANSACTION;
-- 
-- -- Migration steps here
-- 
-- INSERT INTO schema_version (version, description) 
-- VALUES ('X.Y.Z', 'Description of changes');
-- 
-- COMMIT;

-- ============================================================================
-- PERFORMANCE NOTES
-- ============================================================================

-- Expected query patterns:
-- 1. SELECT * FROM tasks ORDER BY created_at DESC;           -- All tasks
-- 2. SELECT * FROM tasks WHERE completed = 0;               -- Pending tasks
-- 3. SELECT * FROM tasks WHERE completed = 1;               -- Completed tasks
-- 4. SELECT * FROM tasks WHERE id = ?;                      -- Single task
-- 5. UPDATE tasks SET completed = 1 WHERE id = ?;           -- Mark complete
-- 6. DELETE FROM tasks WHERE id = ?;                        -- Delete task

-- All above queries are optimized by the defined indexes.
-- Expected dataset size: < 10,000 tasks (single user)
