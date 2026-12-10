import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:gym_mobile/model/exercice.dart';
import 'package:gym_mobile/model/workout.dart';
import 'package:gym_mobile/services/auth_service.dart';
import 'package:http/http.dart' as http;

class WorkoutService {
  static final WorkoutService instance = WorkoutService._();
  WorkoutService._();

  final _storage = const FlutterSecureStorage();

  Future<Map<String, String>> get _headers async {
    final token = await _storage.read(key: 'jwt_token');
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<WorkoutProgram?> getActiveProgram() async {
    final response = await http.get(
      Uri.parse('${AuthService.baseUrl}/api/workout-programs/active'),
      headers: await _headers,
    );
    if (response.statusCode == 200) {
      return WorkoutProgram.fromJson(jsonDecode(response.body));
    }
    if (response.statusCode == 400 || response.statusCode == 404) return null;
    throw Exception(_error(response));
  }

  Future<WorkoutProgram> createProgram(String name, String description) async {
    final days = const ['MONDAY', 'TUESDAY', 'WEDNESDAY', 'THURSDAY', 'FRIDAY', 'SATURDAY', 'SUNDAY']
        .map((day) => {'dayOfWeek': day, 'restDay': false, 'exercises': []})
        .toList();
    final response = await http.post(
      Uri.parse('${AuthService.baseUrl}/api/workout-programs'),
      headers: await _headers,
      body: jsonEncode({'name': name, 'description': description, 'days': days}),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return WorkoutProgram.fromJson(jsonDecode(response.body));
    }
    throw Exception(_error(response));
  }

  Future<WorkoutProgram> updateProgram(int programId, String name, String description) async {
    final response = await http.put(
      Uri.parse('${AuthService.baseUrl}/api/workout-programs/$programId'),
      headers: await _headers,
      body: jsonEncode({'name': name, 'description': description}),
    );
    if (response.statusCode == 200) return WorkoutProgram.fromJson(jsonDecode(response.body));
    throw Exception(_error(response));
  }

  Future<WorkoutProgram> getProgram(int programId) async {
    final response = await http.get(
      Uri.parse('${AuthService.baseUrl}/api/workout-programs/$programId'),
      headers: await _headers,
    );
    if (response.statusCode == 200) return WorkoutProgram.fromJson(jsonDecode(response.body));
    throw Exception(_error(response));
  }

  Future<void> setRestDay(int programId, String day, bool restDay) async {
    final response = await http.put(
      Uri.parse('${AuthService.baseUrl}/api/workout-programs/$programId/days/$day?restDay=$restDay'),
      headers: await _headers,
    );
    if (response.statusCode != 200) throw Exception(_error(response));
  }

  Future<PlannedExercise> addExercise(int programId, String day, Exercice exercise, List<int> reps, String? notes) async {
    final response = await http.post(
      Uri.parse('${AuthService.baseUrl}/api/workout-programs/$programId/days/$day/exercises'),
      headers: await _headers,
      body: jsonEncode({
        'externalExerciseId': exercise.exerciseId,
        'exerciseName': exercise.name,
        'exerciseGifUrl': exercise.gifUrl,
        'notes': notes,
        'orderIndex': 0,
        'sets': List.generate(reps.length, (index) => {'setNumber': index + 1, 'reps': reps[index]}),
      }),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return PlannedExercise.fromJson(jsonDecode(response.body));
    }
    throw Exception(_error(response));
  }

  Future<PlannedExercise> updateExercise(int programId, String day, PlannedExercise exercise) async {
    final response = await http.put(
      Uri.parse('${AuthService.baseUrl}/api/workout-programs/$programId/days/$day/exercises/${exercise.id}'),
      headers: await _headers,
      body: jsonEncode(exercise.toJson()),
    );
    if (response.statusCode == 200) return PlannedExercise.fromJson(jsonDecode(response.body));
    throw Exception(_error(response));
  }

  Future<void> deleteExercise(int programId, String day, int exerciseId) async {
    final response = await http.delete(
      Uri.parse('${AuthService.baseUrl}/api/workout-programs/$programId/days/$day/exercises/$exerciseId'),
      headers: await _headers,
    );
    if (response.statusCode != 204) throw Exception(_error(response));
  }

  Future<List<Exercice>> searchExercises(String query) async {
    final url = query.trim().isEmpty
        ? '${AuthService.baseUrl}/api/exercises'
        : '${AuthService.baseUrl}/api/exercises/search?name=${Uri.encodeQueryComponent(query)}';
    final response = await http.get(Uri.parse(url), headers: await _headers);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as List<dynamic>;
      return data.map((item) => Exercice.fromMap(item as Map<String, dynamic>)).toList();
    }
    throw Exception(_error(response));
  }

  Future<List<WorkoutProgram>> getAllPrograms() async {
    final response = await http.get(
      Uri.parse('${AuthService.baseUrl}/api/workout-programs'),
      headers: await _headers,
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as List<dynamic>;
      return data.map((item) => WorkoutProgram.fromJson(item as Map<String, dynamic>)).toList();
    }
    throw Exception(_error(response));
  }

  Future<WorkoutProgram> activateProgram(int programId) async {
    final response = await http.patch(
      Uri.parse('${AuthService.baseUrl}/api/workout-programs/$programId/activate'),
      headers: await _headers,
    );
    if (response.statusCode == 200) return WorkoutProgram.fromJson(jsonDecode(response.body));
    throw Exception(_error(response));
  }

  Future<WorkoutProgram> deactivateProgram(int programId) async {
    final response = await http.patch(
      Uri.parse('${AuthService.baseUrl}/api/workout-programs/$programId/deactivate'),
      headers: await _headers,
    );
    if (response.statusCode == 200) return WorkoutProgram.fromJson(jsonDecode(response.body));
    throw Exception(_error(response));
  }

  Future<void> deleteProgram(int programId) async {
    final response = await http.delete(
      Uri.parse('${AuthService.baseUrl}/api/workout-programs/$programId'),
      headers: await _headers,
    );
    if (response.statusCode != 204) throw Exception(_error(response));
  }

  String _error(http.Response response) {
    try {
      final body = jsonDecode(response.body);
      return body['error']?.toString() ?? 'HTTP ${response.statusCode}';
    } catch (_) {
      return 'HTTP ${response.statusCode}';
    }
  }
}
