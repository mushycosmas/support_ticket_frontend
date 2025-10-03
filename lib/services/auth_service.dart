import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import '../utils/api.dart';

class AuthService {
  final storage = const FlutterSecureStorage();
  Map<String, dynamic>? currentUser;

  // Register
  Future<bool> register(String name, String email, String password) async {
    final response = await http.post(
      Uri.parse("${Api.baseUrl}/register"),
      headers: Api.headers(),
      body: jsonEncode({
        "name": name,
        "email": email,
        "password": password,
        "password_confirmation": password,
      }),
    );

    return response.statusCode == 201;
  }

  // Login
  Future<bool> login(String email, String password) async {
    final response = await http.post(
      Uri.parse("${Api.baseUrl}/login"),
      headers: Api.headers(),
      body: jsonEncode({
        "email": email,
        "password": password,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      // Save token
      await storage.write(key: "token", value: data['token']);

      // Save user info
      currentUser = {
        'name': data['user']['name'],
        'email': data['user']['email'],
      };
      await storage.write(key: "user", value: jsonEncode(currentUser));

      return true;
    }
    return false;
  }

  // Load user from storage
  Future<void> loadUser() async {
    try {
      final userStr = await storage.read(key: "user");
      if (userStr != null) {
        currentUser = jsonDecode(userStr);
      }
    } catch (e) {
      currentUser = null;
    }
  }

  // Get token
  Future<String?> getToken() async {
    return await storage.read(key: "token");
  }

  // Logout
  Future<void> logout() async {
    await storage.delete(key: "token");
    await storage.delete(key: "user");
    currentUser = null;
  }
}
