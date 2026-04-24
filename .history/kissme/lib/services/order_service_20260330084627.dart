import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class OrderService {
  static Future<List<dynamic>> getOrders(String token) async {
    final url = Uri.parse("http://127.0.0.1:8000/api/receipts/");

    var response = await http.get(
      url,
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
    );

    if (response.statusCode == 401) {
      final refreshedToken = await AuthService.refreshAccessToken();
      response = await http.get(
        url,
        headers: {
          "Authorization": "Bearer $refreshedToken",
          "Content-Type": "application/json",
        },
      );
    }

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception("Failed to load orders");
  }
}
