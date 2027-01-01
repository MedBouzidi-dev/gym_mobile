import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

import '../../../core/database/app_database.dart';
import '../models/local_user.dart';

class AuthRepository {
  AuthRepository({AppDatabase? database}) : _database = database ?? AppDatabase.instance;

  final AppDatabase _database;

  Future<LocalUser> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    if (firstName.trim().isEmpty || lastName.trim().isEmpty) {
      throw Exception('First name and last name are required');
    }
    if (!cleanEmail.contains('@') || password.length < 6) {
      throw Exception('Enter a valid email and a password with at least 6 characters');
    }

    final db = await _database.database;
    final existing = await db.query('users', where: 'email = ?', whereArgs: [cleanEmail], limit: 1);
    if (existing.isNotEmpty) throw Exception('An account with this email already exists');

    final salt = _generateSalt();
    final now = DateTime.now().toIso8601String();
    final id = await db.insert('users', {
      'first_name': firstName.trim(),
      'last_name': lastName.trim(),
      'email': cleanEmail,
      'password_hash': _hashPassword(password, salt),
      'password_salt': salt,
      'is_logged_in': 1,
      'created_at': now,
      'updated_at': now,
    });
    final row = (await db.query('users', where: 'id = ?', whereArgs: [id], limit: 1)).first;
    return LocalUser.fromMap(row);
  }

  Future<LocalUser?> login(String email, String password) async {
    final db = await _database.database;
    final cleanEmail = email.trim().toLowerEmpty();
    final rows = await db.query('users', where: 'email = ?', whereArgs: [cleanEmail], limit: 1);
    if (rows.isEmpty) return null;
    final row = rows.first;
    final hash = _hashPassword(password, row['password_salt'] as String);
    if (hash != row['password_hash']) return null;

    await db.update('users', {'is_logged_in': 0});
    await db.update('users', {'is_logged_in': 1, 'updated_at': DateTime.now().toIso8601String()}, where: 'id = ?', whereArgs: [row['id']]);
    return LocalUser.fromMap(row);
  }

  Future<LocalUser?> getLoggedInUser() async {
    final db = await _database.database;
    final rows = await db.query('users', where: 'is_logged_in = 1', limit: 1);
    return rows.isEmpty ? null : LocalUser.fromMap(rows.first);
  }

  Future<void> logout() async {
    final db = await _database.database;
    await db.update('users', {'is_logged_in': 0});
  }

  Future<LocalUser> updateProfile(LocalUser user) async {
    if (user.id == null) throw Exception('User is not connected');
    final db = await _database.database;
    await db.update('users', {
      'first_name': user.firstName.trim(),
      'last_name': user.lastName.trim(),
      'email': user.email.trim().toLowerCase(),
      'age': user.age,
      'weight_kg': user.weightKg,
      'height_cm': user.heightCm,
      'fitness_goal': user.fitnessGoal,
      'updated_at': DateTime.now().toIso8601String(),
    }, where: 'id = ?', whereArgs: [user.id]);
    final row = (await db.query('users', where: 'id = ?', whereArgs: [user.id], limit: 1)).first;
    return LocalUser.fromMap(row);
  }

  String _generateSalt() {
    final random = Random.secure();
    return base64Url.encode(List<int>.generate(16, (_) => random.nextInt(256)));
  }

  String _hashPassword(String password, String salt) {
    var digest = Hmac(sha256, utf8.encode(salt)).convert(utf8.encode(password)).bytes;
    for (var i = 1; i < 10000; i++) {
      digest = Hmac(sha256, utf8.encode(salt)).convert(digest).bytes;
    }
    return base64Url.encode(digest);
  }
}

extension on String {
  String toLowerEmpty() => trim().toLowerCase();
}
