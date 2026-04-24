import 'package:flutter/material.dart';
import 'services/home_service.dart';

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

// ─── ProductDetailPage ────────────────────────────────────────────────────────
class ProductDetailPage extends StatefulWidget {
  final int productId;
  const ProductDetailPage({super.key, required this.productId});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  late Future<Map<String, dynamic>> futureProduct;

  int selectedImageIndex = 0;
  int quantity = 1;
  bool isAdding = false;
  bool isWishlisted = false;
  bool isWishlistLoading = false;
  int? favoriteId;

  @override
  void initState() {
    super.initState();
    futureProduct = HomeService.getProductDetail(widget.productId);
    _loadFavoriteState();
  }

  Future<void> _loadFavoriteState() async {
    try {
      final favorites = await HomeService.getFavorites();
      int? matchedFavoriteId;

      for (final item in favorites) {
        final productId = item["product"];
        if (productId == widget.productId) {
          matchedFavoriteId = item["id"] as int?;
          break;
        }
      }

      if (!mounted) return;

      setState(() {
        favoriteId = matchedFavoriteId;
        isWishlisted = matchedFavoriteId != null;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        favoriteId = null;
        isWishlisted = false;
      });
    }
  }

  Future<void> _toggleFavorite(int productId) async {
    if (isWishlistLoading) return;

    setState(() => isWishlistLoading = true);

    try {
      if (isWishlisted) {
        int? currentFavoriteId = favoriteId;

        if (currentFavoriteId == null) {
          final favorites = await HomeService.getFavorites();
          for (final item in favorites) {
            if (item["product"] == productId) {
              currentFavoriteId = item["id"] as int?;
              break;
            }
          }
        }

        if (currentFavoriteId != null) {
          await HomeService.removeFavorite(currentFavoriteId);
        }

        if (!mounted) return;

        setState(() {
          favoriteId = null;
          isWishlisted = false;
        });

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Removed from favorite")));
      } else {
        final favorite = await HomeService.addFavorite(productId);
        final createdId = favorite["id"] as int?;

        if (!mounted) return;

        setState(() {
          favoriteId = createdId;
          isWishlisted = true;
        });

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Added to favorite")));
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (!mounted) return;
      setState(() => isWishlistLoading = false);
    }
  }

  // ── Add to cart ─────────────────────────────────────────────────────────────
  Future<void> _addToCart(int productId) async {
    if (isAdding) return;
    setState(() => isAdding = true);

    try {
      await HomeService.addToCart(productId, quantity);
      if (!mounted) return;
      _showResultSheet(success: true);
    } catch (e) {
      if (!mounted) return;
      _showResultSheet(success: false, message: e.toString());
    }

    setState(() => isAdding = false);
  }

  void _showResultSheet({required bool success, String? message}) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        padding: const EdgeInsets.all(28),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: success
                    ? const Color(0xFFE8F8F2)
                    : AppColors.primaryPale,
                shape: BoxShape.circle,
              ),
              child: Icon(
                success ? Icons.check_rounded : Icons.error_outline_rounded,
                color: success ? AppColors.green : AppColors.primary,
                size: 28,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              success ? "Added to Cart!" : "Something went wrong",
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              success
                  ? "Your item has been added successfully 🛍️"
                  : (message ?? "Please try again"),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppColors.textLight),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: success
                      ? AppColors.primary
                      : AppColors.textMid,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  "OK",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  // ── Rating stars ─────────────────────────────────────────────────────────────
  List<Widget> _buildStars(double rating) {
    final int full = rating.floor();
    final bool half = (rating - full) >= 0.5;
    final List<Widget> stars = [];

    for (int i = 0; i < full; i++) {
      stars.add(
        const Icon(Icons.star_rounded, color: AppColors.gold, size: 18),
      );
    }
    if (half) {
      stars.add(
        const Icon(Icons.star_half_rounded, color: AppColors.gold, size: 18),
      );
    }
    while (stars.length < 5) {
      stars.add(
        const Icon(Icons.star_outline_rounded, color: AppColors.gold, size: 18),
      );
    }
    return stars;
  }

  // ── Build ────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: FutureBuilder<Map<String, dynamic>>(
          future: futureProduct,
          builder: (context, snapshot) {
            // Loading
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(
                  color: AppColors.primary,
                  strokeWidth: 2,
                ),
              );
            }

            // Error
            if (!snapshot.hasData) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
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
                        size: 34,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      "Failed to load product",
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

            final product = snapshot.data!;
            final double rating =
                double.tryParse(product["rating"]?.toString() ?? "0") ?? 0;

            List images = product["images"] ?? [];
            if (images.isEmpty && product["image"] != null) {
              images = [
                {
                  "image": product["image"],
                  "price": product["price"],
                  "description": product["description"],
                },
              ];
            }

            final selectedVariant = images.isNotEmpty
                ? images[selectedImageIndex]
                : {};
            final imageUrl = selectedVariant["image"] ?? "";

            return Column(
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
                      // Back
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
                        child: Text(
                          "Product Details",
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textDark,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),

                      // Wishlist
                      GestureDetector(
                        onTap: () => _toggleFavorite(product["id"]),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            color: AppColors.primaryPale,
                            shape: BoxShape.circle,
                          ),
                          child: isWishlistLoading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      color: AppColors.primary,
                                      strokeWidth: 2,
                                    ),
                                  ),
                                )
                              : Icon(
                                  isWishlisted
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  size: 20,
                                  color: AppColors.primary,
                                ),
                        ),
                      ),

                      const SizedBox(width: 8),

                      // Cart
                      GestureDetector(
                        onTap: () => _addToCart(product["id"]),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            color: AppColors.primaryPale,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.shopping_bag_outlined,
                            size: 20,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Scrollable body ────────────────────────────────────────
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),

                        // ── Main image ───────────────────────────────────
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Container(
                            height: 280,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: AppColors.cardSurface,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x0F000000),
                                  blurRadius: 16,
                                  offset: Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Stack(
                              children: [
                                // Image
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(24),
                                  child: Center(
                                    child: imageUrl.isNotEmpty
                                        ? Image.network(
                                            imageUrl,
                                            fit: BoxFit.contain,
                                            height: 280,
                                            width: double.infinity,
                                          )
                                        : const Icon(
                                            Icons.image_not_supported_rounded,
                                            size: 64,
                                            color: AppColors.primaryLight,
                                          ),
                                  ),
                                ),
                                // Discount badge
                                Positioned(
                                  top: 14,
                                  left: 14,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          AppColors.primary,
                                          AppColors.accent,
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // ── Thumbnails ───────────────────────────────────
                        if (images.length > 1)
                          SizedBox(
                            height: 76,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              itemCount: images.length,
                              itemBuilder: (_, index) {
                                final isSelected = selectedImageIndex == index;
                                return GestureDetector(
                                  onTap: () => setState(
                                    () => selectedImageIndex = index,
                                  ),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    margin: const EdgeInsets.only(right: 10),
                                    padding: const EdgeInsets.all(3),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(14),
                                      gradient: isSelected
                                          ? const LinearGradient(
                                              colors: [
                                                AppColors.primary,
                                                AppColors.accent,
                                              ],
                                            )
                                          : null,
                                      border: isSelected
                                          ? null
                                          : Border.all(
                                              color: AppColors.primaryLight,
                                              width: 1.5,
                                            ),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(11),
                                      child: Image.network(
                                        images[index]["image"],
                                        width: 62,
                                        height: 62,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),

                        const SizedBox(height: 20),

                        // ── Detail card ──────────────────────────────────
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                          decoration: const BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(30),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Color(0x0A000000),
                                blurRadius: 20,
                                offset: Offset(0, -4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // ── Name + rating ──────────────────────────
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Text(
                                      product["name"] ?? "Product",
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textDark,
                                        letterSpacing: 0.2,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  // Rating pill
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFF8E7),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.star_rounded,
                                          color: AppColors.gold,
                                          size: 15,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          rating.toStringAsFixed(1),
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF8A6D00),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 10),

                              // Full stars
                              Row(children: _buildStars(rating)),

                              const SizedBox(height: 16),

                              // ── Price row ──────────────────────────────
                              Row(
                                children: [
                                  Text(
                                    "\$${selectedVariant["price"] ?? product["price"]}",
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryPale,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 20),

                              // ── Divider ────────────────────────────────
                              Container(
                                height: 1,
                                color: const Color(0xFFF0E0E4),
                              ),

                              const SizedBox(height: 20),

                              // ── Description label ──────────────────────
                              const Text(
                                "Description",
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textDark,
                                ),
                              ),

                              const SizedBox(height: 8),

                              Text(
                                selectedVariant["description"] ??
                                    product["description"] ??
                                    "No description available.",
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textMid,
                                  height: 1.6,
                                ),
                              ),

                              const SizedBox(height: 24),

                              // ── Quantity ───────────────────────────────
                              Row(
                                children: [
                                  const Expanded(
                                    child: Text(
                                      "Quantity",
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textDark,
                                      ),
                                    ),
                                  ),
                                  // Stepper
                                  Container(
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryPale,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Row(
                                      children: [
                                        // Minus
                                        GestureDetector(
                                          onTap: () {
                                            if (quantity > 1) {
                                              setState(() => quantity--);
                                            }
                                          },
                                          child: Container(
                                            width: 36,
                                            height: 36,
                                            decoration: BoxDecoration(
                                              color: quantity > 1
                                                  ? AppColors.primary
                                                  : AppColors.primaryLight,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: const Icon(
                                              Icons.remove_rounded,
                                              color: Colors.white,
                                              size: 18,
                                            ),
                                          ),
                                        ),
                                        // Count
                                        SizedBox(
                                          width: 44,
                                          child: Center(
                                            child: Text(
                                              "$quantity",
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w800,
                                                color: AppColors.textDark,
                                              ),
                                            ),
                                          ),
                                        ),
                                        // Plus
                                        GestureDetector(
                                          onTap: () =>
                                              setState(() => quantity++),
                                          child: Container(
                                            width: 36,
                                            height: 36,
                                            decoration: BoxDecoration(
                                              color: AppColors.primary,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: const Icon(
                                              Icons.add_rounded,
                                              color: Colors.white,
                                              size: 18,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 28),

                              // ── Add to cart button ─────────────────────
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
                                  onPressed: isAdding
                                      ? null
                                      : () => _addToCart(product["id"]),
                                  child: Ink(
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          AppColors.primary,
                                          AppColors.accent,
                                        ],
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
                                    child: Center(
                                      child: isAdding
                                          ? const SizedBox(
                                              width: 22,
                                              height: 22,
                                              child: CircularProgressIndicator(
                                                color: Colors.white,
                                                strokeWidth: 2.5,
                                              ),
                                            )
                                          : Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: const [
                                                Icon(
                                                  Icons.shopping_bag_rounded,
                                                  color: Colors.white,
                                                  size: 20,
                                                ),
                                                SizedBox(width: 10),
                                                Text(
                                                  "Add to Cart",
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w800,
                                                    letterSpacing: 0.5,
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
                    ),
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
