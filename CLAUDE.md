# Claude AI Development Context

**Project**: Python SQLite ToDoアプリ  
**Version**: 1.0.0  
**Created**: 2025-09-04  
**PEP8 Compliant**: All code must follow PEP8 guidelines

## Project Overview

CLI-based Todo application built with Python 3.9+ and SQLite. Emphasizes PEP8 compliance, type safety, and comprehensive testing using TDD methodology.

### Core Technologies
- **Language**: Python 3.9+ (type hints required)
- **Database**: SQLite 3 (file-based storage)
- **CLI Framework**: Click 8.0+
- **Testing**: pytest + pytest-cov
- **Code Quality**: black, flake8, isort, mypy

### Architecture Pattern
- **Library-first**: Core logic in `todo_lib`, CLI in `todo_cli`
- **Single responsibility**: Each module has clear purpose
- **Type safety**: Full type hint coverage
- **Test-driven**: Red-Green-Refactor cycle

## PEP8 Compliance Requirements

### Code Style
```python
# Line length: 88 characters (Black standard)
# Variable naming: snake_case
# Class naming: PascalCase  
# Constants: UPPER_SNAKE_CASE
# Private methods: _leading_underscore

class TaskService:
    """Service for task management operations."""
    
    MAX_TITLE_LENGTH: int = 200
    
    def __init__(self, db_path: str) -> None:
        self._db_path = db_path
    
    def create_task(self, title: str, description: Optional[str] = None) -> Task:
        """Create a new task with validation."""
        pass
```

### Type Hints (Required)
```python
from typing import List, Optional, Dict, Any
from dataclasses import dataclass

@dataclass
class Task:
    id: Optional[int]
    title: str
    description: Optional[str]
    completed: bool
    created_at: datetime
    updated_at: datetime

def get_tasks_by_status(completed: bool) -> List[Task]:
    """Retrieve tasks filtered by completion status."""
    pass
```

### Documentation Standards
```python
def update_task(task_id: int, **kwargs: Any) -> Optional[Task]:
    """Update an existing task with new values.
    
    Args:
        task_id: The unique identifier of the task to update
        **kwargs: Fields to update (title, description, completed)
    
    Returns:
        Updated Task object if found, None otherwise
    
    Raises:
        ValueError: If task_id is invalid or no updates provided
        DatabaseError: If database operation fails
    """
    pass
```

## Project Structure

```
src/
├── todo_lib/                   # Core business logic
│   ├── __init__.py
│   ├── models/                 # Data models
│   │   ├── __init__.py
│   │   └── task.py            # Task dataclass + validation
│   ├── database/              # Data access layer
│   │   ├── __init__.py
│   │   ├── connection.py      # DB connection management
│   │   ├── repository.py      # Task repository pattern
│   │   └── migrations.py      # Schema migrations
│   ├── services/              # Business logic
│   │   ├── __init__.py
│   │   └── task_service.py    # Task operations
│   └── exceptions.py          # Custom exceptions
├── todo_cli/                  # Command line interface
│   ├── __init__.py
│   ├── main.py               # CLI entry point
│   ├── commands/             # Individual commands
│   │   ├── __init__.py
│   │   ├── add.py           # Add task command
│   │   ├── list.py          # List tasks command
│   │   ├── edit.py          # Edit task command
│   │   ├── delete.py        # Delete task command
│   │   └── complete.py      # Complete/uncomplete commands
│   └── formatters/          # Output formatting
│       ├── __init__.py
│       ├── table.py         # Table format output
│       └── json.py          # JSON format output
└── __init__.py

tests/
├── contract/                 # Contract/schema tests
│   ├── __init__.py
│   └── test_database_schema.py
├── integration/             # Integration tests
│   ├── __init__.py
│   ├── test_task_service.py
│   └── test_cli_commands.py
├── unit/                    # Unit tests
│   ├── __init__.py
│   ├── test_task_model.py
│   ├── test_repository.py
│   └── test_formatters.py
└── conftest.py             # Pytest configuration
```

## Development Workflow

### 1. TDD Cycle (MANDATORY)
```bash
# 1. RED: Write failing test
pytest tests/unit/test_task_model.py::test_task_validation -v
# Expected: FAILED

# 2. GREEN: Implement minimal code to pass
# Write implementation in src/

# 3. REFACTOR: Clean up code
black src/ tests/
flake8 src/ tests/
mypy src/

# 4. Commit with clear message
git add .
git commit -m "feat: add task title validation with length limits"
```

### 2. Code Quality Checks
```bash
# Format code (must pass)
black src/ tests/

# Sort imports (must pass)  
isort src/ tests/

# Lint check (must pass)
flake8 src/ tests/

# Type check (must pass)
mypy src/

# Test coverage (aim for 100%)
pytest --cov=src --cov-report=term --cov-fail-under=95
```

### 3. Testing Strategy
```bash
# Contract tests (database schema)
pytest tests/contract/ -v

# Integration tests (services + database)
pytest tests/integration/ -v

# Unit tests (individual components)
pytest tests/unit/ -v

# CLI tests (end-to-end)
pytest tests/integration/test_cli_commands.py -v
```

## Key Implementation Patterns

### Database Operations
```python
from contextlib import contextmanager
import sqlite3

@contextmanager
def get_db_connection(db_path: str):
    """Provide database connection with automatic cleanup."""
    conn = sqlite3.connect(db_path)
    conn.row_factory = sqlite3.Row
    try:
        yield conn
    finally:
        conn.close()

class TaskRepository:
    def __init__(self, db_path: str) -> None:
        self.db_path = db_path
    
    def create(self, task: Task) -> Task:
        with get_db_connection(self.db_path) as conn:
            # Implementation here
            pass
```

### CLI Commands
```python
import click
from typing import Optional

@click.command()
@click.argument('title')
@click.option('--description', '-d', help='Task description')
@click.pass_context
def add(ctx: click.Context, title: str, description: Optional[str]) -> None:
    """Add a new task."""
    try:
        service = ctx.obj['task_service']
        task = service.create_task(title, description)
        click.echo(f"Task added successfully: ID {task.id}")
    except ValueError as e:
        click.echo(f"Error: {e}", err=True)
        ctx.exit(1)
```

### Error Handling
```python
class TodoError(Exception):
    """Base exception for todo application."""
    pass

class TaskNotFoundError(TodoError):
    """Raised when task is not found."""
    
    def __init__(self, task_id: int):
        self.task_id = task_id
        super().__init__(f"Task with ID {task_id} not found")

class ValidationError(TodoError):
    """Raised when data validation fails."""
    pass
```

## Configuration Files

### pyproject.toml
```toml
[tool.black]
line-length = 88
target-version = ['py39']

[tool.isort]
profile = "black"
multi_line_output = 3

[tool.pytest.ini_options]
testpaths = ["tests"]
addopts = "-v --tb=short"

[tool.coverage.run]
source = ["src"]
omit = ["tests/*"]
```

### .flake8
```ini
[flake8]
max-line-length = 88
extend-ignore = E203, W503
exclude = .git,__pycache__,build,dist
```

### mypy.ini
```ini
[mypy]
python_version = 3.9
warn_return_any = true
warn_unused_configs = true
disallow_untyped_defs = true
disallow_incomplete_defs = true
check_untyped_defs = true
disallow_untyped_decorators = true
```

## Recent Changes

### 2025-09-04: Project Initialization
- Created project structure following PEP8 conventions
- Defined database schema with SQLite constraints
- Specified CLI interface contracts with Click framework
- Established TDD workflow with comprehensive testing strategy

### Implementation Status
- [ ] Project structure setup
- [ ] PEP8 tooling configuration  
- [ ] Database schema implementation
- [ ] Task model with validation
- [ ] Repository pattern implementation
- [ ] CLI commands implementation
- [ ] Comprehensive test suite
- [ ] Documentation and quickstart guide

## Common Code Patterns

### Validation
```python
def validate_task_title(title: str) -> None:
    """Validate task title according to business rules."""
    if not title or not title.strip():
        raise ValidationError("Task title cannot be empty")
    if len(title) > 200:
        raise ValidationError("Task title must be 200 characters or less")
```

### CLI Output Formatting
```python
def format_task_table(tasks: List[Task]) -> str:
    """Format tasks as a table for CLI display."""
    if not tasks:
        return "No tasks found."
    
    # Implementation with proper formatting
    pass
```

### Testing Utilities
```python
import pytest
import tempfile
from click.testing import CliRunner

@pytest.fixture
def temp_db():
    """Provide temporary database for testing."""
    with tempfile.NamedTemporaryFile(suffix='.db', delete=False) as f:
        yield f.name

@pytest.fixture
def cli_runner():
    """Provide CLI runner for testing commands."""
    return CliRunner()
```

---
*Use this context to maintain consistency with project patterns and PEP8 compliance*
