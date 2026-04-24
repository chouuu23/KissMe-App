import 'package:flutter/material.dart';
import 'services/home_service.dart';
import 'services/receipt_service.dart';
import 'payment_page.dart';

// ─── Design Tokens ────────────────────────────────────────────────────────────
class AppColors {
  static const background = Color(0xFFFDF5F5);
  static const surface = Color(0xFFFFFFFF);
  static const cardSurface = Color(0xFFFFF0F0);
  static const primary = Color(0xFFE8637A);
  static const primaryLight = Color(0xFFF5A3B0);
  static const primaryPale = Color(0xFFFCE8EC);
  static const accent = Color(0xFFFF8FA3);
  static const textDark = Color(0xFF2D1B1E);
  static const textMid = Color(0xFF7A5560);
  static const textLight = Color(0xFFB89AA0);
  static const gold = Color(0xFFE8B84B);
  static const green = Color(0xFF5DB996);
}

// ─── ReceiptPage ──────────────────────────────────────────────────────────────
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
  late Future<List<dynamic>> futureAddresses;

  static const double _deliveryFeeAmount = 1.5;

  @override
  void initState() {
    super.initState();
    futureCart = HomeService.getCart();
    futureProfile = HomeService.getProfile();
    futureAddresses = HomeService.getAddresses();
  }

  // ── Helpers ──────────────────────────────────────────────────────────────
  double _price(dynamic item) {
    if (item.containsKey("product_price")) {
      return double.tryParse(item["product_price"].toString()) ?? 0;
    }
    final p = item["product"];
    if (p is Map && p["price"] != null) {
      return double.tryParse(p["price"].toString()) ?? 0;
    }
    return 0;
  }

  String _name(dynamic item) {
    if (item.containsKey("product_name") && item["product_name"] != null) {
      return item["product_name"].toString();
    }
    final p = item["product"];
    if (p is Map && p["name"] != null) return p["name"].toString();
    return "Unknown Product";
  }

  String _image(dynamic item) {
    if (item.containsKey("product_image") && item["product_image"] != null) {
      return item["product_image"].toString();
    }
    final p = item["product"];
    if (p is Map && p["image"] != null) return p["image"].toString();
    return "";
  }

  int _qty(dynamic item) =>
      int.tryParse(item["quantity"]?.toString() ?? "0") ?? 0;

  String _resolveAddressFromSources(
    Map<String, dynamic>? profile,
    List<dynamic>? addresses,
  ) {
    if (addresses != null && addresses.isNotEmpty) {
      dynamic selected = addresses.first;
      for (final item in addresses) {
        if (item is Map<String, dynamic> && item["is_default"] == true) {
          selected = item;
          break;
        }
      }

      if (selected is Map<String, dynamic>) {
        final parts = [
          selected["street"]?.toString().trim() ?? "",
          selected["city"]?.toString().trim() ?? "",
          selected["state"]?.toString().trim() ?? "",
          selected["country"]?.toString().trim() ?? "",
        ].where((p) => p.isNotEmpty).toList();

        if (parts.isNotEmpty) {
          return parts.join(", ");
        }
      }
    }

    if (profile == null || profile["address"] == null) return "Address not set";
    final a = profile["address"].toString().trim();
    return a.isEmpty ? "Address not set" : a;
  }

  String _resolvePhoneFromSources(
    Map<String, dynamic>? profile,
    List<dynamic>? addresses,
  ) {
    if (addresses != null && addresses.isNotEmpty) {
      dynamic selected = addresses.first;
      for (final item in addresses) {
        if (item is Map<String, dynamic> && item["is_default"] == true) {
          selected = item;
          break;
        }
      }

      if (selected is Map<String, dynamic>) {
        final phone = selected["phone"]?.toString().trim() ?? "";
        if (phone.isNotEmpty) return phone;
      }
    }

    return profile?["phone_number"]?.toString() ?? "";
  }

  double _subtotal(List cart) =>
      cart.fold(0, (sum, item) => sum + _price(item) * _qty(item));

  // ── Main content ──────────────────────────────────────────────────────────
  Widget _buildContent(List cart, String address, String phone) {
    final subtotal = _subtotal(cart);
    final deliveryFee = cart.isEmpty ? 0.0 : _deliveryFeeAmount;
    final total = subtotal + deliveryFee;

    return Column(
      children: [
        // ── Delivery location card ───────────────────────────────────────
        Container(
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0F000000),
                blurRadius: 14,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: AppColors.primaryPale,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.location_on_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Delivery Location",
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: AppColors.textDark,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      address,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMid,
                      ),
                    ),
                    if (phone.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(
                            Icons.phone_rounded,
                            size: 12,
                            color: AppColors.textLight,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            phone,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textLight,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryPale,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  "Change",
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),

        // ── Product list ─────────────────────────────────────────────────
        Expanded(
          child: ListView.builder(
            itemCount: cart.length,
            itemBuilder: (context, index) {
              final item = cart[index];
              final name = _name(item);
              final img = _image(item);
              final qty = _qty(item);
              final price = _price(item);
              final lineTotal = price * qty;

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0A000000),
                      blurRadius: 12,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // Image
                    ClipRRect(
                      borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(18),
                      ),
                      child: Container(
                        width: 80,
                        height: 80,
                        color: AppColors.cardSurface,
                        child: img.isNotEmpty
                            ? Image.network(img, fit: BoxFit.cover)
                            : const Icon(
                                Icons.image_not_supported_rounded,
                                color: AppColors.primaryLight,
                              ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    // Name + qty
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                color: AppColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryPale,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    "Qty $qty",
                                    style: const TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  "\$${price.toStringAsFixed(2)} each",
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textLight,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Line total
                    Padding(
                      padding: const EdgeInsets.only(right: 14),
                      child: Text(
                        "\$${lineTotal.toStringAsFixed(2)}",
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 16),

        // ── Order summary card ───────────────────────────────────────────
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0F000000),
                blurRadius: 14,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              _summaryRow("Subtotal", "\$${subtotal.toStringAsFixed(2)}"),
              const SizedBox(height: 8),
              _summaryRow(
                "Delivery",
                "\$${deliveryFee.toStringAsFixed(2)}",
                valueColor: AppColors.green,
              ),
              const SizedBox(height: 10),
              Container(height: 1, color: const Color(0xFFF0E0E4)),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Total",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark,
                    ),
                  ),
                  Text(
                    "\$${total.toStringAsFixed(2)}",
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // ── Payment button ───────────────────────────────────────────────
        SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              padding: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: () async {
              final normalizedAddress = address.trim();
              if (normalizedAddress.isEmpty ||
                  normalizedAddress.toLowerCase() == "address not set") {
                _showSnack(
                  "Please set your delivery address first",
                  isError: true,
                );
                return;
              }

              final items = cart.map((item) {
                int productId;
                if (item["product"] is Map) {
                  productId = item["product"]["id"];
                } else {
                  productId = item["product"];
                }
                return {
                  "product": productId,
                  "quantity": _qty(item),
                  "price": _price(item),
                };
              }).toList();

              try {
                final receiptId = await ReceiptService.createReceipt(
                  token: widget.token,
                  subtotal: subtotal,
                  deliveryFee: deliveryFee,
                  total: total,
                  address: normalizedAddress,
                  phone: phone,
                  items: items,
                );

                if (receiptId != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          PaymentPage(token: widget.token, amount: total),
                    ),
                  );
                } else {
                  _showSnack("Failed to create receipt", isError: true);
                }
              } catch (e) {
                _showSnack("Error: $e", isError: true);
              }
            },
            child: Ink(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.accent],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x35E8637A),
                    blurRadius: 14,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: const Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.payment_rounded, color: Colors.white, size: 20),
                    SizedBox(width: 10),
                    Text(
                      "Proceed to Payment",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: 8),
      ],
    );
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: isError ? AppColors.primary : AppColors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Text(msg, style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  // ── Profile wrapper ───────────────────────────────────────────────────────
  Widget _buildWithProfile(List cart) {
    return FutureBuilder<Map<String, dynamic>>(
      future: futureProfile,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              color: AppColors.primary,
              strokeWidth: 2,
            ),
          );
        }
        if (snap.hasError) {
          return _errorState("Failed to load profile: ${snap.error}");
        }
        final profile = snap.data!;
        return FutureBuilder<List<dynamic>>(
          future: futureAddresses,
          builder: (context, addrSnap) {
            final addresses = addrSnap.data;
            final address = _resolveAddressFromSources(profile, addresses);
            final phone = _resolvePhoneFromSources(profile, addresses);
            return _buildContent(cart, address, phone);
          },
        );
      },
    );
  }

  Widget _errorState(String message) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: AppColors.primaryPale,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.error_outline_rounded,
              color: AppColors.primary,
              size: 32,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: AppColors.textMid),
          ),
        ],
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final cart = widget.selectedItems;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // ── Top bar ────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(28),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x12000000),
                    blurRadius: 16,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryPale,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 16,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Order Summary",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textDark,
                            letterSpacing: 0.3,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          "Review your items before paying",
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Receipt icon
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryPale,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.receipt_long_rounded,
                      size: 20,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),

            // ── Body ───────────────────────────────────────────────────
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: cart != null && cart.isNotEmpty
                    ? _buildWithProfile(cart)
                    : FutureBuilder<List<dynamic>>(
                        future: futureCart,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                              child: CircularProgressIndicator(
                                color: AppColors.primary,
                                strokeWidth: 2,
                              ),
                            );
                          }
                          if (snapshot.hasError) {
                            return _errorState(
                              "Failed to load cart: ${snapshot.error}",
                            );
                          }
                          final apiCart = snapshot.data ?? [];
                          if (apiCart.isEmpty) {
                            return Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 80,
                                    height: 80,
                                    decoration: const BoxDecoration(
                                      color: AppColors.primaryPale,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.shopping_bag_outlined,
                                      color: AppColors.primary,
                                      size: 36,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  const Text(
                                    "No items to show",
                                    style: TextStyle(
                                      color: AppColors.textMid,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }
                          return _buildWithProfile(apiCart);
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Summary row helper ────────────────────────────────────────────────────
  Widget _summaryRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: AppColors.textLight),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: valueColor ?? AppColors.textMid,
          ),
        ),
      ],
    );
  }
}
