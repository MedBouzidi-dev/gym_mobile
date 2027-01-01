import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../../model/exercice.dart';

class ExerciseRepository {
  ExerciseRepository({AppDatabase? database, http.Client? client})
      : _database = database ?? AppDatabase.instance,
        _client = client ?? http.Client();

  static const apiUrl = 'https://oss.exercisedb.dev/api/v1/exercises';
  final AppDatabase _database;
  final http.Client _client;

  Future<List<Exercice>> search(String query, {bool forceRefresh = false}) async {
    if (!forceRefresh) {
      final cached = await _searchCache(query);
      if (cached.isNotEmpty) {
        _refreshInBackground(query);
        return cached;
      }
    }

    try {
      final uri = Uri.parse(query.trim().isEmpty
          ? '$apiUrl?limit=100&offset=0'
          : '$apiUrl?search=${Uri.encodeQueryComponent(query.trim())}&limit=100&offset=0');
      final response = await _client.get(uri).timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) throw Exception('Exercise service returned HTTP ${response.statusCode}');

      final decoded = jsonDecode(response.body);
      final list = decoded is List
          ? decoded
          : decoded is Map && decoded['data'] is List
              ? decoded['data'] as List
              : decoded is Map && decoded['exercises'] is List
                  ? decoded['exercises'] as List
                  : throw Exception('Unexpected ExerciseDB response');

      final exercises = list
          .whereType<Map>()
          .map((item) => Exercice.fromMap(Map<String, dynamic>.from(item)))
          .where((exercise) => exercise.exerciseId.isNotEmpty)
          .toList();
      await _saveCache(exercises);
      return query.trim().isEmpty
          ? exercises
          : exercises.where((exercise) => exercise.name.toLowerCase().contains(query.trim().toLowerCase())).toList();
    } catch (_) {
      final cached = await _searchCache(query);
      if (cached.isNotEmpty) return cached;
      rethrow;
    }
  }

  void _refreshInBackground(String query) {
    Future(() async {
      try {
        await search(query, forceRefresh: true);
      } catch (_) {}
    });
  }

  Future<void> _saveCache(List<Exercice> exercises) async {
    final db = await _database.database;
    await db.transaction((txn) async {
      for (final exercise in exercises) {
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
      }
    });
  }

  Future<List<Exercice>> _searchCache(String query) async {
    final db = await _database.database;
    final rows = await db.query(
      'exercise_cache',
      where: query.trim().isEmpty ? null : 'LOWER(name) LIKE ?',
      whereArgs: query.trim().isEmpty ? null : ['%${query.trim().toLowerCase()}%'],
      orderBy: 'cached_at DESC, name ASC',
      limit: 100,
    );
    return rows.map(_exerciseFromRow).toList();
  }

  Exercice _exerciseFromRow(Map<String, dynamic> row) => Exercice(
        exerciseId: row['exercise_id']?.toString() ?? '',
        name: row['name']?.toString() ?? '',
        gifUrl: row['gif_url']?.toString() ?? '',
        bodyParts: _stringList(row['body_parts_json']),
        equipments: _stringList(row['equipments_json']),
        targetMuscles: _stringList(row['target_muscles_json']),
        secondaryMuscles: _stringList(row['secondary_muscles_json']),
        instructions: _stringList(row['instructions_json']),
      );

  List<String> _stringList(dynamic value) {
    try {
      final decoded = jsonDecode(value?.toString() ?? '[]');
      return decoded is List ? decoded.map((item) => item.toString()).toList() : <String>[];
    } catch (_) {
      return <String>[];
    }
  }
}
