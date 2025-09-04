# Tasks: Python SQLite ToDoアプリ

**Input**: Design documents from `/specs/001-python-todo-app/`  
**Prerequisites**: plan.md (完了), research.md, data-model.md, contracts/

## Execution Flow (main)
```
1. Load plan.md from feature directory
   → 実装計画読み込み完了: Python 3.9+, Click, SQLite, PEP8準拠
   → 抽出: Single project structure, TDD approach, Library-first architecture
2. Load optional design documents:
   → data-model.md: Task entity → model tasks
   → contracts/database_schema.sql → schema test task
   → contracts/cli_interface.md → CLI test tasks
   → research.md: PEP8 toolchain → setup tasks
3. Generate tasks by category:
   → Setup: project structure, PEP8 tools, dependencies
   → Tests: contract tests, integration tests (must fail first)
   → Core: Task model, repository, service layer
   → CLI: Click commands implementation
   → Integration: Database operations, error handling
   → Polish: unit tests, documentation, validation
4. Apply task rules:
   → Different files = mark [P] for parallel
   → Same file = sequential (no [P])
   → Tests before implementation (TDD mandatory)
5. Number tasks sequentially (T001, T002...)
6. Generate dependency graph with TDD enforcement
7. Create parallel execution examples
8. Validate task completeness:
   → All contracts have tests? ✓
   → All entities have models? ✓
   → All CLI commands implemented? ✓
9. Return: SUCCESS (tasks ready for execution)
```

## Format: `[ID] [P?] Description`
- **[P]**: Can run in parallel (different files, no dependencies)
- Include exact file paths in descriptions
- **⚠️ TDD**: Tests must be written and MUST FAIL before implementation

## Phase 3.1: Setup & Configuration

- [ ] **T001** Create project directory structure following src/ layout
  ```
  mkdir -p src/todo_lib/{models,database,services}
  mkdir -p src/todo_cli/commands
  mkdir -p tests/{contract,integration,unit}
  ```

- [ ] **T002** [P] Initialize Python project with requirements.txt
  ```
  # Production: click>=8.0.0
  # Development: black, flake8, isort, mypy, pytest, pytest-cov
  ```

- [ ] **T003** [P] Configure PEP8 toolchain in pyproject.toml
  ```
  # Black, isort, pytest configuration
  # Line length: 88, Python 3.9+ target
  ```

- [ ] **T004** [P] Configure Flake8 linting in .flake8
  ```
  # Max line length 88, ignore E203/W503 for Black compatibility
  ```

- [ ] **T005** [P] Configure MyPy type checking in mypy.ini
  ```
  # Strict type checking, disallow untyped definitions
  ```

- [ ] **T006** [P] Create pytest configuration in tests/conftest.py
  ```
  # Fixtures for temporary database, CLI runner
  ```

## Phase 3.2: Tests First (TDD) ⚠️ MUST COMPLETE BEFORE 3.3
**CRITICAL: These tests MUST be written and MUST FAIL before ANY implementation**

- [ ] **T007** [P] Contract test database schema in tests/contract/test_database_schema.py
  ```
  # Verify tables, indexes, triggers exist and match contracts/database_schema.sql
  # Test: table structure, constraints, indexes
  ```

- [ ] **T008** [P] Contract test CLI commands interface in tests/contract/test_cli_interface.py
  ```
  # Verify command structure matches contracts/cli_interface.md
  # Test: command existence, required arguments, options
  ```

- [ ] **T009** [P] Integration test task CRUD operations in tests/integration/test_task_service.py
  ```
  # Test: create, read, update, delete tasks with real SQLite database
  # Must use temporary database per test
  ```

- [ ] **T010** [P] Integration test CLI commands end-to-end in tests/integration/test_cli_commands.py
  ```
  # Test: add, list, edit, delete, complete commands with CliRunner
  # Verify exit codes, output format, error handling
  ```

- [ ] **T011** [P] Integration test database operations in tests/integration/test_database.py
  ```
  # Test: connection management, transactions, migrations
  # Test error scenarios: missing file, permission issues
  ```

## Phase 3.3: Core Implementation (ONLY after tests are failing)

- [ ] **T012** [P] Task model with validation in src/todo_lib/models/task.py
  ```
  # Dataclass with type hints, validation methods, __post_init__
  # Properties: id, title, description, completed, created_at, updated_at
  ```

- [ ] **T013** [P] Database connection management in src/todo_lib/database/connection.py
  ```
  # Context manager, Row factory, connection pooling
  # Error handling for database operations
  ```

- [ ] **T014** [P] Database migrations in src/todo_lib/database/migrations.py
  ```
  # Schema creation, version tracking, migration runner
  # Apply contracts/database_schema.sql
  ```

- [ ] **T015** Task repository with CRUD operations in src/todo_lib/database/repository.py
  ```
  # TaskRepository class: create, get_by_id, get_all, update, delete
  # Uses connection.py context manager, handles SQLite Row conversion
  ```

- [ ] **T016** Task service layer in src/todo_lib/services/task_service.py
  ```
  # Business logic: validation, error handling, repository coordination
  # Methods: create_task, get_tasks, update_task, delete_task, toggle_completion
  ```

- [ ] **T017** [P] Custom exceptions in src/todo_lib/exceptions.py
  ```
  # TodoError, TaskNotFoundError, ValidationError, DatabaseError
  # Error hierarchy with proper inheritance and messages
  ```

## Phase 3.4: CLI Implementation

- [ ] **T018** [P] CLI add command in src/todo_cli/commands/add.py
  ```
  # Click command: title argument, description option
  # Validation, error handling, success feedback
  ```

- [ ] **T019** [P] CLI list command in src/todo_cli/commands/list.py
  ```
  # Click command: --completed, --pending, --format options
  # Table and JSON output formatting
  ```

- [ ] **T020** [P] CLI edit command in src/todo_cli/commands/edit.py
  ```
  # Click command: id argument, --title, --description options
  # Validation: at least one change required
  ```

- [ ] **T021** [P] CLI delete command in src/todo_cli/commands/delete.py
  ```
  # Click command: id argument, --confirm option
  # Confirmation prompt, error handling for not found
  ```

- [ ] **T022** [P] CLI complete/uncomplete commands in src/todo_cli/commands/complete.py
  ```
  # Click commands: complete <id>, uncomplete <id>
  # Status toggle with feedback
  ```

- [ ] **T023** [P] Table formatter in src/todo_cli/formatters/table.py
  ```
  # Format task list as ASCII table with proper alignment
  # Handle empty results, long descriptions
  ```

- [ ] **T024** [P] JSON formatter in src/todo_cli/formatters/json.py
  ```
  # Format task list as structured JSON with metadata
  # ISO 8601 timestamps, proper error objects
  ```

- [ ] **T025** CLI main entry point in src/todo_cli/main.py
  ```
  # Click group with all commands, global options (--db, --verbose, --quiet)
  # Error handling, logging setup, context passing
  ```

## Phase 3.5: Integration & Error Handling

- [ ] **T026** Database initialization and setup in src/todo_lib/database/__init__.py
  ```
  # Auto-create database, run migrations, handle first-time setup
  # Default database location, environment variable support
  ```

- [ ] **T027** Package initialization in src/todo_lib/__init__.py
  ```
  # Export main classes, version information
  # Public API definition for library users
  ```

- [ ] **T028** CLI package initialization in src/todo_cli/__init__.py
  ```
  # Export main CLI function, version information
  # Entry point configuration for setuptools
  ```

- [ ] **T029** Structured logging implementation across modules
  ```
  # Update all modules to use consistent logging format
  # Error context, debug information, user-friendly messages
  ```

## Phase 3.6: Polish & Validation

- [ ] **T030** [P] Unit test Task model validation in tests/unit/test_task_model.py
  ```
  # Test dataclass validation, edge cases, error messages
  # Property access, equality, serialization
  ```

- [ ] **T031** [P] Unit test repository methods in tests/unit/test_repository.py
  ```
  # Test individual CRUD methods with mocked connections
  # Error scenarios, data conversion, SQL generation
  ```

- [ ] **T032** [P] Unit test service layer logic in tests/unit/test_task_service.py
  ```
  # Test business logic, validation, error handling
  # Mock repository, focus on service-specific logic
  ```

- [ ] **T033** [P] Unit test CLI formatters in tests/unit/test_formatters.py
  ```
  # Test table and JSON output formatting
  # Edge cases: empty lists, long text, special characters
  ```

- [ ] **T034** [P] Unit test CLI command parsing in tests/unit/test_cli_commands.py
  ```
  # Test Click command parsing, option validation
  # Error cases, help text, argument processing
  ```

- [ ] **T035** [P] Performance validation tests in tests/integration/test_performance.py
  ```
  # Verify < 100ms response times for basic operations
  # Load testing with 1000+ tasks, memory usage
  ```

- [ ] **T036** [P] Code quality validation
  ```
  # Run black --check, flake8, isort --check, mypy
  # Verify 100% type hint coverage, docstring completeness
  ```

- [ ] **T037** [P] Coverage validation and reporting
  ```
  # Run pytest --cov=src --cov-fail-under=95
  # Generate HTML coverage report, identify gaps
  ```

- [ ] **T038** End-to-end quickstart validation
  ```
  # Execute all examples from quickstart.md
  # Verify installation, usage examples, troubleshooting
  ```

## Dependencies

### Sequential Dependencies
- **Setup**: T001 → T002,T003,T004,T005 → T006
- **Tests**: T007,T008,T009,T010,T011 must complete before Phase 3.3
- **Core**: T012,T013,T014 → T015 → T016
- **CLI**: T018,T019,T020,T021,T022 need T016 (service layer)
- **Formatters**: T023,T024 → T025 (main CLI)
- **Integration**: T026,T027,T028 → T029
- **Validation**: All implementation complete → T030-T038

### TDD Critical Path
```
T007-T011 (Tests MUST FAIL) → T012-T016 (Core) → T018-T025 (CLI) → Tests PASS
```

## Parallel Execution Examples

### Phase 3.1 Setup
```bash
# Launch T002-T006 together (different files):
Task: "Initialize Python project with requirements.txt"
Task: "Configure PEP8 toolchain in pyproject.toml" 
Task: "Configure Flake8 linting in .flake8"
Task: "Configure MyPy type checking in mypy.ini"
Task: "Create pytest configuration in tests/conftest.py"
```

### Phase 3.2 Tests (Critical)
```bash
# Launch T007-T011 together (MUST FAIL initially):
Task: "Contract test database schema in tests/contract/test_database_schema.py"
Task: "Contract test CLI interface in tests/contract/test_cli_interface.py"
Task: "Integration test task CRUD in tests/integration/test_task_service.py"
Task: "Integration test CLI commands in tests/integration/test_cli_commands.py"
Task: "Integration test database operations in tests/integration/test_database.py"
```

### Phase 3.3 Core Models
```bash
# Launch T012,T013,T014,T017 together (different files):
Task: "Task model with validation in src/todo_lib/models/task.py"
Task: "Database connection management in src/todo_lib/database/connection.py"
Task: "Database migrations in src/todo_lib/database/migrations.py"
Task: "Custom exceptions in src/todo_lib/exceptions.py"
```

### Phase 3.4 CLI Commands
```bash
# Launch T018-T024 together (different files):
Task: "CLI add command in src/todo_cli/commands/add.py"
Task: "CLI list command in src/todo_cli/commands/list.py"
Task: "CLI edit command in src/todo_cli/commands/edit.py"
Task: "CLI delete command in src/todo_cli/commands/delete.py"
Task: "CLI complete commands in src/todo_cli/commands/complete.py"
Task: "Table formatter in src/todo_cli/formatters/table.py"
Task: "JSON formatter in src/todo_cli/formatters/json.py"
```

## PEP8 Compliance Checkpoints

### After T003-T005 (Tool Configuration)
```bash
black --check src/ tests/
flake8 src/ tests/
isort --check src/ tests/
mypy src/
```

### After T012-T017 (Core Implementation)
```bash
# All modules must pass:
black --check src/todo_lib/
flake8 src/todo_lib/
mypy src/todo_lib/
```

### After T018-T025 (CLI Implementation)
```bash
# Full project validation:
black --check .
flake8 .
isort --check .
mypy src/
```

## Validation Checklist
*GATE: Checked before marking tasks complete*

- [x] All contracts have corresponding tests (T007, T008)
- [x] All entities have model tasks (T012 for Task entity)
- [x] All tests come before implementation (Phase 3.2 → 3.3)
- [x] Parallel tasks truly independent (different files)
- [x] Each task specifies exact file path
- [x] No task modifies same file as another [P] task
- [x] TDD cycle enforced (tests must fail first)
- [x] PEP8 compliance integrated throughout
- [x] Type hints required for all implementations
- [x] Error handling comprehensive

## Estimated Timeline
- **Phase 3.1 Setup**: 2-3 hours
- **Phase 3.2 Tests**: 4-6 hours (critical for TDD)
- **Phase 3.3 Core**: 6-8 hours
- **Phase 3.4 CLI**: 4-6 hours
- **Phase 3.5 Integration**: 2-3 hours  
- **Phase 3.6 Polish**: 3-4 hours
- **Total**: 21-30 hours for complete implementation

---
*Tasks ready for execution - Proceed with TDD methodology and PEP8 compliance*
