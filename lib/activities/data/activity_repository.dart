import 'package:sqflite/sqflite.dart';

import '../../core/database/app_database.dart';
import '../models/training_session.dart';

class ActivityRepository {
  ActivityRepository({AppDatabase? database})
    : _database = database ?? AppDatabase.instance;

  final AppDatabase _database;

  Future<int> _currentUserId(DatabaseExecutor db) async {
    final rows = await db.query('users', where: 'is_logged_in = 1', limit: 1);
    if (rows.isEmpty) throw StateError('No connected user');
    return rows.first['id'] as int;
  }

  Future<List<TrainingSession>> getBetween(DateTime start, DateTime end) async {
    final db = await _database.database;
    final userId = await _currentUserId(db);
    final rows = await db.query(
      'training_sessions',
      where: 'user_id = ? AND scheduled_date >= ? AND scheduled_date <= ?',
      whereArgs: [userId, _dateOnly(start), _dateOnly(end)],
      orderBy: 'scheduled_date ASC, session_type ASC, id ASC',
    );
    return rows.map(TrainingSession.fromMap).toList();
  }

  Future<TrainingSession?> getById(int id) async {
    final db = await _database.database;
    final userId = await _currentUserId(db);
    final rows = await db.query(
      'training_sessions',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
      limit: 1,
    );
    return rows.isEmpty ? null : TrainingSession.fromMap(rows.first);
  }

  Future<TrainingSession> save(TrainingSession session) async {
    _validate(session);
    final db = await _database.database;
    final now = DateTime.now().toUtc().toIso8601String();
    late int savedId;

    await db.transaction((txn) async {
      final userId = await _currentUserId(txn);
      if (session.workoutDayId != null) {
        final dayRows = await txn.rawQuery(
          '''
          SELECT wd.id
          FROM workout_days wd
          JOIN workout_programs wp ON wp.id = wd.program_id
          WHERE wd.id = ? AND wp.user_id = ?
          LIMIT 1
        ''',
          [session.workoutDayId, userId],
        );
        if (dayRows.isEmpty || session.sessionType != SessionType.strength) {
          throw ArgumentError(
            'The selected workout day is not available to this user',
          );
        }
      }

      final values = session.toMap(userId: userId)..['updated_at'] = now;
      if (session.id == null) {
        values['created_at'] = now;
        savedId = await txn.insert('training_sessions', values);
      } else {
        final existing = await txn.query(
          'training_sessions',
          columns: ['created_at'],
          where: 'id = ? AND user_id = ?',
          whereArgs: [session.id, userId],
          limit: 1,
        );
        if (existing.isEmpty) throw StateError('Training session not found');
        values['created_at'] = existing.first['created_at'];
        await txn.update(
          'training_sessions',
          values,
          where: 'id = ? AND user_id = ?',
          whereArgs: [session.id, userId],
        );
        savedId = session.id!;
      }
    });

    final saved = await getById(savedId);
    if (saved == null) throw StateError('Could not reload the saved session');
    return saved;
  }

  Future<TrainingSession> saveStrengthOccurrence({
    required int workoutDayId,
    required DateTime date,
    required String title,
    required SessionStatus status,
  }) async {
    final db = await _database.database;
    final userId = await _currentUserId(db);
    final rows = await db.query(
      'training_sessions',
      where:
          'user_id = ? AND session_type = ? AND workout_day_id = ? AND scheduled_date = ?',
      whereArgs: [userId, 'STRENGTH', workoutDayId, _dateOnly(date)],
      limit: 1,
    );
    return save(
      TrainingSession(
        id: rows.isEmpty ? null : rows.first['id'] as int,
        sessionType: SessionType.strength,
        scheduledDate: date,
        status: status,
        workoutDayId: workoutDayId,
        title: title,
      ),
    );
  }

  Future<void> delete(int id) async {
    final db = await _database.database;
    final userId = await _currentUserId(db);
    await db.delete(
      'training_sessions',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
    );
  }

  void _validate(TrainingSession session) {
    if (session.title.trim().isEmpty)
      throw ArgumentError('A session title is required');
    if (session.sessionType == SessionType.running && session.runType == null) {
      throw ArgumentError('A running type is required');
    }
    if (session.sessionType == SessionType.strength &&
        session.runType != null) {
      throw ArgumentError('Strength sessions cannot have a running type');
    }
    if (session.plannedDistanceKm != null && session.plannedDistanceKm! < 0) {
      throw ArgumentError('Planned distance cannot be negative');
    }
    if (session.actualDistanceKm != null && session.actualDistanceKm! < 0) {
      throw ArgumentError('Actual distance cannot be negative');
    }
    if (session.durationSeconds != null && session.durationSeconds! < 0) {
      throw ArgumentError('Duration cannot be negative');
    }
    if (session.externalId != null && session.externalId!.trim().isEmpty) {
      throw ArgumentError('External ID cannot be blank');
    }
  }
}

String _dateOnly(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
