import 'dart:convert';
import 'package:http/http.dart' as http;

class PrivacyService {

  static const String baseUrl = "http://127.0.0.1:8000/api";

  /// GET privacy settings
  static Future<Map<String, dynamic>> getSettings(String token) async {

    final response = await http.get(
      Uri.parse("$baseUrl/privacy-settings/"),
      headers: {
        "Authorization": "Bearer $token"
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception("Failed to load settings");
  }

  /// UPDATE privacy setting
  static Future<void> updateSettings(
      String token,
      Map<String, dynamic> data) async {

    await http.patch(
      Uri.parse("$baseUrl/privacy-settings/"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token"
      },
      body: jsonEncode(data),
    );
  }
}