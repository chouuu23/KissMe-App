import 'package:flutter/material.dart';
import 'Auth/login_page.dart';
import 'homescreen.dart';
import 'services/auth_service.dart';
import 'services/home_service.dart';
import 'widgets/custom_bottom_nav.dart';
import 'receipt_page.dart';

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

// ─── CartPage ─────────────────────────────────────────────────────────────────
class CartPage extends StatefulWidget {
  final String token;
  const CartPage({super.key, required this.token});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  late Future<List<dynamic>> futureCart;
  final Set<int> selectedItemIndices = {};

  void _handleBack() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => HomeScreen(token: widget.token)),
    );
  }

  @override
  void initState() {
    super.initState();
    futureCart = HomeService.getCart();
  }

  double _calculateSelectedTotal(List cartItems) {
    double total = 0;
    for (var index in selectedItemIndices) {
      if (index < 0 || index >= cartItems.length) continue;
      final item = cartItems[index];
      total +=
          (double.tryParse(item["product_price"].toString()) ?? 0) *
          (item["quantity"] as int);
    }
    return total;
  }

  Future<void> _updateItemQuantity(
    int index,
    int newQty,
    List cartItems,
  ) async {
    final item = cartItems[index];
    final cartId = item["id"];

    try {
      if (newQty <= 0) {
        await HomeService.removeCart(cartId);
        setState(() {
          cartItems.removeAt(index);
          final updated = selectedItemIndices
              .where((i) => i != index)
              .map((i) => i > index ? i - 1 : i)
              .toSet();
          selectedItemIndices
            ..clear()
            ..addAll(updated);
        });
      } else {
        await HomeService.updateCart(cartId, newQty);
        setState(() => cartItems[index]["quantity"] = newQty);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          content: Text(
            "Failed to update: $e",
            style: const TextStyle(color: Colors.white),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: CustomBottomNav(
        token: widget.token,
        initialIndex: 2,
      ),
      body: SafeArea(
        child: FutureBuilder<List<dynamic>>(
          future: futureCart,
          builder: (context, snapshot) {
            // ── Loading ──────────────────────────────────────────────────
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(
                  color: AppColors.primary,
                  strokeWidth: 2,
                ),
              );
            }

            // ── Error ────────────────────────────────────────────────────
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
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
                          Icons.wifi_off_rounded,
                          color: AppColors.primary,
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        "Couldn't load your cart",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        snapshot.error.toString(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textLight,
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () async {
                            await AuthService.logout();
                            if (!mounted) return;
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const LoginScreen(),
                              ),
                              (r) => false,
                            );
                          },
                          child: const Text(
                            "Login again",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            // ── Empty ────────────────────────────────────────────────────
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryPale,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.shopping_bag_outlined,
                        color: AppColors.primary,
                        size: 46,
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      "Your cart is empty",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "Add some beautiful jewellery 💕",
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textLight,
                      ),
                    ),
                    const SizedBox(height: 28),
                    GestureDetector(
                      onTap: _handleBack,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 28,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.primary, AppColors.accent],
                          ),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x30E8637A),
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Text(
                          "Start Shopping",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }

            // ── Data ─────────────────────────────────────────────────────
            final cartItems = snapshot.data!;
            if (selectedItemIndices.isEmpty) {
              selectedItemIndices.addAll(
                List.generate(cartItems.length, (i) => i),
              );
            }

            final selectedTotal = _calculateSelectedTotal(cartItems);
            final allSelected = selectedItemIndices.length == cartItems.length;
            final deliveryFee = selectedItemIndices.isEmpty ? 0.0 : 1.5;
            final totalAmount = selectedTotal + deliveryFee;

            return Column(
              children: [
                // ── Top bar ──────────────────────────────────────────────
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
                        onTap: _handleBack,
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
                              "My Cart",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textDark,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Item count badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryPale,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          "${cartItems.length} items",
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // ── Select all row ───────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            if (allSelected) {
                              selectedItemIndices.clear();
                            } else {
                              selectedItemIndices.addAll(
                                List.generate(cartItems.length, (i) => i),
                              );
                            }
                          });
                        },
                        child: Row(
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                color: allSelected
                                    ? AppColors.primary
                                    : Colors.transparent,
                                border: Border.all(
                                  color: allSelected
                                      ? AppColors.primary
                                      : AppColors.primaryLight,
                                  width: 2,
                                ),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: allSelected
                                  ? const Icon(
                                      Icons.check_rounded,
                                      color: Colors.white,
                                      size: 14,
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 10),
                            const Text(
                              "Select All",
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textMid,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Text(
                        "${selectedItemIndices.length} of ${cartItems.length} selected",
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textLight,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // ── Cart list ────────────────────────────────────────────
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: cartItems.length,
                    itemBuilder: (context, index) {
                      return _CartItemCard(
                        item: cartItems[index],
                        isSelected: selectedItemIndices.contains(index),
                        onSelectedChanged: (isSelected) {
                          setState(() {
                            if (isSelected) {
                              selectedItemIndices.add(index);
                            } else {
                              selectedItemIndices.remove(index);
                            }
                          });
                        },
                        onQuantityChanged: (newQty) {
                          _updateItemQuantity(index, newQty, cartItems);
                        },
                      );
                    },
                  ),
                ),

                // ── Order summary + button ───────────────────────────────
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(28),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x0F000000),
                        blurRadius: 20,
                        offset: Offset(0, -4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Summary rows
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Subtotal",
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textLight,
                            ),
                          ),
                          Text(
                            "\$${selectedTotal.toStringAsFixed(2)}",
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textMid,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Delivery",
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textLight,
                            ),
                          ),
                          Text(
                            "\$${deliveryFee.toStringAsFixed(2)}",
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.green,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // Divider
                      Container(height: 1, color: const Color(0xFFF0E0E4)),

                      const SizedBox(height: 12),

                      // Total
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Total",
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textDark,
                            ),
                          ),
                          Text(
                            "\$${totalAmount.toStringAsFixed(2)}",
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Order button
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
                          onPressed: selectedItemIndices.isEmpty
                              ? null
                              : () {
                                  final selectedItems = selectedItemIndices
                                      .map((i) => cartItems[i])
                                      .toList();
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ReceiptPage(
                                        token: widget.token,
                                        selectedItems: selectedItems,
                                      ),
                                    ),
                                  );
                                },
                          child: Ink(
                            decoration: BoxDecoration(
                              gradient: selectedItemIndices.isEmpty
                                  ? const LinearGradient(
                                      colors: [
                                        Color(0xFFCCCCCC),
                                        Color(0xFFBBBBBB),
                                      ],
                                    )
                                  : const LinearGradient(
                                      colors: [
                                        AppColors.primary,
                                        AppColors.accent,
                                      ],
                                    ),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: selectedItemIndices.isEmpty
                                  ? []
                                  : const [
                                      BoxShadow(
                                        color: Color(0x35E8637A),
                                        blurRadius: 14,
                                        offset: Offset(0, 5),
                                      ),
                                    ],
                            ),
                            child: Center(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.local_mall_rounded,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    selectedItemIndices.isEmpty
                                        ? "Select items to order"
                                        : "Order (${selectedItemIndices.length})",
                                    style: const TextStyle(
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
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// ─── Cart item card ───────────────────────────────────────────────────────────
class _CartItemCard extends StatefulWidget {
  final dynamic item;
  final bool isSelected;
  final ValueChanged<bool> onSelectedChanged;
  final Function(int) onQuantityChanged;

  const _CartItemCard({
    required this.item,
    required this.isSelected,
    required this.onSelectedChanged,
    required this.onQuantityChanged,
  });

  @override
  State<_CartItemCard> createState() => _CartItemCardState();
}

class _CartItemCardState extends State<_CartItemCard> {
  late int qty;

  @override
  void initState() {
    super.initState();
    qty = widget.item["quantity"];
  }

  @override
  Widget build(BuildContext context) {
    final double price =
        double.tryParse(widget.item["product_price"].toString()) ?? 0;
    final double subtotal = price * qty;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: widget.isSelected
              ? AppColors.primaryLight
              : Colors.transparent,
          width: 1.5,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // ── Checkbox ───────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.only(left: 14),
            child: GestureDetector(
              onTap: () => widget.onSelectedChanged(!widget.isSelected),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: widget.isSelected
                      ? AppColors.primary
                      : Colors.transparent,
                  border: Border.all(
                    color: widget.isSelected
                        ? AppColors.primary
                        : AppColors.primaryLight,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: widget.isSelected
                    ? const Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                        size: 14,
                      )
                    : null,
              ),
            ),
          ),

          const SizedBox(width: 12),

          // ── Product image ──────────────────────────────────────────────
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: 72,
              height: 72,
              color: AppColors.cardSurface,
              child: Image.network(
                widget.item["product_image"],
                fit: BoxFit.cover,
              ),
            ),
          ),

          const SizedBox(width: 12),

          // ── Info ───────────────────────────────────────────────────────
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.item["product_name"],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "\$${widget.item["product_price"]}",
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Subtotal
                  Text(
                    "Subtotal: \$${subtotal.toStringAsFixed(2)}",
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textLight,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Qty stepper ────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Column(
              children: [
                // Plus
                GestureDetector(
                  onTap: () {
                    setState(() => qty++);
                    widget.onQuantityChanged(qty);
                  },
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: AppColors.primaryPale,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.add_rounded,
                      size: 16,
                      color: AppColors.primary,
                    ),
                  ),
                ),

                const SizedBox(height: 6),

                // Count
                Text(
                  "$qty",
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),

                const SizedBox(height: 6),

                // Minus / delete
                GestureDetector(
                  onTap: () {
                    if (qty > 0) {
                      setState(() => qty--);
                      widget.onQuantityChanged(qty);
                    }
                  },
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: qty <= 1
                          ? const Color(0xFFFCE8EC)
                          : AppColors.primaryPale,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      qty <= 1
                          ? Icons.delete_outline_rounded
                          : Icons.remove_rounded,
                      size: 16,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
