import 'package:flutter/material.dart';
import 'Auth/login_page.dart';
import 'services/auth_service.dart';
import 'services/home_service.dart';
import 'widgets/custom_bottom_nav.dart';
import 'receipt_page.dart';

class CartPage extends StatefulWidget {
  final String token;

  const CartPage({super.key, required this.token});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  late Future<List<dynamic>> futureCart;
  final Set<int> selectedItemIndices = {}; // selected items in cart display

  @override
  void initState() {
    super.initState();
    futureCart = HomeService.getCart();
  }

  double calculateTotal(List cartItems) {
    double total = 0;

    for (var item in cartItems) {
      double price = double.tryParse(item["product_price"].toString()) ?? 0;
      int qty = item["quantity"];
      total += price * qty;
    }

    return total;
  }

  double calculateSelectedTotal(List cartItems) {
    double total = 0;

    for (var index in selectedItemIndices) {
      if (index < 0 || index >= cartItems.length) continue;
      final item = cartItems[index];
      double price = double.tryParse(item["product_price"].toString()) ?? 0;
      int qty = item["quantity"];
      total += price * qty;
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

        setState(() {
          cartItems[index]["quantity"] = newQty;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to update cart: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffEAD8D8),
      bottomNavigationBar: CustomBottomNav(
        token: widget.token,
        initialIndex: 2,
      ),

      body: SafeArea(
        child: FutureBuilder<List<dynamic>>(
          future: futureCart,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              final errorText = snapshot.error.toString();
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "Failed to load cart: $errorText",
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () async {
                          await AuthService.logout();
                          if (!mounted) return;
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LoginScreen(),
                            ),
                            (route) => false,
                          );
                        },
                        child: const Text("Login again"),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text("Cart is empty"));
            }

            final cartItems = snapshot.data!;
            if (selectedItemIndices.isEmpty) {
              selectedItemIndices.addAll(
                List.generate(cartItems.length, (i) => i),
              );
            }

            final total = calculateTotal(cartItems);
            final selectedTotal = calculateSelectedTotal(cartItems);

            return Column(
              children: [
                const SizedBox(height: 10),

                //////////////////////////////////////////////////////
                /// HEADER
                //////////////////////////////////////////////////////
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back),
                        onPressed: () => Navigator.pop(context),
                      ),

                      const Expanded(
                        child: Center(
                          child: Text(
                            "Your Cart",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 40),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                //////////////////////////////////////////////////////
                /// CART LIST
                //////////////////////////////////////////////////////
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: cartItems.length,
                    itemBuilder: (context, index) {
                      final item = cartItems[index];
                      final product = item["product"];
                      int quantity = item["quantity"];

                      return CartItemCard(
                        item: item,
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

                //////////////////////////////////////////////////////
                /// TOTAL + ORDER BUTTON
                //////////////////////////////////////////////////////
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(color: Color(0xffEAD8D8)),

                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Selected Total",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          Text(
                            "\$${selectedTotal.toStringAsFixed(2)}",
                            style: const TextStyle(
                              fontSize: 20,
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      SizedBox(
                        width: double.infinity,
                        height: 50,

                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: selectedItemIndices.isEmpty
                                ? Colors.grey
                                : Colors.redAccent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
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

                          child: Text(
                            "Order (${selectedItemIndices.length})",
                            style: const TextStyle(fontSize: 16),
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

////////////////////////////////////////////////////////////
/// CART ITEM CARD
////////////////////////////////////////////////////////////

class CartItemCard extends StatefulWidget {
  final dynamic item;
  final bool isSelected;
  final ValueChanged<bool> onSelectedChanged;
  final Function(int) onQuantityChanged;

  const CartItemCard({
    super.key,
    required this.item,
    required this.isSelected,
    required this.onSelectedChanged,
    required this.onQuantityChanged,
  });

  @override
  State<CartItemCard> createState() => _CartItemCardState();
}

class _CartItemCardState extends State<CartItemCard> {
  late int qty;

  @override
  void initState() {
    super.initState();
    qty = widget.item["quantity"];
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xffF2EAEA),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          /// SELECT
          Checkbox(
            value: widget.isSelected,
            activeColor: Colors.redAccent,
            onChanged: (value) {
              if (value != null) {
                widget.onSelectedChanged(value);
              }
            },
          ),

          /// IMAGE
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.network(
              widget.item["product_image"],
              width: 70,
              height: 70,
              fit: BoxFit.cover,
            ),
          ),

          const SizedBox(width: 12),

          /// PRODUCT INFO
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.item["product_name"],
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  "\$${widget.item["product_price"]}",
                  style: const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          /// QUANTITY
          Row(
            children: [
              GestureDetector(
                onTap: () {
                  if (qty > 0) {
                    setState(() {
                      qty--;
                    });
                    widget.onQuantityChanged(qty);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: Colors.grey,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.remove, size: 16),
                ),
              ),

              const SizedBox(width: 8),

              Text(qty.toString(), style: const TextStyle(fontSize: 16)),

              const SizedBox(width: 8),

              GestureDetector(
                onTap: () {
                  setState(() {
                    qty++;
                  });
                  widget.onQuantityChanged(qty);
                },
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: Colors.redAccent,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.add, size: 16),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
