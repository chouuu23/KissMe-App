import 'dart:convert';
import 'package:http/http.dart' as http;

class ProfileService {

  static const String baseUrl = "http://127.0.0.1:8000/api";

  static Future<Map<String, dynamic>> getProfile(String token) async {

    final url = Uri.parse("$baseUrl/profile/");

    final response = await http.get(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
    );

    print("PROFILE STATUS = ${response.statusCode}");
    print("PROFILE BODY = ${response.body}");

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception("Profile API error ${response.statusCode}");
  }
}