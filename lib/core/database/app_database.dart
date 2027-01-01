import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._();

  static const int schemaVersion = 2;

  static final AppDatabase instance = AppDatabase._();
  static Database? _testDatabase;

  static Future<void> useDatabase(Database database) async {
    _testDatabase = database;
  }

  static Future<void> closeTestDatabase() async {
    await _testDatabase?.close();
    _testDatabase = null;
  }

  static Future<void> createSchema(
    Database db, {
    int version = schemaVersion,
  }) async {
    await AppDatabase.instance._create(db, version);
  }

  static Future<void> upgradeSchema(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    await AppDatabase.instance._upgrade(db, oldVersion, newVersion);
  }

  Future<Database> get database async {
    if (_testDatabase != null) return _testDatabase!;
    return _openDatabase();
  }

  static Database? _database;

  Future<Database> _openDatabase() async {
    if (_database != null) return _database!;
    final path = p.join(await getDatabasesPath(), 'gymmate_local.db');
    _database = await openDatabase(
      path,
      version: schemaVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _create,
      onUpgrade: _upgrade,
    );
    return _database!;
  }

  Future<void> _create(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        first_name TEXT NOT NULL,
        last_name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE COLLATE NOCASE,
        password_hash TEXT NOT NULL,
        password_salt TEXT NOT NULL,
        age INTEGER,
        weight_kg REAL,
        height_cm REAL,
        fitness_goal TEXT,
        is_logged_in INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE workout_programs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        description TEXT NOT NULL DEFAULT '',
        active INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
        UNIQUE(user_id, name)
      )
    ''');

    await db.execute('''
      CREATE TABLE workout_days (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        program_id INTEGER NOT NULL,
        day_of_week TEXT NOT NULL,
        rest_day INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (program_id) REFERENCES workout_programs(id) ON DELETE CASCADE,
        UNIQUE(program_id, day_of_week)
      )
    ''');

    await db.execute('''
      CREATE TABLE exercise_cache (
        exercise_id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        gif_url TEXT NOT NULL DEFAULT '',
        body_parts_json TEXT NOT NULL DEFAULT '[]',
        equipments_json TEXT NOT NULL DEFAULT '[]',
        target_muscles_json TEXT NOT NULL DEFAULT '[]',
        secondary_muscles_json TEXT NOT NULL DEFAULT '[]',
        instructions_json TEXT NOT NULL DEFAULT '[]',
        cached_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE planned_exercises (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        day_id INTEGER NOT NULL,
        external_exercise_id TEXT NOT NULL,
        exercise_name TEXT NOT NULL,
        exercise_gif_url TEXT,
        notes TEXT,
        order_index INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (day_id) REFERENCES workout_days(id) ON DELETE CASCADE,
        FOREIGN KEY (external_exercise_id) REFERENCES exercise_cache(exercise_id) ON DELETE RESTRICT
      )
    ''');

    await db.execute('''
      CREATE TABLE exercise_sets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        planned_exercise_id INTEGER NOT NULL,
        set_number INTEGER NOT NULL,
        reps INTEGER NOT NULL,
        FOREIGN KEY (planned_exercise_id) REFERENCES planned_exercises(id) ON DELETE CASCADE,
        UNIQUE(planned_exercise_id, set_number)
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_program_user ON workout_programs(user_id)',
    );
    await db.execute(
      'CREATE INDEX idx_days_program ON workout_days(program_id)',
    );
    await db.execute(
      'CREATE INDEX idx_planned_day ON planned_exercises(day_id)',
    );

    if (version >= 2) await _createV2(db);
  }

  Future<void> _upgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2 && newVersion >= 2) {
      await _createV2(db);
    }
  }

  Future<void> _createV2(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE training_sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        session_type TEXT NOT NULL CHECK (session_type IN ('STRENGTH', 'RUNNING')),
        scheduled_date TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'PLANNED'
          CHECK (status IN ('PLANNED', 'COMPLETED', 'SKIPPED')),
        workout_day_id INTEGER,
        title TEXT NOT NULL,
        run_type TEXT CHECK (run_type IS NULL OR run_type IN (
          'EASY_RUN', 'LONG_RUN', 'TEMPO_RUN', 'INTERVAL_TRAINING', 'RECOVERY_RUN', 'OTHER'
        )),
        description TEXT,
        planned_distance_km REAL CHECK (planned_distance_km IS NULL OR planned_distance_km >= 0),
        actual_distance_km REAL CHECK (actual_distance_km IS NULL OR actual_distance_km >= 0),
        duration_seconds INTEGER CHECK (duration_seconds IS NULL OR duration_seconds >= 0),
        notes TEXT,
        source TEXT NOT NULL DEFAULT 'MANUAL' CHECK (source IN ('MANUAL', 'STRAVA')),
        external_id TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
        FOREIGN KEY (workout_day_id) REFERENCES workout_days(id) ON DELETE SET NULL,
        CHECK (
          (session_type = 'RUNNING' AND run_type IS NOT NULL AND workout_day_id IS NULL)
          OR
          (session_type = 'STRENGTH' AND run_type IS NULL)
        )
      )
    ''');

    await db.execute('''
      CREATE TABLE body_measurements (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        measurement_date TEXT NOT NULL,
        weight_kg REAL NOT NULL CHECK (weight_kg > 0),
        height_cm REAL NOT NULL CHECK (height_cm > 0),
        body_fat_percentage REAL CHECK (
          body_fat_percentage IS NULL OR (body_fat_percentage >= 0 AND body_fat_percentage <= 100)
        ),
        muscle_mass_percentage REAL CHECK (
          muscle_mass_percentage IS NULL OR (muscle_mass_percentage >= 0 AND muscle_mass_percentage <= 100)
        ),
        notes TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
        UNIQUE (user_id, measurement_date)
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_training_sessions_user_date ON training_sessions(user_id, scheduled_date)',
    );
    await db.execute(
      'CREATE INDEX idx_training_sessions_user_type_date ON training_sessions(user_id, session_type, scheduled_date)',
    );
    await db.execute('''
      CREATE UNIQUE INDEX idx_strength_occurrence
      ON training_sessions(user_id, workout_day_id, scheduled_date)
      WHERE session_type = 'STRENGTH' AND workout_day_id IS NOT NULL
    ''');
    await db.execute('''
      CREATE UNIQUE INDEX idx_training_sessions_external_id
      ON training_sessions(user_id, source, external_id)
      WHERE external_id IS NOT NULL
    ''');
    await db.execute(
      'CREATE INDEX idx_measurements_user_date ON body_measurements(user_id, measurement_date DESC)',
    );
  }
}
