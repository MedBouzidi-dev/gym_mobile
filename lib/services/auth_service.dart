
import 'dart:convert';
import 'package:gym_mobile/model/UserConnected.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:gym_mobile/model/User.dart';

class AuthService {
  static const String baseUrl = 'http://localhost:8080';

  final storage = const FlutterSecureStorage();

  Future<bool> login(User user) async {
    final url = Uri.parse('$baseUrl/api/auth/login');

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'email': user.email,
        'password': user.password,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      final String token = data['token'];

      // Conversion JSON vers UserConnected
      final UserConnected userc =
          UserConnected.fromJson(data['user']);

      // Stockage JWT
      await storage.write(
        key: 'jwt_token',
        value: token,
      );

      // Stockage utilisateur
      await storage.write(
        key: 'connected_user',
        value: jsonEncode(data['user']),
      );

      return true;
    }

    print('Erreur login: ${response.statusCode}');
    print(response.body);

    return false;
  }
}
