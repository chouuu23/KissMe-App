import 'dart:convert';
import 'package:http/http.dart' as http;

class PasswordService {

  static const String baseUrl = "http://127.0.0.1:8000/api";

  static Future<void> changePassword(
      String token,
      String oldPassword,
      String newPassword
  ) async {

    final response = await http.post(
      Uri.parse("$baseUrl/change-password/"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token"
      },
      body: jsonEncode({
        "old_password": oldPassword,
        "new_password": newPassword
      }),
    );

    if (response.statusCode != 200) {
      throw Exception("Password change failed");
    }
  }
}