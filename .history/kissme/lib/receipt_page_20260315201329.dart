import 'package:flutter/material.dart';
import '../services/cart_service.dart';
import '../services/profile_service.dart';
import '../services/receipt_service.dart';
import 'payment_page.dart';

class ReceiptPage extends StatefulWidget {
  final String token;
  final List<dynamic>? selectedItems;

  const ReceiptPage({super.key, required this.token, this.selectedItems});

  @override
  State<ReceiptPage> createState() => _ReceiptPageState();
}

class _ReceiptPageState extends State<ReceiptPage> {
  late Future<List<dynamic>> futureCart;
  late Future<Map<String, dynamic>> futureProfile;

  double deliveryFee = 1.50;

  @override
  void initState() {
    super.initState();
    futureCart = CartService.getCart(widget.token);
    futureProfile = ProfileService.getProfile(widget.token);
  }

  /// ---------------- GET PRODUCT PRICE ----------------
  double getPrice(dynamic item) {
    final productValue = item["product"];

    if (item.containsKey("product_price")) {
      return double.tryParse(item["product_price"].toString()) ?? 0;
    }

    if (productValue is Map && productValue["price"] != null) {
      return double.tryParse(productValue["price"].toString()) ?? 0;
    }

    return 0;
  }

  /// ---------------- GET PRODUCT NAME ----------------
  String getName(dynamic item) {
    final productValue = item["product"];

    if (item.containsKey("product_name") && item["product_name"] != null) {
      return item["product_name"].toString();
    }

    if (productValue is Map && productValue["name"] != null) {
      return productValue["name"].toString();
    }

    return "Unknown Product";
  }

  /// ---------------- GET PRODUCT IMAGE ----------------
  String getImageUrl(dynamic item) {
    final productValue = item["product"];

    if (item.containsKey("product_image") && item["product_image"] != null) {
      return item["product_image"].toString();
    }

    if (productValue is Map && productValue["image"] != null) {
      return productValue["image"].toString();
    }

    return "";
  }

  /// ---------------- GET QUANTITY ----------------
  int getQuantity(dynamic item) {
    if (item.containsKey("quantity")) {
      return int.tryParse(item["quantity"].toString()) ?? 0;
    }
    return 0;
  }

  /// ---------------- RESOLVE ADDRESS ----------------
  String resolveAddress(Map<String, dynamic>? profile) {
    if (profile == null || profile["address"] == null) {
      return "Address not set";
    }

    final address = profile["address"].toString().trim();
    return address.isEmpty ? "Address not set" : address;
  }

  /// ---------------- CALCULATE SUBTOTAL ----------------
  double calculateSubtotal(List cart) {
    double subtotal = 0;

    for (var item in cart) {
      final qty = getQuantity(item);
      final price = getPrice(item);
      subtotal += price * qty;
    }

    return subtotal;
  }

  /// ---------------- CART UI ----------------
  Widget buildCartContent(List cart, String address, String phone) {
    final subtotal = calculateSubtotal(cart);
    final total = subtotal + deliveryFee;

    return Column(
      children: [
        /// DELIVERY LOCATION
        Container(
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.only(bottom: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              const Icon(Icons.location_on, color: Colors.red),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Delivery Location",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(address),
                  ],
                ),
              ),
            ],
          ),
        ),

        /// PRODUCT LIST
        Expanded(
          child: ListView.builder(
            itemCount: cart.length,
            itemBuilder: (context, index) {
              final item = cart[index];
              final name = getName(item);
              final img = getImageUrl(item);
              final qty = getQuantity(item);
              final price = getPrice(item);

              return Container(
                margin: const EdgeInsets.only(bottom: 15),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 6,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    /// IMAGE
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: img.isNotEmpty
                          ? Image.network(
                              img,
                              width: 65,
                              height: 65,
                              fit: BoxFit.cover,
                            )
                          : Container(
                              width: 65,
                              height: 65,
                              color: Colors.grey.shade200,
                              child: const Icon(Icons.image),
                            ),
                    ),

                    const SizedBox(width: 15),

                    /// NAME + QTY
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),

                          const SizedBox(height: 6),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              "Qty $qty",
                              style: const TextStyle(
                                color: Colors.red,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    /// PRICE
                    Text(
                      "\$${price.toStringAsFixed(2)}",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),

        /// ORDER SUMMARY
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              row("Subtotal", subtotal),
              const SizedBox(height: 8),
              row("Delivery Fee", deliveryFee),
              const Divider(height: 20),
              row("Total", total, isTotal: true),
            ],
          ),
        ),

        const SizedBox(height: 20),

        /// PAYMENT BUTTON
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            onPressed: () async {
              print("BUTTON CLICKED");

              final subtotal = calculateSubtotal(cart);
              final total = subtotal + deliveryFee;

              print("Subtotal: $subtotal");
              print("Total: $total");

              List items = cart.map((item) {
                int productId;

                if (item["product"] is Map) {
                  productId = item["product"]["id"];
                } else {
                  productId = item["product"];
                }

                return {
                  "product": productId,
                  "quantity": getQuantity(item),
                  "price": getPrice(item),
                };
              }).toList();

              print("Items: $items");

              try {
                final receiptId = await ReceiptService.createReceipt(
                  token: widget.token,
                  subtotal: subtotal,
                  deliveryFee: deliveryFee,
                  total: total,
                  address: address,
                  phone: phone,
                  items: items,
                );

                print("Receipt ID: $receiptId");

                if (receiptId != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          PaymentPage(token: widget.token, amount: total),
                    ),
                  );
                } else {
                  print("Receipt creation failed");

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Failed to create receipt")),
                  );
                }
              } catch (e) {
                print("ERROR: $e");

                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text("Error: $e")));
              }
            },
            child: const Text(
              "Proceed to Payment",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// ---------------- PROFILE WRAPPER ----------------
  Widget buildReceiptWithProfile(List cart) {
    return FutureBuilder<Map<String, dynamic>>(
      future: futureProfile,
      builder: (context, profileSnap) {
        if (profileSnap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (profileSnap.hasError) {
          return Center(
            child: Text(
              "Failed to load profile: ${profileSnap.error}",
              style: const TextStyle(color: Colors.red),
            ),
          );
        }

        final profile = profileSnap.data!;
        final address = resolveAddress(profile);
        final phone = profile["phone_number"] ?? "";

        return buildCartContent(cart, address, phone);
      },
    );
  }

  /// ---------------- MAIN BUILD ----------------
  @override
  Widget build(BuildContext context) {
    final cart = widget.selectedItems;

    return Scaffold(
      backgroundColor: const Color(0xffd8c9c7),
      appBar: AppBar(
        backgroundColor: const Color(0xffd8c9c7),
        elevation: 0,
        centerTitle: true,
        title: const Text("Receipt", style: TextStyle(color: Colors.black)),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: cart != null && cart.isNotEmpty
            ? buildReceiptWithProfile(cart)
            : FutureBuilder<List<dynamic>>(
                future: futureCart,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        "Failed to load cart: ${snapshot.error}",
                        style: const TextStyle(color: Colors.red),
                      ),
                    );
                  }

                  final apiCart = snapshot.data ?? [];

                  if (apiCart.isEmpty) {
                    return const Center(child: Text("No items to show"));
                  }

                  return buildReceiptWithProfile(apiCart);
                },
              ),
      ),
    );
  }

  /// ---------------- ROW WIDGET ----------------
  Widget row(String title, double value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            fontSize: isTotal ? 16 : 14,
          ),
        ),

        Text(
          "\$${value.toStringAsFixed(2)}",
          style: const TextStyle(
            color: Colors.red,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
