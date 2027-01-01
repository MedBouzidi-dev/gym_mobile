import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../../core/database/app_database.dart';
import '../../model/exercice.dart';
import '../../model/workout.dart';

class WorkoutRepository {
  WorkoutRepository({AppDatabase? database}) : _database = database ?? AppDatabase.instance;
  final AppDatabase _database;

  static const days = ['MONDAY', 'TUESDAY', 'WEDNESDAY', 'THURSDAY', 'FRIDAY', 'SATURDAY', 'SUNDAY'];

  Future<int?> _currentUserId(Database db) async {
    final rows = await db.query('users', where: 'is_logged_in = 1', limit: 1);
    return rows.isEmpty ? null : rows.first['id'] as int;
  }

  Future<List<WorkoutProgram>> getAll() async {
    final db = await _database.database;
    final userId = await _currentUserId(db);
    if (userId == null) return [];
    final rows = await db.query('workout_programs', where: 'user_id = ?', whereArgs: [userId], orderBy: 'created_at DESC');
    final programs = <WorkoutProgram>[];
    for (final row in rows) {
      programs.add(await _getProgram(db, row['id'] as int));
    }
    return programs;
  }

  Future<WorkoutProgram?> getActive() async {
    final db = await _database.database;
    final userId = await _currentUserId(db);
    if (userId == null) return null;
    final rows = await db.query('workout_programs', where: 'user_id = ? AND active = 1', whereArgs: [userId], limit: 1);
    return rows.isEmpty ? null : _getProgram(db, rows.first['id'] as int);
  }

  Future<WorkoutProgram> create(String name, String description) async {
    final db = await _database.database;
    final userId = await _currentUserId(db);
    if (userId == null) throw Exception('No connected user');
    if (name.trim().isEmpty) throw Exception('Program name is required');

    late int programId;
    await db.transaction((txn) async {
      final now = DateTime.now().toIso8601String();
      programId = await txn.insert('workout_programs', {
        'user_id': userId,
        'name': name.trim(),
        'description': description.trim(),
        'active': 0,
        'created_at': now,
        'updated_at': now,
      });
      for (final day in days) {
        await txn.insert('workout_days', {'program_id': programId, 'day_of_week': day, 'rest_day': 0});
      }
    });
    return _getProgram(db, programId);
  }

  Future<WorkoutProgram> update(int id, String name, String description) async {
    final db = await _database.database;
    await db.update('workout_programs', {
      'name': name.trim(),
      'description': description.trim(),
      'updated_at': DateTime.now().toIso8601String(),
    }, where: 'id = ?', whereArgs: [id]);
    return _getProgram(db, id);
  }

  Future<WorkoutProgram> get(int id) async => _getProgram(await _database.database, id);

  Future<void> delete(int id) async {
    final db = await _database.database;
    await db.delete('workout_programs', where: 'id = ?', whereArgs: [id]);
  }

  Future<WorkoutProgram> activate(int id) async {
    final db = await _database.database;
    final userId = await _currentUserId(db);
    if (userId == null) throw Exception('No connected user');
    await db.transaction((txn) async {
      await txn.update('workout_programs', {'active': 0}, where: 'user_id = ?', whereArgs: [userId]);
      await txn.update('workout_programs', {'active': 1, 'updated_at': DateTime.now().toIso8601String()}, where: 'id = ? AND user_id = ?', whereArgs: [id, userId]);
    });
    return _getProgram(db, id);
  }

  Future<WorkoutProgram> deactivate(int id) async {
    final db = await _database.database;
    await db.update('workout_programs', {'active': 0}, where: 'id = ?', whereArgs: [id]);
    return _getProgram(db, id);
  }

  Future<void> setRestDay(int programId, String day, bool restDay) async {
    final db = await _database.database;
    await db.update('workout_days', {'rest_day': restDay ? 1 : 0},
        where: 'program_id = ? AND day_of_week = ?', whereArgs: [programId, day]);
  }

  Future<PlannedExercise> addExercise(int programId, String day, Exercice exercise, List<int> reps, String? notes) async {
    final db = await _database.database;
    final dayRows = await db.query('workout_days', where: 'program_id = ? AND day_of_week = ?', whereArgs: [programId, day], limit: 1);
    if (dayRows.isEmpty) throw Exception('Workout day not found');
    final dayId = dayRows.first['id'] as int;

    late int plannedId;
    await db.transaction((txn) async {
      await txn.insert('exercise_cache', {
        'exercise_id': exercise.exerciseId,
        'name': exercise.name,
        'gif_url': exercise.gifUrl,
        'body_parts_json': jsonEncode(exercise.bodyParts),
        'equipments_json': jsonEncode(exercise.equipments),
        'target_muscles_json': jsonEncode(exercise.targetMuscles),
        'secondary_muscles_json': jsonEncode(exercise.secondaryMuscles),
        'instructions_json': jsonEncode(exercise.instructions),
        'cached_at': DateTime.now().toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);

      final count = Sqflite.firstIntValue(await txn.rawQuery('SELECT COUNT(*) FROM planned_exercises WHERE day_id = ?', [dayId])) ?? 0;
      plannedId = await txn.insert('planned_exercises', {
        'day_id': dayId,
        'external_exercise_id': exercise.exerciseId,
        'exercise_name': exercise.name,
        'exercise_gif_url': exercise.gifUrl,
        'notes': notes,
        'order_index': count,
      });
      for (var i = 0; i < reps.length; i++) {
        await txn.insert('exercise_sets', {'planned_exercise_id': plannedId, 'set_number': i + 1, 'reps': reps[i]});
      }
    });

    return _getPlannedExercise(db, plannedId);
  }

  Future<PlannedExercise> updateExercise(int programId, String day, PlannedExercise exercise) async {
    final db = await _database.database;
    await db.transaction((txn) async {
      await txn.update('planned_exercises', {
        'exercise_name': exercise.exerciseName,
        'exercise_gif_url': exercise.exerciseGifUrl,
        'notes': exercise.notes,
        'order_index': exercise.orderIndex,
      }, where: 'id = ?', whereArgs: [exercise.id]);
      await txn.delete('exercise_sets', where: 'planned_exercise_id = ?', whereArgs: [exercise.id]);
      for (final set in exercise.sets) {
        await txn.insert('exercise_sets', {'planned_exercise_id': exercise.id, 'set_number': set.setNumber, 'reps': set.reps});
      }
    });
    return _getPlannedExercise(db, exercise.id!);
  }

  Future<void> deleteExercise(int programId, String day, int exerciseId) async {
    final db = await _database.database;
    await db.delete('planned_exercises', where: 'id = ?', whereArgs: [exerciseId]);
  }

  Future<WorkoutProgram> _getProgram(Database db, int id) async {
    final rows = await db.query('workout_programs', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) throw Exception('Workout program not found');
    final row = rows.first;
    final dayRows = await db.query('workout_days', where: 'program_id = ?', whereArgs: [id], orderBy: "CASE day_of_week WHEN 'MONDAY' THEN 1 WHEN 'TUESDAY' THEN 2 WHEN 'WEDNESDAY' THEN 3 WHEN 'THURSDAY' THEN 4 WHEN 'FRIDAY' THEN 5 WHEN 'SATURDAY' THEN 6 ELSE 7 END");
    final dayModels = <WorkoutDay>[];
    for (final dayRow in dayRows) {
      final exerciseRows = await db.query('planned_exercises', where: 'day_id = ?', whereArgs: [dayRow['id']], orderBy: 'order_index ASC, id ASC');
      final exercises = <PlannedExercise>[];
      for (final exerciseRow in exerciseRows) {
        exercises.add(await _getPlannedExercise(db, exerciseRow['id'] as int));
      }
      dayModels.add(WorkoutDay(id: dayRow['id'] as int, dayOfWeek: dayRow['day_of_week'] as String, restDay: dayRow['rest_day'] == 1, exercises: exercises));
    }
    return WorkoutProgram(id: id, name: row['name'] as String, description: row['description'] as String, active: row['active'] == 1, days: dayModels);
  }

  Future<PlannedExercise> _getPlannedExercise(Database db, int id) async {
    final rows = await db.query('planned_exercises', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) throw Exception('Planned exercise not found');
    final row = rows.first;
    final setRows = await db.query('exercise_sets', where: 'planned_exercise_id = ?', whereArgs: [id], orderBy: 'set_number ASC');
    final sets = setRows.map((set) => WorkoutSet(id: set['id'] as int, setNumber: set['set_number'] as int, reps: set['reps'] as int)).toList();
    return PlannedExercise(id: id, externalExerciseId: row['external_exercise_id'] as String, exerciseName: row['exercise_name'] as String, exerciseGifUrl: row['exercise_gif_url'] as String?, notes: row['notes'] as String?, orderIndex: row['order_index'] as int, sets: sets);
  }
}
