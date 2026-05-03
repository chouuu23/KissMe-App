import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  /// CHANGE if using Android emulator
  /// Android emulator -> 10.0.2.2
  /// Flutter web / desktop -> 127.0.0.1
  static const String baseUrl = "http://127.0.0.1:8000/api";

  //////////////////////////////////////////////////////////////
  /// REGISTER USER
  //////////////////////////////////////////////////////////////
  static Future<void> registerUser({
    required String email,
    required String name,
    required String phone,
    required String address,
    required String password,
  }) async {
    final url = Uri.parse("$baseUrl/register/");

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "email": email,
        "name": name,
        "phone_number": phone,
        "address": address,
        "password": password,
      }),
    );

    if (response.statusCode == 201) {
      return;
    } else {
      throw Exception(_extractError(response));
    }
  }

  //////////////////////////////////////////////////////////////
  /// LOGIN USER
  //////////////////////////////////////////////////////////////
  static Future<void> loginUser({
    required String email,
    required String password,
  }) async {
    final url = Uri.parse("$baseUrl/login/");

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"email": email, "password": password}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      final prefs = await SharedPreferences.getInstance();

      /// Support both token formats
      final accessToken = data["access_token"] ?? data["access"];

      final refreshToken = data["refresh_token"] ?? data["refresh"];

      await prefs.setString("access_token", accessToken);
      await prefs.setString("refresh_token", refreshToken);
    } else {
      throw Exception(_extractError(response));
    }
  }

  //////////////////////////////////////////////////////////////
  /// FORGOT PASSWORD
  //////////////////////////////////////////////////////////////
  static Future<void> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    final url = Uri.parse("$baseUrl/forgot-password/");

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"email": email, "new_password": newPassword}),
    );

    if (response.statusCode != 200) {
      throw Exception(_extractError(response));
    }
  }

  //////////////////////////////////////////////////////////////
  /// CHECK IF USER IS LOGGED IN
  //////////////////////////////////////////////////////////////
  static Future<bool> isUserLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();

    final token = prefs.getString("access_token");

    return token != null && token.isNotEmpty;
  }

  //////////////////////////////////////////////////////////////
  /// GET ACCESS TOKEN
  //////////////////////////////////////////////////////////////
  static Future<String> getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("access_token");

    if (token == null || token.isEmpty) {
      throw Exception("No access token found. Please log in.");
    }

    return token;
  }

  //////////////////////////////////////////////////////////////
  /// REFRESH ACCESS TOKEN
  //////////////////////////////////////////////////////////////
  static Future<String> refreshAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    final refreshToken = prefs.getString("refresh_token");

    if (refreshToken == null || refreshToken.isEmpty) {
      throw Exception("No refresh token found. Please log in again.");
    }

    final response = await http.post(
      Uri.parse("$baseUrl/refresh/"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"refresh": refreshToken}),
    );

    if (response.statusCode != 200) {
      throw Exception("Session expired. Please log in again.");
    }

    final data = jsonDecode(response.body);
    final newAccessToken = data["access"] ?? data["access_token"];

    if (newAccessToken == null || newAccessToken.toString().isEmpty) {
      throw Exception("Invalid refresh response.");
    }

    await prefs.setString("access_token", newAccessToken.toString());
    return newAccessToken.toString();
  }

  //////////////////////////////////////////////////////////////
  /// GET AUTH HEADER
  /// (Useful helper for API requests)
  //////////////////////////////////////////////////////////////
  static Future<Map<String, String>> getAuthHeaders() async {
    final token = await getAccessToken();

    return {
      "Authorization": "Bearer $token",
      "Content-Type": "application/json",
    };
  }

  //////////////////////////////////////////////////////////////
  /// LOGOUT
  //////////////////////////////////////////////////////////////
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove("access_token");
    await prefs.remove("refresh_token");
  }

  //////////////////////////////////////////////////////////////
  /// SAFE ERROR PARSER
  //////////////////////////////////////////////////////////////
  static String _extractError(http.Response response) {
    try {
      final data = jsonDecode(response.body);
      return data.toString();
    } catch (_) {
      return "Server error (${response.statusCode})";
    }
  }
}
