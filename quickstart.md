# Quickstart Guide: Python SQLite ToDoアプリ

**Version**: 1.0.0  
**Created**: 2025-09-04  
**Prerequisites**: Python 3.9+, pip

## インストール

### 1. 依存関係のインストール
```bash
# Production dependencies
pip install click sqlite3

# Development dependencies (PEP8 compliance)
pip install black flake8 isort mypy pytest pytest-cov
```

### 2. プロジェクトセットアップ
```bash
# Clone or create project directory
mkdir python-todo-app
cd python-todo-app

# Create source structure
mkdir -p src/todo_lib/{models,database,services}
mkdir -p src/todo_cli/commands
mkdir -p tests/{contract,integration,unit}

# Initialize Python packages
touch src/__init__.py
touch src/todo_lib/__init__.py
touch src/todo_cli/__init__.py
touch tests/__init__.py
```

## 使用方法

### 基本的なタスク管理

#### 1. 新しいタスクを追加
```bash
# シンプルなタスク
$ todo add "Learn Python"
Task added successfully:
  ID: 1
  Title: Learn Python
  Status: Pending
  Created: 2025-09-04 10:30:15

# 詳細説明付きタスク
$ todo add "Build Todo App" --description "Create a CLI todo application with SQLite"
Task added successfully:
  ID: 2
  Title: Build Todo App
  Description: Create a CLI todo application with SQLite
  Status: Pending
  Created: 2025-09-04 10:31:20
```

#### 2. タスク一覧の表示
```bash
# すべてのタスク
$ todo list
ID  Title           Description                             Status    Created
1   Learn Python                                            Pending   2025-09-04 10:30
2   Build Todo App  Create a CLI todo application with...   Pending   2025-09-04 10:31

# 未完了タスクのみ
$ todo list --pending
ID  Title           Description                             Status    Created
1   Learn Python                                            Pending   2025-09-04 10:30
2   Build Todo App  Create a CLI todo application with...   Pending   2025-09-04 10:31

# JSON形式で出力
$ todo list --format json
{
  "tasks": [
    {
      "id": 1,
      "title": "Learn Python",
      "description": null,
      "completed": false,
      "created_at": "2025-09-04T10:30:15",
      "updated_at": "2025-09-04T10:30:15"
    }
  ],
  "total": 1,
  "filter": "all"
}
```

#### 3. タスクの完了
```bash
$ todo complete 1
Task marked as completed:
  ID: 1
  Title: Learn Python
  Status: Completed
  Completed: 2025-09-04 12:00:30

# 完了済みタスクの確認
$ todo list --completed
ID  Title           Status      Created      Completed
1   Learn Python    Completed   2025-09-04   2025-09-04 12:00
```

#### 4. タスクの編集
```bash
# タイトルの変更
$ todo edit 2 --title "Build Advanced Todo App"
Task updated successfully:
  ID: 2
  Title: Build Advanced Todo App
  Status: Pending
  Updated: 2025-09-04 11:45:20

# 説明の追加/変更
$ todo edit 2 --description "Create a feature-rich CLI todo application with SQLite database"
Task updated successfully:
  ID: 2
  Description: Create a feature-rich CLI todo application with SQLite database
  Updated: 2025-09-04 11:46:15
```

#### 5. タスクの削除
```bash
$ todo delete 2
Delete task "Build Advanced Todo App" (ID: 2)? [y/N]: y
Task deleted successfully.

# 確認をスキップ
$ todo delete 3 --confirm
Task deleted successfully.
```

### 高度な使用方法

#### カスタムデータベース場所
```bash
# 環境変数で設定
export TODO_DB_PATH="/path/to/custom/todo.db"
todo list

# コマンドラインオプションで指定
todo --db "/path/to/custom/todo.db" list
```

#### 出力形式のカスタマイズ
```bash
# デフォルトの出力形式を設定
export TODO_DEFAULT_FORMAT="json"
todo list  # JSON形式で出力

# 詳細出力モード
todo --verbose add "Detailed task"

# 静音モード（エラーのみ出力）
todo --quiet list
```

## 開発・検証ワークフロー

### 1. PEP8準拠チェック
```bash
# コードフォーマット
black src/ tests/

# インポート整理
isort src/ tests/

# リント検査
flake8 src/ tests/

# 型チェック
mypy src/
```

### 2. テスト実行
```bash
# 全テスト実行
pytest

# カバレッジ付きテスト
pytest --cov=src --cov-report=html

# 特定のテストタイプのみ
pytest tests/unit/          # ユニットテスト
pytest tests/integration/   # 統合テスト
pytest tests/contract/      # 契約テスト
```

### 3. データベース検証
```bash
# スキーマの確認
sqlite3 ~/.todo/todo.db ".schema"

# データの確認
sqlite3 ~/.todo/todo.db "SELECT * FROM tasks;"

# データベース整合性チェック
sqlite3 ~/.todo/todo.db "PRAGMA integrity_check;"
```

## 典型的なワークフロー例

### 日常のタスク管理
```bash
# 朝: 今日のタスクを確認
todo list --pending

# 新しいタスクを追加
todo add "Review pull requests" --description "Review and merge pending PRs"
todo add "Update documentation"
todo add "Plan sprint retrospective"

# 作業開始
todo list --pending

# タスク完了
todo complete 5
todo complete 6

# 夕方: 今日の進捗確認
todo list --completed
todo list --pending
```

### プロジェクト管理
```bash
# プロジェクトタスクの追加
todo add "Design user interface" --description "Create wireframes and mockups"
todo add "Implement user authentication"
todo add "Write API documentation"
todo add "Setup CI/CD pipeline"

# 進捗確認
todo list

# タスクの修正
todo edit 7 --title "Design responsive user interface"
todo edit 8 --description "Implement JWT-based user authentication with refresh tokens"

# 完了したタスクの確認
todo list --completed
```

## トラブルシューティング

### よくある問題

#### データベースファイルが見つからない
```bash
# デフォルト場所の確認
ls ~/.todo/todo.db

# カスタムパスを指定
todo --db "./my-todo.db" list
```

#### 権限エラー
```bash
# データベースディレクトリの権限確認
ls -la ~/.todo/

# 権限修正
chmod 755 ~/.todo/
chmod 644 ~/.todo/todo.db
```

#### 文字化け
```bash
# 環境変数の確認
echo $LANG
echo $LC_ALL

# UTF-8設定
export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8
```

### デバッグモード
```bash
# 詳細ログ出力
todo --verbose list

# データベースクエリのトレース
TODO_DEBUG=1 todo list
```

## 設定ファイル（オプション）

### ~/.todo/config.json
```json
{
  "database": {
    "path": "~/.todo/todo.db",
    "backup_enabled": true,
    "backup_interval": "daily"
  },
  "display": {
    "default_format": "table",
    "date_format": "YYYY-MM-DD HH:mm",
    "max_description_length": 50
  },
  "behavior": {
    "confirm_delete": true,
    "auto_backup": true,
    "completion_sound": false
  }
}
```

## パフォーマンス指標

### 期待されるパフォーマンス
- タスク追加: < 50ms
- タスク一覧表示: < 100ms (1000件まで)
- タスク検索: < 50ms
- データベースサイズ: < 10MB (10,000タスク)

### ベンチマーク例
```bash
# 大量データでのテスト
time todo list  # 実行時間測定

# メモリ使用量確認
ps aux | grep todo
```

---
*Ready for implementation - All contracts and guides complete*
