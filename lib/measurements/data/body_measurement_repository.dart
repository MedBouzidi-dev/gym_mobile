import 'package:sqflite/sqflite.dart';

import '../../core/database/app_database.dart';
import '../models/body_measurement.dart';

class BodyMeasurementRepository {
  BodyMeasurementRepository({AppDatabase? database})
    : _database = database ?? AppDatabase.instance;

  final AppDatabase _database;

  Future<int> _currentUserId(DatabaseExecutor db) async {
    final rows = await db.query('users', where: 'is_logged_in = 1', limit: 1);
    if (rows.isEmpty) throw StateError('No connected user');
    return rows.first['id'] as int;
  }

  Future<List<BodyMeasurement>> getHistory() async {
    final db = await _database.database;
    final userId = await _currentUserId(db);
    final rows = await db.query(
      'body_measurements',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'measurement_date DESC, id DESC',
    );
    return rows.map(BodyMeasurement.fromMap).toList();
  }

  Future<BodyMeasurement?> getLatest() async {
    final db = await _database.database;
    final userId = await _currentUserId(db);
    final rows = await db.query(
      'body_measurements',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'measurement_date DESC, id DESC',
      limit: 1,
    );
    return rows.isEmpty ? null : BodyMeasurement.fromMap(rows.first);
  }

  Future<BodyMeasurement> save(BodyMeasurement measurement) async {
    _validate(measurement);
    final db = await _database.database;
    final now = DateTime.now().toUtc().toIso8601String();
    late int measurementId;

    await db.transaction((txn) async {
      final userId = await _currentUserId(txn);
      final values = measurement.toMap(userId: userId)..['updated_at'] = now;
      if (measurement.id == null) {
        values['created_at'] = now;
        measurementId = await txn.insert('body_measurements', values);
      } else {
        final existing = await txn.query(
          'body_measurements',
          columns: ['created_at'],
          where: 'id = ? AND user_id = ?',
          whereArgs: [measurement.id, userId],
          limit: 1,
        );
        if (existing.isEmpty) throw StateError('Measurement not found');
        values['created_at'] = existing.first['created_at'];
        await txn.update(
          'body_measurements',
          values,
          where: 'id = ? AND user_id = ?',
          whereArgs: [measurement.id, userId],
        );
        measurementId = measurement.id!;
      }
    });

    final rows = await db.query(
      'body_measurements',
      where: 'id = ?',
      whereArgs: [measurementId],
      limit: 1,
    );
    if (rows.isEmpty)
      throw StateError('Could not reload the saved measurement');
    return BodyMeasurement.fromMap(rows.first);
  }

  Future<void> delete(int id) async {
    final db = await _database.database;
    final userId = await _currentUserId(db);
    await db.delete(
      'body_measurements',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
    );
  }

  void _validate(BodyMeasurement measurement) {
    if (measurement.weightKg <= 0)
      throw ArgumentError('Weight must be greater than zero');
    if (measurement.heightCm <= 0)
      throw ArgumentError('Height must be greater than zero');
    final bodyFat = measurement.bodyFatPercentage;
    if (bodyFat != null && (bodyFat < 0 || bodyFat > 100)) {
      throw ArgumentError('Body fat must be between 0 and 100 percent');
    }
    final muscleMass = measurement.muscleMassPercentage;
    if (muscleMass != null && (muscleMass < 0 || muscleMass > 100)) {
      throw ArgumentError('Muscle mass must be between 0 and 100 percent');
    }
  }
}
