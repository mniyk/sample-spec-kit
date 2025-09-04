# Data Model: Python SQLite ToDoアプリ

**Date**: 2025年9月4日  
**Phase**: 1 - Design & Contracts  
**Plan**: [python-todo-app-plan.md](./python-todo-app-plan.md)

## Entity Design

### Task Entity

**Purpose**: ユーザーが管理する作業項目を表現する中核エンティティ

**Attributes**:
```python
from dataclasses import dataclass
from typing import Optional
from datetime import datetime

@dataclass
class Task:
    """Task entity representing a todo item."""
    
    id: Optional[int]           # Primary key, auto-increment
    title: str                  # Task title (required, max 200 chars)
    description: Optional[str]  # Detailed description (optional, max 1000 chars)
    completed: bool            # Completion status (default: False)
    created_at: datetime       # Creation timestamp (auto-generated)
    updated_at: datetime       # Last update timestamp (auto-updated)
    
    def __post_init__(self) -> None:
        """Validate task data after initialization."""
        if not self.title or not self.title.strip():
            raise ValueError("Task title cannot be empty")
        if len(self.title) > 200:
            raise ValueError("Task title cannot exceed 200 characters")
        if self.description and len(self.description) > 1000:
            raise ValueError("Task description cannot exceed 1000 characters")
```

**Validation Rules**:
- `title`: Required, non-empty, max 200 characters
- `description`: Optional, max 1000 characters  
- `completed`: Boolean, defaults to False
- `created_at`: Auto-generated on creation
- `updated_at`: Auto-updated on modification

**State Transitions**:
```
[New] → [Active] (created_at set)
[Active] → [Completed] (completed = True, updated_at updated)
[Completed] → [Active] (completed = False, updated_at updated)
[Active|Completed] → [Deleted] (removed from database)
```

## Database Schema

### SQLite Schema Definition

```sql
-- Database version: 1.0
-- Created: 2025-09-04

CREATE TABLE IF NOT EXISTS tasks (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    title TEXT NOT NULL CHECK(length(title) > 0 AND length(title) <= 200),
    description TEXT CHECK(description IS NULL OR length(description) <= 1000),
    completed BOOLEAN NOT NULL DEFAULT 0,
    created_at TEXT NOT NULL DEFAULT (datetime('now', 'localtime')),
    updated_at TEXT NOT NULL DEFAULT (datetime('now', 'localtime'))
);

-- Index for common queries
CREATE INDEX IF NOT EXISTS idx_tasks_completed ON tasks(completed);
CREATE INDEX IF NOT EXISTS idx_tasks_created_at ON tasks(created_at);

-- Trigger to auto-update updated_at
CREATE TRIGGER IF NOT EXISTS update_tasks_timestamp 
    AFTER UPDATE ON tasks
    FOR EACH ROW
BEGIN
    UPDATE tasks SET updated_at = datetime('now', 'localtime') 
    WHERE id = NEW.id;
END;
```

### Migration Strategy

**Version 1.0 (Initial)**:
- Create tasks table
- Add indexes for performance
- Add update trigger

**Future Migration Support**:
```python
# Database versioning table
CREATE TABLE IF NOT EXISTS db_version (
    version TEXT PRIMARY KEY,
    applied_at TEXT NOT NULL DEFAULT (datetime('now', 'localtime'))
);

INSERT OR IGNORE INTO db_version (version) VALUES ('1.0');
```

## Data Access Patterns

### Repository Pattern (Simplified)

```python
from typing import List, Optional
import sqlite3
from contextlib import contextmanager
from .models.task import Task

class TaskRepository:
    """Data access layer for Task entities."""
    
    def __init__(self, db_path: str):
        self.db_path = db_path
    
    @contextmanager
    def get_connection(self):
        """Get database connection with proper cleanup."""
        conn = sqlite3.connect(self.db_path)
        conn.row_factory = sqlite3.Row
        try:
            yield conn
        finally:
            conn.close()
    
    def create(self, task: Task) -> Task:
        """Create new task in database."""
        with self.get_connection() as conn:
            cursor = conn.execute(
                """INSERT INTO tasks (title, description, completed) 
                   VALUES (?, ?, ?)""",
                (task.title, task.description, task.completed)
            )
            task.id = cursor.lastrowid
            conn.commit()
            return self.get_by_id(task.id)
    
    def get_by_id(self, task_id: int) -> Optional[Task]:
        """Retrieve task by ID."""
        with self.get_connection() as conn:
            row = conn.execute(
                "SELECT * FROM tasks WHERE id = ?", (task_id,)
            ).fetchone()
            return self._row_to_task(row) if row else None
    
    def get_all(self, completed: Optional[bool] = None) -> List[Task]:
        """Retrieve all tasks, optionally filtered by completion status."""
        with self.get_connection() as conn:
            if completed is None:
                rows = conn.execute(
                    "SELECT * FROM tasks ORDER BY created_at DESC"
                ).fetchall()
            else:
                rows = conn.execute(
                    "SELECT * FROM tasks WHERE completed = ? ORDER BY created_at DESC",
                    (completed,)
                ).fetchall()
            return [self._row_to_task(row) for row in rows]
    
    def update(self, task: Task) -> Task:
        """Update existing task."""
        if not task.id:
            raise ValueError("Cannot update task without ID")
        
        with self.get_connection() as conn:
            conn.execute(
                """UPDATE tasks 
                   SET title = ?, description = ?, completed = ?
                   WHERE id = ?""",
                (task.title, task.description, task.completed, task.id)
            )
            conn.commit()
            return self.get_by_id(task.id)
    
    def delete(self, task_id: int) -> bool:
        """Delete task by ID."""
        with self.get_connection() as conn:
            cursor = conn.execute("DELETE FROM tasks WHERE id = ?", (task_id,))
            conn.commit()
            return cursor.rowcount > 0
    
    @staticmethod
    def _row_to_task(row: sqlite3.Row) -> Task:
        """Convert database row to Task entity."""
        return Task(
            id=row['id'],
            title=row['title'],
            description=row['description'],
            completed=bool(row['completed']),
            created_at=datetime.fromisoformat(row['created_at']),
            updated_at=datetime.fromisoformat(row['updated_at'])
        )
```

## Performance Considerations

### Query Optimization
- Index on `completed` for filtering completed/pending tasks
- Index on `created_at` for chronological ordering
- Use prepared statements for all queries (SQL injection prevention)

### Memory Management
- Use context managers for automatic connection cleanup
- Fetch results as needed (avoid loading all data at once)
- SQLite Row factory for memory-efficient row access

### Scalability Limits
- SQLite suitable for up to 10,000 tasks (based on requirements)
- File-based storage ensures portability
- Single-user access pattern (no concurrency issues)

## Data Validation

### Input Validation
```python
def validate_task_input(title: str, description: Optional[str] = None) -> None:
    """Validate task input data."""
    if not title or not title.strip():
        raise ValueError("Task title is required")
    
    if len(title.strip()) > 200:
        raise ValueError("Task title must be 200 characters or less")
    
    if description and len(description) > 1000:
        raise ValueError("Task description must be 1000 characters or less")
```

### Database Constraints
- NOT NULL constraints on required fields
- CHECK constraints for length validation
- UNIQUE constraints where appropriate
- Foreign key constraints (none needed for single entity)

## Error Handling

### Custom Exceptions
```python
class TaskDataError(Exception):
    """Base exception for task data operations."""
    pass

class TaskNotFoundError(TaskDataError):
    """Raised when task is not found."""
    pass

class TaskValidationError(TaskDataError):
    """Raised when task data validation fails."""
    pass

class DatabaseError(TaskDataError):
    """Raised when database operation fails."""
    pass
```

### Error Recovery
- Database connection failures: Retry with exponential backoff
- Validation errors: Return clear error messages to user
- Data corruption: Backup and recovery procedures
- Missing database: Auto-create with schema migration

---
*Data model design complete - Ready for contract generation*
