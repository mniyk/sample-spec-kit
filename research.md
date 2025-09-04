# Research: Python SQLite ToDoアプリ (PEP8準拠)

**Date**: 2025年9月4日  
**Phase**: 0 - Outline & Research  
**Plan**: [python-todo-app-plan.md](./python-todo-app-plan.md)

## Research Areas

### 1. PEP8準拠ツールチェーン

**Decision**: Black + Flake8 + isort + MyPy の組み合わせ

**Rationale**: 
- Black: 業界標準のコードフォーマッター、88文字行長制限
- Flake8: PEP8準拠チェック、複雑性分析
- isort: インポート文の自動整理
- MyPy: 静的型チェック、型ヒント検証

**Configuration**:
```toml
# pyproject.toml
[tool.black]
line-length = 88
target-version = ['py39']

[tool.isort]
profile = "black"
multi_line_output = 3

[tool.mypy]
python_version = "3.9"
warn_return_any = true
warn_unused_configs = true
disallow_untyped_defs = true
```

**Alternatives considered**: 
- autopep8 (less opinionated than Black)
- pylint (more comprehensive but slower than flake8)

### 2. SQLite ベストプラクティス

**Decision**: Context managers with sqlite3 standard library

**Rationale**:
- 標準ライブラリ使用で依存関係最小化
- Context managersによる自動的なconnection/transaction管理
- Row factoryでnamed tupleライクなアクセス

**Pattern**:
```python
import sqlite3
from contextlib import contextmanager
from typing import Generator

@contextmanager
def get_db_connection(db_path: str) -> Generator[sqlite3.Connection, None, None]:
    conn = sqlite3.connect(db_path)
    conn.row_factory = sqlite3.Row
    try:
        yield conn
    finally:
        conn.close()
```

**Alternatives considered**:
- SQLAlchemy (over-engineering for simple CRUD)
- sqlite3.connect直接使用 (resource leak risk)

### 3. Click Framework パターン

**Decision**: Command groups with separate modules per command

**Rationale**:
- 明確な責任分離
- テストしやすい構造
- スケーラブルな command organization

**Pattern**:
```python
import click

@click.group()
@click.version_option()
def cli() -> None:
    """Simple Todo application."""
    pass

@cli.command()
@click.argument('title')
@click.option('--description', help='Task description')
def add(title: str, description: str) -> None:
    """Add a new task."""
    pass
```

**Alternatives considered**:
- argparse (より多くのboilerplate code)
- single file CLI (maintainability issues)

### 4. CLI アプリケーションテスト戦略

**Decision**: CliRunner + temporary database + pytest fixtures

**Rationale**:
- Click の CliRunner で CLI コマンドをプログラムから実行
- 各テストで独立したtemporary database
- pytest fixtures でテストデータ準備

**Pattern**:
```python
import pytest
import tempfile
from click.testing import CliRunner
from todo_cli.main import cli

@pytest.fixture
def temp_db():
    with tempfile.NamedTemporaryFile(suffix='.db', delete=False) as f:
        yield f.name

@pytest.fixture
def runner():
    return CliRunner()

def test_add_task(runner, temp_db):
    result = runner.invoke(cli, ['add', 'Test task', '--db', temp_db])
    assert result.exit_code == 0
```

**Alternatives considered**:
- Mocking database calls (not testing real integration)
- Shared test database (test isolation issues)

### 5. プロジェクト構造とパッケージ管理

**Decision**: src/ layout with setuptools + pip-tools

**Rationale**:
- src/ layout prevents accidental imports from development tree
- setuptools for standard Python packaging
- pip-tools for deterministic dependency management

**Package structure**:
```
src/
├── todo_lib/           # Core business logic
│   ├── models/         # Data models with type hints
│   ├── database/       # Database operations
│   └── services/       # Business logic services
└── todo_cli/           # CLI interface
    ├── commands/       # Individual CLI commands
    └── main.py        # CLI entry point
```

**Alternatives considered**:
- Flat project structure (scalability issues)
- Poetry (additional complexity for simple project)

### 6. Type Hints 戦略

**Decision**: 全ての public functions に型ヒント必須

**Rationale**:
- PEP 484, 526 準拠
- IDE サポート向上
- ランタイムエラー早期発見

**Standards**:
- Return type annotations for all functions
- Parameter type annotations for all parameters
- Use `typing` module for complex types
- Use `Optional[T]` for nullable parameters

**Example**:
```python
from typing import List, Optional
from dataclasses import dataclass

@dataclass
class Task:
    id: Optional[int]
    title: str
    description: Optional[str]
    completed: bool
    created_at: str
    updated_at: str

def get_all_tasks() -> List[Task]:
    """Retrieve all tasks from database."""
    pass
```

### 7. Error Handling パターン

**Decision**: Custom exceptions with structured logging

**Rationale**:
- 明確なエラー分類
- ユーザーフレンドリーなエラーメッセージ
- デバッグ用の詳細ログ

**Pattern**:
```python
import logging
from typing import Optional

logger = logging.getLogger(__name__)

class TodoError(Exception):
    """Base exception for todo application."""
    pass

class TaskNotFoundError(TodoError):
    """Raised when task is not found."""
    
    def __init__(self, task_id: int):
        self.task_id = task_id
        super().__init__(f"Task with id {task_id} not found")
        logger.error("Task not found", extra={"task_id": task_id})
```

## Technology Stack Summary

**Core Dependencies**:
- Python 3.9+ (型ヒント、dataclass サポート)
- click 8.0+ (CLI framework)
- sqlite3 (標準ライブラリ)

**Development Dependencies**:
- black (code formatting)
- flake8 (linting)
- isort (import sorting)  
- mypy (type checking)
- pytest (testing)
- pytest-cov (coverage)

**Configuration Files**:
- pyproject.toml (tool configuration)
- .flake8 (flake8 settings)
- mypy.ini (type checker settings)
- requirements.txt (production deps)
- requirements-dev.txt (development deps)

## Validation Criteria

All research decisions must satisfy:
1. **PEP8 Compliance**: Full adherence to PEP8 style guidelines
2. **Type Safety**: Complete type hint coverage
3. **Testability**: Easy to write comprehensive tests
4. **Maintainability**: Clear separation of concerns
5. **Simplicity**: Minimal dependencies, avoid over-engineering
6. **Documentation**: Clear docstrings and usage examples

---
*Research complete - Ready for Phase 1 Design*
