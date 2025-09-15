import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppUtils {
  static Future<void> saveToken(String token) async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    await preferences.setString("token", token);
  }

  static Future<String?> getToken() async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    return preferences.getString("token");
  }

  static Future<void> removeToken() async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    await preferences.remove("token");
  }

  static Future<void> saveUserRole(String role) async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    await preferences.setString("role", role);
  }

  static Future<String?> getUserRole() async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    return preferences.getString("role");
  }
}

final baseUrl = dotenv.env['BASE_URL'];
