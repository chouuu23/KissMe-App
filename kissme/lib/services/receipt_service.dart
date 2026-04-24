import 'dart:convert';
import 'package:http/http.dart' as http;

class ReceiptService {

  static Future<int?> createReceipt({
    required String token,
    required double subtotal,
    required double deliveryFee,
    required double total,
    required String address,
    required String phone,
    required List items,
  }) async {

    final url = Uri.parse("http://127.0.0.1:8000/api/receipts/create/");

    final response = await http.post(
      url,
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json"
      },
      body: jsonEncode({
        "subtotal": subtotal,
        "delivery_fee": deliveryFee,
        "total": total,
        "address": address,
        "phone": phone,
        "items": items
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return data["receipt_id"];
    }

    print("Receipt API error: ${response.body}");
    return null;
  }
}