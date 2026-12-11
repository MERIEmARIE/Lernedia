import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  Database? _db;

  Future<Database> get db async => _db ??= await _open('lernedia.db');

  Future<Database> openNamed(String databaseName) async {
    if (_db != null) {
      await _db!.close();
      _db = null;
    }

    _db = await _open(databaseName);
    return _db!;
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }

  Future<Database> _open(String databaseName) async {
    final path = p.join(await getDatabasesPath(), databaseName);

    return openDatabase(
      path,
      version: 2,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS profiles (
              django_user_id INTEGER PRIMARY KEY,
              email          TEXT NOT NULL,
              full_name      TEXT NOT NULL DEFAULT '',
              name           TEXT NOT NULL DEFAULT '',
              avatar_url     TEXT NOT NULL DEFAULT '',
              phone_number   TEXT NOT NULL DEFAULT '',
              occupation     TEXT NOT NULL DEFAULT '',
              age            INTEGER,
              learning_goal  TEXT NOT NULL DEFAULT '',
              updated_at     TEXT NOT NULL
            )
          ''');
        }
      },
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE sync_state (
            key   TEXT PRIMARY KEY,
            value TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE topics (
            id          INTEGER PRIMARY KEY,
            server_id   INTEGER,
            name        TEXT NOT NULL UNIQUE,
            description TEXT,
            updated_at  TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE user_topics (
            django_user_id INTEGER NOT NULL,
            topic_id       INTEGER NOT NULL,
            PRIMARY KEY (django_user_id, topic_id),
            FOREIGN KEY (topic_id) REFERENCES topics(id) ON DELETE CASCADE
          )
        ''');

        await db.execute('''
          CREATE TABLE saved_articles (
            id             INTEGER PRIMARY KEY AUTOINCREMENT,
            django_user_id INTEGER NOT NULL,
            server_id      INTEGER,
            title          TEXT NOT NULL,
            summary        TEXT,
            image_url      TEXT,
            article_url    TEXT NOT NULL,
            category       TEXT,
            is_deleted     INTEGER NOT NULL DEFAULT 0,
            dirty          INTEGER NOT NULL DEFAULT 0,
            updated_at     TEXT,
            UNIQUE (django_user_id, article_url)
          )
        ''');

        await db.execute('''
          CREATE TABLE reading_history (
            id               INTEGER PRIMARY KEY AUTOINCREMENT,
            django_user_id   INTEGER NOT NULL,
            server_id        INTEGER,
            title            TEXT NOT NULL,
            article_url      TEXT NOT NULL,
            category         TEXT,
            progress         INTEGER NOT NULL DEFAULT 0,
            duration_seconds INTEGER NOT NULL DEFAULT 0,
            read_at          TEXT NOT NULL,
            dirty            INTEGER NOT NULL DEFAULT 0,
            updated_at       TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE quiz_attempts (
            id              INTEGER PRIMARY KEY AUTOINCREMENT,
            django_user_id  INTEGER NOT NULL,
            server_id       INTEGER,
            quiz_id         INTEGER,
            article_title   TEXT NOT NULL,
            category        TEXT,
            score           INTEGER NOT NULL DEFAULT 0,
            total_questions INTEGER NOT NULL DEFAULT 0,
            attempted_at    TEXT NOT NULL,
            dirty           INTEGER NOT NULL DEFAULT 0,
            updated_at      TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE quiz_answers (
            id              INTEGER PRIMARY KEY AUTOINCREMENT,
            attempt_id      INTEGER NOT NULL,
            question_index  INTEGER NOT NULL,
            selected_answer INTEGER NOT NULL,
            is_correct      INTEGER NOT NULL DEFAULT 0,
            UNIQUE (attempt_id, question_index),
            FOREIGN KEY (attempt_id)
              REFERENCES quiz_attempts(id) ON DELETE CASCADE
          )
        ''');

        await db.execute('''
          CREATE TABLE sync_queue (
            id              INTEGER PRIMARY KEY AUTOINCREMENT,
            django_user_id  INTEGER,
            entity_type     TEXT NOT NULL,
            entity_id       INTEGER,
            operation       TEXT NOT NULL,
            payload         TEXT NOT NULL,
            retry_count     INTEGER NOT NULL DEFAULT 0,
            next_attempt_at TEXT,
            last_error      TEXT,
            created_at      TEXT NOT NULL,
            updated_at      TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE profiles (
            django_user_id INTEGER PRIMARY KEY,
            email          TEXT NOT NULL,
            full_name      TEXT NOT NULL DEFAULT '',
            name           TEXT NOT NULL DEFAULT '',
            avatar_url     TEXT NOT NULL DEFAULT '',
            phone_number   TEXT NOT NULL DEFAULT '',
            occupation     TEXT NOT NULL DEFAULT '',
            age            INTEGER,
            learning_goal  TEXT NOT NULL DEFAULT '',
            updated_at     TEXT NOT NULL
          )
        ''');

        const defaultTopics = <Map<String, Object?>>[
          {'name': 'AI', 'description': ''},
          {'name': 'Science', 'description': ''},
          {'name': 'Psychology', 'description': ''},
          {'name': 'Health', 'description': ''},
          {'name': 'History', 'description': ''},
          {'name': 'Business', 'description': ''},
          {'name': 'Philosophy', 'description': ''},
        ];

        for (final topic in defaultTopics) {
          await db.insert('topics', topic);
        }
      },
    );
  }
}