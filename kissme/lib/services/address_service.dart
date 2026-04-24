import 'dart:convert';
import 'package:http/http.dart' as http;

class AddressService {

  static const String baseUrl = "http://127.0.0.1:8000/api";

  static Future<List<dynamic>> getAddresses(String token) async {
    final response = await http.get(
      Uri.parse("$baseUrl/addresses/"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json"
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to load addresses");
    }
  }

  static Future<void> addAddress(String token, Map data) async {
    await http.post(
      Uri.parse("$baseUrl/addresses/"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json"
      },
      body: jsonEncode(data),
    );
  }

  static Future<void> updateAddress(String token, int id, Map data) async {
    await http.put(
      Uri.parse("$baseUrl/addresses/$id/"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json"
      },
      body: jsonEncode(data),
    );
  }

  static Future<void> deleteAddress(String token, int id) async {
    await http.delete(
      Uri.parse("$baseUrl/addresses/$id/"),
      headers: {
        "Authorization": "Bearer $token",
      },
    );
  }
}