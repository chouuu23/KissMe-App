import 'dart:convert';
import 'package:http/http.dart' as http;

class CartService {

  static const String baseUrl = "http://127.0.0.1:8000/api";

  static Future<List<dynamic>> getCart(String token) async {

    final res = await http.get(
      Uri.parse("$baseUrl/cart/"),
      headers: {
        "Authorization": "Bearer $token",
      },
    );

    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    } else {
      throw Exception("Failed to load cart");
    }
  }

  static Future<void> updateQty(
      String token, int id, int qty) async {

    await http.patch(
      Uri.parse("$baseUrl/cart/$id/"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json"
      },
      body: jsonEncode({
        "quantity": qty
      }),
    );
  }

}