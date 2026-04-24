import 'package:flutter/material.dart';
import 'services/home_service.dart';
import 'product_detail_page.dart';
import 'widgets/custom_bottom_nav.dart';
import 'menu.dart';

class HomeScreen extends StatefulWidget {
  final String token;

  const HomeScreen({super.key, required this.token});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<Map<String, dynamic>> futureProfile;
  late Future<List<dynamic>> futureBanners;
  late Future<List<dynamic>> futureProducts;

  int bannerIndex = 0;
  final PageController pageController = PageController();

  @override
  void initState() {
    super.initState();
    futureProfile = HomeService.getProfile();
    futureBanners = HomeService.getBanners();
    futureProducts = HomeService.getProducts();
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F4F0),
      bottomNavigationBar: CustomBottomNav(
        token: widget.token,
        initialIndex: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          children: [
            const SizedBox(height: 4),
            _header(),
            const SizedBox(height: 18),
            const SearchSection(),
            const SizedBox(height: 22),
            _bannerSection(),
            const SizedBox(height: 26),
            CategorySection(token: widget.token),
            const SizedBox(height: 26),
            const _SectionTitle(
              title: "Featured Products",
              subtitle: "Handpicked pieces for your collection",
            ),
            const SizedBox(height: 14),
            _productSection(),
            const SizedBox(height: 28),
          ],
        ),
      ),
    );
  }

  ////////////////////////////////////////////////////////
  /// HEADER
  ////////////////////////////////////////////////////////

  Widget _header() {
    return FutureBuilder<Map<String, dynamic>>(
      future: futureProfile,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 78,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return _buildHeaderShell(
            name: "Welcome",
            email: "Unable to load profile",
            imageUrl: null,
          );
        }

        final user = snapshot.data!;
        final imageUrl = user["profile_image"];

        return _buildHeaderShell(
          name: user["name"]?.toString().trim().isNotEmpty == true
              ? user["name"].toString()
              : "Welcome",
          email: user["email"]?.toString() ?? "",
          imageUrl: imageUrl,
        );
      },
    );
  }

  Widget _buildHeaderShell({
    required String name,
    required String email,
    required dynamic imageUrl,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [Color(0xFF221714), Color(0xFF3A2A27)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: const Color(0x66FFFFFF),
            child: CircleAvatar(
              radius: 25,
              backgroundImage: imageUrl != null ? NetworkImage(imageUrl) : null,
              child: imageUrl == null
                  ? const Icon(Icons.person, color: Colors.white)
                  : null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Good Day",
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 1,
                    color: Color(0xCCFFFFFF),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xCCFFFFFF),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0x33FFFFFF),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.favorite_border, color: Colors.white),
          ),
        ],
      ),
    );
  }

  ////////////////////////////////////////////////////////
  /// BANNER
  ////////////////////////////////////////////////////////

  Widget _bannerSection() {
    return FutureBuilder<List<dynamic>>(
      future: futureBanners,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            height: 168,
            decoration: BoxDecoration(
              color: const Color(0xFFE9E3DE),
              borderRadius: BorderRadius.circular(22),
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const SizedBox.shrink();
        }

        final banners = snapshot.data!;

        return Column(
          children: [
            SizedBox(
              height: 168,
              child: PageView.builder(
                controller: pageController,
                itemCount: banners.length,
                onPageChanged: (i) {
                  setState(() {
                    bannerIndex = i;
                  });
                },
                itemBuilder: (context, index) {
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 1),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x26000000),
                          blurRadius: 16,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.network(
                            banners[index]["image"],
                            fit: BoxFit.cover,
                            width: double.infinity,
                          ),
                          Container(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [Color(0x55000000), Color(0x00000000)],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                banners.length,
                (index) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: bannerIndex == index ? 20 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: bannerIndex == index
                        ? const Color(0xFF3A2A27)
                        : const Color(0xFFBDAFA3),
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  ////////////////////////////////////////////////////////
  /// PRODUCTS
  ////////////////////////////////////////////////////////

  Widget _productSection() {
    return FutureBuilder<List<dynamic>>(
      future: futureProducts,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 268,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Container(
            height: 120,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFFFFFFF),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Text(
              "No products available",
              style: TextStyle(color: Colors.black54),
            ),
          );
        }

        final products = snapshot.data!;

        return SizedBox(
          height: 282,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: products.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              return SizedBox(
                width: 194,
                child: ProductCard(product: products[index]),
              );
            },
          ),
        );
      },
    );
  }
}

////////////////////////////////////////////////////////
/// SEARCH
////////////////////////////////////////////////////////

class SearchSection extends StatelessWidget {
  const SearchSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        decoration: InputDecoration(
          hintText: "Search products",
          hintStyle: const TextStyle(color: Color(0xFF9E958E)),
          prefixIcon: const Icon(Icons.search, color: Color(0xFF5A4B43)),
          suffixIcon: Container(
            margin: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF2ECE8),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.tune, color: Color(0xFF5A4B43), size: 20),
          ),
          border: InputBorder.none,
        ),
      ),
    );
  }
}

////////////////////////////////////////////////////////
/// CATEGORY
////////////////////////////////////////////////////////

class CategorySection extends StatelessWidget {
  final String token;

  const CategorySection({super.key, required this.token});

  @override
  Widget build(BuildContext context) {
    final categories = [
      {"id": 1, "image": "assets/images/bracelet.jpg", "name": "Bracelets"},
      {"id": 2, "image": "assets/images/earrings.jpg", "name": "Earrings"},
      {"id": 3, "image": "assets/images/nacklace.jpg", "name": "Necklaces"},
      {"id": 4, "image": "assets/images/ring.jpg", "name": "Rings"},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle(
          title: "Categories",
          subtitle: "Choose your jewelry style",
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 108,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final cat = categories[index];

              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          MenuPage(token: token, categoryId: cat["id"] as int),
                    ),
                  );
                },
                child: Container(
                  width: 90,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x12000000),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 8,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFFAE7D62),
                            width: 1.5,
                          ),
                        ),
                        child: CircleAvatar(
                          radius: 24,
                          backgroundImage: AssetImage(cat["image"] as String),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        cat["name"] as String,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF3E332D),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SectionTitle({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Color(0xFF221714),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: const TextStyle(fontSize: 12, color: Color(0xFF83756B)),
        ),
      ],
    );
  }
}

////////////////////////////////////////////////////////
/// PRODUCT CARD
////////////////////////////////////////////////////////

class ProductCard extends StatelessWidget {
  final dynamic product;

  const ProductCard({super.key, required this.product});

  void openDetail(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailPage(productId: product["id"]),
      ),
    );
  }

  List<Widget> buildStars(double rating) {
    List<Widget> stars = [];

    int full = rating.floor();
    bool half = (rating - full) >= 0.5;

    for (int i = 0; i < full; i++) {
      stars.add(const Icon(Icons.star, size: 13, color: Colors.amber));
    }

    if (half) {
      stars.add(const Icon(Icons.star_half, size: 13, color: Colors.amber));
    }

    while (stars.length < 5) {
      stars.add(const Icon(Icons.star_border, size: 13, color: Colors.amber));
    }

    return stars;
  }

  @override
  Widget build(BuildContext context) {
    double rating = 0;
    if (product["rating"] != null) {
      rating = double.tryParse(product["rating"].toString()) ?? 0;
    }

    return GestureDetector(
      onTap: () => openDetail(context),

      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Color(0x16000000),
              blurRadius: 12,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 122,
              decoration: BoxDecoration(
                color: const Color(0xFFF2EDE8),
                borderRadius: BorderRadius.circular(16),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  product["image"],
                  fit: BoxFit.contain,
                  width: double.infinity,
                  errorBuilder: (context, _, __) => const Center(
                    child: Icon(
                      Icons.image_not_supported,
                      color: Colors.black45,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              product["name"],
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: Color(0xFF2F2420),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "\$${product["price"]}",
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: Color(0xFF221714),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2F7A4D),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    "Buy",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "40% off",
                  style: TextStyle(
                    color: Color(0xFFC2443A),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Row(
                  children: [
                    const Text(
                      "Rating",
                      style: TextStyle(fontSize: 11, color: Color(0xFF6C5F57)),
                    ),
                    const SizedBox(width: 4),
                    ...buildStars(rating),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
