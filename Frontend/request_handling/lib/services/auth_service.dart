import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:request_handling/models/user.dart';

import '../utils/app_utils.dart';

class AuthService {
  Future<void> registerUser({
    required String username,
    required String email,
    required String password,
    required String role,
  }) async {
    final url = Uri.parse("$baseUrl/api/users/register");

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'email': email,
          'password': password,
          'role': role,
        }),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
      } else {
        throw Exception('Failed to register user');
      }
    } catch (e) {
      throw Exception('Registration error: $e');
    }
  }

  Future<String> loginUser({
    required String email,
    required String password,
  }) async {
    final url = Uri.parse("$baseUrl/api/users/login");

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);

        if (responseData.containsKey('role')) {
          return responseData['role'] as String;
        } else {
          throw Exception('Role not found in response');
        }
      } else {
        throw Exception('Failed to login: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Login error: $e');
    }
  }
}
