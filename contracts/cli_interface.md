# CLI Interface Contract

**Version**: 1.0.0  
**Created**: 2025-09-04  
**PEP8 Compliant**: All command names and options follow Python conventions

## Command Line Interface Specification

### Main Command
```bash
todo --version          # Show version information
todo --help            # Show help information
```

### Subcommands Overview
```bash
todo add <title> [options]              # Add new task
todo list [options]                     # List tasks
todo edit <id> [options]                # Edit existing task
todo delete <id>                        # Delete task
todo complete <id>                      # Mark task as completed
todo uncomplete <id>                    # Mark task as not completed
```

## Detailed Command Specifications

### 1. Add Command
```bash
todo add <title>
todo add <title> --description <text>
todo add <title> -d <text>              # Short option
```

**Parameters**:
- `title` (required): Task title, 1-200 characters
- `--description/-d` (optional): Task description, max 1000 characters

**Success Output**:
```
Task added successfully:
  ID: 5
  Title: Learn Python
  Description: Study Python programming basics
  Status: Pending
  Created: 2025-09-04 10:30:15
```

**Error Cases**:
```bash
# Empty title
$ todo add ""
Error: Task title cannot be empty

# Title too long
$ todo add "Very long title that exceeds the maximum allowed length..."
Error: Task title must be 200 characters or less

# Description too long  
$ todo add "Title" --description "Very long description..."
Error: Task description must be 1000 characters or less
```

**Exit Codes**:
- 0: Success
- 1: Validation error
- 2: Database error

### 2. List Command
```bash
todo list                              # All tasks
todo list --completed                 # Only completed tasks
todo list --pending                   # Only pending tasks
todo list --format json               # JSON output
todo list --format table              # Table output (default)
```

**Options**:
- `--completed`: Show only completed tasks
- `--pending`: Show only pending tasks  
- `--format`: Output format (table, json)

**Success Output (Table)**:
```
ID  Title           Description         Status      Created
1   Learn Python    Study basics        Pending     2025-09-04 10:30
2   Write Tests     Add test coverage   Completed   2025-09-04 09:15
3   Deploy App      Release to prod     Pending     2025-09-04 11:00
```

**Success Output (JSON)**:
```json
{
  "tasks": [
    {
      "id": 1,
      "title": "Learn Python",
      "description": "Study basics",
      "completed": false,
      "created_at": "2025-09-04T10:30:15",
      "updated_at": "2025-09-04T10:30:15"
    }
  ],
  "total": 1,
  "filter": "all"
}
```

**Empty Result**:
```
No tasks found.
```

**Exit Codes**:
- 0: Success (including empty results)
- 2: Database error

### 3. Edit Command
```bash
todo edit <id> --title <new_title>
todo edit <id> --description <new_description>
todo edit <id> -t <new_title> -d <new_description>
```

**Parameters**:
- `id` (required): Task ID to edit
- `--title/-t` (optional): New task title
- `--description/-d` (optional): New task description

**Success Output**:
```
Task updated successfully:
  ID: 5
  Title: Learn Advanced Python
  Description: Study advanced Python concepts
  Status: Pending
  Updated: 2025-09-04 11:45:20
```

**Error Cases**:
```bash
# Task not found
$ todo edit 999 --title "New title"
Error: Task with ID 999 not found

# No changes provided
$ todo edit 5
Error: No changes specified. Use --title or --description

# Invalid title
$ todo edit 5 --title ""
Error: Task title cannot be empty
```

**Exit Codes**:
- 0: Success
- 1: Validation error (invalid input, no changes)
- 2: Database error
- 3: Task not found

### 4. Delete Command
```bash
todo delete <id>
todo delete <id> --confirm             # Skip confirmation prompt
```

**Parameters**:
- `id` (required): Task ID to delete
- `--confirm` (optional): Skip confirmation prompt

**Success Output**:
```bash
# Without --confirm
Delete task "Learn Python" (ID: 5)? [y/N]: y
Task deleted successfully.

# With --confirm
Task deleted successfully.
```

**Error Cases**:
```bash
# Task not found
$ todo delete 999
Error: Task with ID 999 not found

# User cancellation
$ todo delete 5
Delete task "Learn Python" (ID: 5)? [y/N]: n
Operation cancelled.
```

**Exit Codes**:
- 0: Success
- 1: User cancelled
- 2: Database error
- 3: Task not found

### 5. Complete Command
```bash
todo complete <id>
```

**Parameters**:
- `id` (required): Task ID to mark as completed

**Success Output**:
```
Task marked as completed:
  ID: 5
  Title: Learn Python
  Status: Completed
  Completed: 2025-09-04 12:00:30
```

**Error Cases**:
```bash
# Task not found
$ todo complete 999
Error: Task with ID 999 not found

# Already completed
$ todo complete 5
Task is already completed.
```

**Exit Codes**:
- 0: Success (including already completed)
- 2: Database error
- 3: Task not found

### 6. Uncomplete Command
```bash
todo uncomplete <id>
```

**Parameters**:
- `id` (required): Task ID to mark as not completed

**Success Output**:
```
Task marked as pending:
  ID: 5
  Title: Learn Python
  Status: Pending
  Updated: 2025-09-04 12:05:15
```

**Error Cases**:
```bash
# Task not found
$ todo uncomplete 999
Error: Task with ID 999 not found

# Already pending
$ todo uncomplete 5
Task is already pending.
```

**Exit Codes**:
- 0: Success (including already pending)
- 2: Database error
- 3: Task not found

## Global Options

### Help and Version
```bash
todo --help             # Show main help
todo --version          # Show version
todo <command> --help   # Show command-specific help
```

### Configuration
```bash
todo --db <path>        # Use custom database file
todo --verbose          # Verbose output
todo --quiet            # Suppress non-error output
```

**Environment Variables**:
- `TODO_DB_PATH`: Default database file path
- `TODO_DEFAULT_FORMAT`: Default output format (table/json)

## Output Format Standards

### Error Messages
- Prefix with "Error: "
- Single line when possible
- Include helpful suggestions when appropriate
- Use stderr for error output

### Success Messages
- Clear, actionable feedback
- Include relevant details (ID, title, timestamps)
- Use stdout for normal output

### JSON Format
- Consistent structure across all commands
- Include metadata (total count, filters applied)
- Use ISO 8601 format for timestamps
- Proper error objects in JSON mode

## Compatibility Requirements

### Shell Integration
- Support command completion (bash, zsh)
- Return appropriate exit codes for scripting
- Handle SIGINT (Ctrl+C) gracefully

### Character Encoding
- Full UTF-8 support for task titles and descriptions
- Proper handling of special characters
- Cross-platform compatibility (Windows, macOS, Linux)

### Configuration Files
- Optional config file: `~/.todo/config.json`
- Override with command-line options
- Validation of config file format

---
*CLI Interface contract complete - Ready for test generation*
