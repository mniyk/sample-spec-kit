# Implementation Plan: Python SQLite ToDoアプリ

**Branch**: `001-python-todo-app` | **Date**: 2025年9月4日 | **Spec**: [python-todo-app-spec.md](./python-todo-app-spec.md)
**Input**: Feature specification from `python-todo-app-spec.md`

## Execution Flow (/plan command scope)
```
1. Load feature spec from Input path
   → 仕様書読み込み完了: Python ToDoアプリ + SQLite
2. Fill Technical Context (scan for NEEDS CLARIFICATION)
   → CLI application detected (simplest approach for Todo app)
   → Single project structure selected
3. Evaluate Constitution Check section below
   → PEP8準拠追加要件を考慮
   → Single project with library approach
   → Update Progress Tracking: Initial Constitution Check
4. Execute Phase 0 → research.md
   → SQLite best practices, PEP8 guidelines, CLI framework研究
5. Execute Phase 1 → contracts, data-model.md, quickstart.md, CLAUDE.md
6. Re-evaluate Constitution Check section
   → Update Progress Tracking: Post-Design Constitution Check
7. Plan Phase 2 → TDD approach with PEP8 compliance
8. STOP - Ready for /tasks command
```

## Summary
PEP8に完全準拠したPython SQLite ToDoアプリケーション。CLI インターフェースによるタスク管理（作成、編集、削除、完了状態変更）機能を提供。データはSQLiteで永続化し、アプリケーション再起動時にデータを復元する。

## Technical Context
**Language/Version**: Python 3.9+ (型ヒントサポート、PEP8対応)  
**Primary Dependencies**: sqlite3 (標準ライブラリ), click (CLI framework), black (formatter), flake8 (linter), mypy (type checker)  
**Storage**: SQLite (ローカルファイル)  
**Testing**: pytest, pytest-cov (カバレッジ)  
**Target Platform**: クロスプラットフォーム (Windows, macOS, Linux)  
**Project Type**: single (CLIアプリケーション)  
**Performance Goals**: < 100ms response time for basic operations  
**Constraints**: PEP8完全準拠、型ヒント必須、100%テストカバレッジ  
**Scale/Scope**: 個人用途、10,000タスクまで対応

## Constitution Check
*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

**Simplicity**:
- Projects: 1 (CLI ToDoアプリのみ)
- Using framework directly? Yes (click for CLI, sqlite3 for DB)
- Single data model? Yes (Task entity only)
- Avoiding patterns? Yes (直接的なSQLite操作、不要な抽象化を避ける)

**Architecture**:
- EVERY feature as library? Yes
  - `todo_lib`: Core task management logic
  - `todo_cli`: Command line interface
- Libraries listed: 
  - todo_lib: Task CRUD operations, database management
  - todo_cli: CLI commands and user interaction
- CLI per library: `todo` command with subcommands (add, list, edit, delete, complete)
- Library docs: llms.txt format planned

**Testing (NON-NEGOTIABLE)**:
- RED-GREEN-Refactor cycle enforced? Yes
- Git commits show tests before implementation? Yes
- Order: Contract→Integration→E2E→Unit strictly followed? Yes
- Real dependencies used? Yes (actual SQLite database for integration tests)
- Integration tests for: database operations, CLI commands
- FORBIDDEN: Implementation before test, skipping RED phase

**Observability**:
- Structured logging included? Yes (logging module with structured format)
- Frontend logs → backend? N/A (single application)
- Error context sufficient? Yes (detailed error messages with context)

**Versioning**:
- Version number assigned? 1.0.0
- BUILD increments on every change? Yes
- Breaking changes handled? N/A (initial version)

**PEP8 Compliance**:
- Line length: 88 characters (Black standard)
- Import organization: isort configured
- Type hints: Required for all functions
- Docstrings: Google style for all public functions
- Variable naming: snake_case
- Class naming: PascalCase
- Constants: UPPER_SNAKE_CASE

## Project Structure

### Documentation (this feature)
```
specs/001-python-todo-app/
├── plan.md              # This file (/plan command output)
├── research.md          # Phase 0 output (/plan command)
├── data-model.md        # Phase 1 output (/plan command)
├── quickstart.md        # Phase 1 output (/plan command)
├── contracts/           # Phase 1 output (/plan command)
└── tasks.md             # Phase 2 output (/tasks command - NOT created by /plan)
```

### Source Code (repository root)
```
# Single project structure (PEP8 compliant)
src/
├── todo_lib/
│   ├── __init__.py
│   ├── models/
│   │   ├── __init__.py
│   │   └── task.py
│   ├── database/
│   │   ├── __init__.py
│   │   ├── connection.py
│   │   └── migrations.py
│   └── services/
│       ├── __init__.py
│       └── task_service.py
├── todo_cli/
│   ├── __init__.py
│   ├── commands/
│   │   ├── __init__.py
│   │   ├── add.py
│   │   ├── list.py
│   │   ├── edit.py
│   │   ├── delete.py
│   │   └── complete.py
│   └── main.py
└── __init__.py

tests/
├── contract/
│   ├── __init__.py
│   └── test_database_schema.py
├── integration/
│   ├── __init__.py
│   ├── test_task_service.py
│   └── test_cli_commands.py
├── unit/
│   ├── __init__.py
│   ├── test_task_model.py
│   └── test_cli_parsing.py
└── conftest.py

# PEP8 Configuration files
pyproject.toml           # Black, isort, pytest configuration
.flake8                 # Flake8 configuration
mypy.ini               # MyPy type checker configuration
requirements.txt       # Production dependencies
requirements-dev.txt   # Development dependencies
```

**Structure Decision**: Option 1 (Single project) - CLIアプリケーションのため

## Phase 0: Outline & Research
1. **Extract unknowns from Technical Context**:
   - PEP8 best practices for project structure
   - SQLite best practices for Python applications
   - Click framework patterns for CLI applications
   - Testing strategies for CLI applications

2. **Generate and dispatch research agents**:
   ```
   Task: "Research PEP8 compliance tools and configuration for Python projects"
   Task: "Find best practices for SQLite usage in Python CLI applications"
   Task: "Research Click framework patterns for maintainable CLI applications"
   Task: "Find testing strategies for Python CLI applications with database"
   ```

3. **Consolidate findings** in `research.md`:
   - PEP8 tool chain (black, flake8, isort, mypy)
   - SQLite context managers and connection patterns
   - Click command group organization
   - pytest fixtures for database testing

**Output**: research.md with all technology decisions documented

## Phase 1: Design & Contracts
*Prerequisites: research.md complete*

1. **Extract entities from feature spec** → `data-model.md`:
   - Task entity: id, title, description, completed, created_at, updated_at
   - Database schema and constraints
   - Migration scripts

2. **Generate API contracts** from functional requirements:
   - Database schema contracts (SQLite tables)
   - CLI command contracts (input/output specifications)
   - Output to `/contracts/database_schema.sql`, `/contracts/cli_interface.md`

3. **Generate contract tests** from contracts:
   - Database schema validation tests
   - CLI command interface tests
   - Tests must fail (no implementation yet)

4. **Extract test scenarios** from user stories:
   - Each user story → integration test scenario
   - CLI usage examples for quickstart

5. **Update CLAUDE.md incrementally**:
   - Add Python/PEP8/SQLite context
   - Include project structure patterns
   - Add recent changes tracking

**Output**: data-model.md, /contracts/*, failing tests, quickstart.md, CLAUDE.md

## Phase 2: Task Planning Approach
*This section describes what the /tasks command will do - DO NOT execute during /plan*

**Task Generation Strategy**:
- Load `/templates/tasks-template.md` as base
- Generate tasks prioritizing PEP8 compliance:
  1. Setup PEP8 tooling configuration
  2. Database schema contract tests
  3. CLI interface contract tests
  4. Task model implementation (with type hints)
  5. Database service implementation
  6. CLI command implementations
  7. Integration tests
  8. Documentation and quickstart

**Ordering Strategy**:
- TDD order: Tests before implementation
- PEP8 setup first: tooling configuration
- Database layer before business logic
- Business logic before CLI interface
- Mark [P] for parallel execution where possible

**Estimated Output**: 20-25 numbered, ordered tasks in tasks.md

## Phase 3+: Future Implementation
*These phases are beyond the scope of the /plan command*

**Phase 3**: Task execution (/tasks command creates tasks.md)  
**Phase 4**: Implementation with strict PEP8 compliance  
**Phase 5**: Validation (tests, code quality checks, quickstart verification)

## Complexity Tracking
*No constitutional violations - simple single-project CLI application*

No violations identified. Project follows constitutional principles:
- Single project (CLI application)
- Direct framework usage (click, sqlite3)
- Library-based architecture (todo_lib, todo_cli)
- No unnecessary abstractions

## Progress Tracking
*This checklist is updated during execution flow*

**Phase Status**:
- [x] Phase 0: Research complete (/plan command)
- [x] Phase 1: Design complete (/plan command)
- [x] Phase 2: Task planning complete (/plan command - describe approach only)
- [x] Phase 3: Tasks generated (/tasks command)
- [ ] Phase 4: Implementation complete
- [ ] Phase 5: Validation passed

**Gate Status**:
- [x] Initial Constitution Check: PASS
- [x] Post-Design Constitution Check: PASS
- [x] All NEEDS CLARIFICATION resolved (CLI approach selected)
- [x] Complexity deviations documented (none)

**PEP8 Compliance Tracking**:
- [ ] Black formatter configured
- [ ] Flake8 linter configured  
- [ ] isort import sorter configured
- [ ] MyPy type checker configured
- [ ] Type hints added to all functions
- [ ] Docstrings added to all public functions
- [ ] Code passes all quality checks

---
*Based on Constitution v2.1.1 - See `/memory/constitution.md`*
