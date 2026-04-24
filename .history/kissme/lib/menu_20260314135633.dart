import 'package:flutter/material.dart';
import 'services/home_service.dart';
import 'product_detail_page.dart';
import 'widgets/custom_bottom_nav.dart';

class MenuPage extends StatefulWidget {
  final String token;
  final int? categoryId;

  const MenuPage({super.key, required this.token, this.categoryId});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  late Future<List<dynamic>> futureProducts;
  late Future<List<dynamic>> futureCategories;

  int? selectedCategoryId;

  @override
  void initState() {
    super.initState();

    selectedCategoryId = widget.categoryId;

    futureProducts = HomeService.getProducts(categoryId: selectedCategoryId);

    futureCategories = HomeService.getCategories();
  }

  void filterByCategory(int? id) {
    setState(() {
      selectedCategoryId = id;
      futureProducts = HomeService.getProducts(categoryId: id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffEAD8D8),
      bottomNavigationBar: CustomBottomNav(token: widget.token),

      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 10),

            /// HEADER
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Expanded(
                    child: Center(
                      child: Text(
                        "Menu List",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const Icon(Icons.favorite_border, size: 26),
                ],
              ),
            ),

            const SizedBox(height: 10),

            /// CATEGORY TITLE
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Category",
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                ),
              ),
            ),

            const SizedBox(height: 10),

            /// CATEGORY LIST
            FutureBuilder<List<dynamic>>(
              future: futureCategories,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const SizedBox(
                    height: 90,
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                final categories = snapshot.data!;

                return SizedBox(
                  height: 95,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      /// ALL CATEGORY
                      CategoryCircle(
                        label: "All",
                        image: "assets/images/bracelet.jpg",
                        selected: selectedCategoryId == null,
                        onTap: () => filterByCategory(null),
                      ),

                      ...categories.map((cat) {
                        return CategoryCircle(
                          label: cat["categoryName"],
                          image: cat["image"] ?? "",
                          selected: selectedCategoryId == cat["categoryId"],
                          onTap: () => filterByCategory(cat["categoryId"]),
                        );
                      }).toList(),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 10),

            /// PRODUCT LIST
            Expanded(
              child: FutureBuilder<List<dynamic>>(
                future: futureProducts,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(child: Text("No Products Found"));
                  }

                  final products = snapshot.data!;

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      return ProductMenuCard(product: products[index]);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

////////////////////////////////////////////////////////////
/// CATEGORY CIRCLE
////////////////////////////////////////////////////////////

class CategoryCircle extends StatelessWidget {
  final String label;
  final String image;
  final bool selected;
  final VoidCallback onTap;

  const CategoryCircle({
    super.key,
    required this.label,
    required this.image,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    ImageProvider img;

    if (image.startsWith("http")) {
      img = NetworkImage(image);
    } else {
      img = AssetImage(image.isEmpty ? "assets/images/bracelet.jpg" : image);
    }

    return Padding(
      padding: const EdgeInsets.only(right: 14),
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.redAccent, width: 2),
              ),

              child: CircleAvatar(
                radius: 26,
                backgroundColor: selected ? Colors.pink.shade200 : Colors.white,
                backgroundImage: img,
              ),
            ),

            const SizedBox(height: 6),

            Text(label, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

////////////////////////////////////////////////////////////
/// PRODUCT CARD
////////////////////////////////////////////////////////////

class ProductMenuCard extends StatelessWidget {
  final dynamic product;

  const ProductMenuCard({super.key, required this.product});

  void openDetail(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailPage(productId: product["id"]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => openDetail(context),

      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(12),

        decoration: BoxDecoration(
          color: const Color(0xffF2EAEA),
          borderRadius: BorderRadius.circular(20),
        ),

        child: Row(
          children: [
            /// IMAGE
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                product["image"],
                height: 80,
                width: 80,
                fit: BoxFit.cover,
              ),
            ),

            const SizedBox(width: 12),

            /// DETAILS
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// NAME BADGE
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),

                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(20),
                    ),

                    child: Text(
                      product["name"],
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),

                  const SizedBox(height: 6),

                  /// PRICE
                  Text(
                    "Price: \$${product["price"]}",
                    style: const TextStyle(color: Colors.red),
                  ),

                  const SizedBox(height: 4),

                  /// RATING
                  Row(
                    children: const [
                      Text("Rating: "),
                      Icon(Icons.star, size: 14, color: Colors.amber),
                      Icon(Icons.star, size: 14, color: Colors.amber),
                      Icon(Icons.star, size: 14, color: Colors.amber),
                    ],
                  ),

                  const SizedBox(height: 4),

                  /// DELIVERY
                  const Text(
                    "Delivery fees: 1.5\$",
                    style: TextStyle(color: Colors.red, fontSize: 12),
                  ),
                ],
              ),
            ),

            /// RIGHT SIDE
            Column(
              children: [
                Row(
                  children: [
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () async {
                        try {
                          await HomeService.addToCart(product["id"], 1);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text("Added ${product["name"]} to cart"),
                            ),
                          );
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text("Failed to add to cart: $e"),
                            ),
                          );
                        }
                      },
                      behavior: HitTestBehavior.opaque,
                      child: const Icon(
                        Icons.shopping_cart_outlined,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),

                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(8),
                  ),

                  child: const Text(
                    "Buy now",
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
