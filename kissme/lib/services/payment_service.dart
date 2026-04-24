import 'dart:convert';
import 'package:http/http.dart' as http;

class PaymentService {

  static const String baseUrl = "http://127.0.0.1:8000/api";

  static Future<void> createPayment(
      String token, double total) async {

    await http.post(
      Uri.parse("$baseUrl/api/payments/"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json"
      },
      body: jsonEncode({
        "amount": total
      }),
    );
  }
}