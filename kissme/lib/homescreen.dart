import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/home_service.dart';
import 'services/order_service.dart';
import 'product_detail_page.dart';
import 'favorite_page.dart';
import 'notifications_page.dart';
import 'widgets/custom_bottom_nav.dart';
import 'menu.dart';

// ─── Design Tokens ────────────────────────────────────────────────────────────
class AppColors {
  static const background = Color(0xFFFDF5F5); // warm off-white
  static const surface = Color(0xFFFFFFFF);
  static const cardSurface = Color(0xFFFFF0F0);
  static const primary = Color(0xFFE8637A); // rose pink
  static const primaryLight = Color(0xFFF5A3B0);
  static const primaryPale = Color(0xFFFCE8EC);
  static const accent = Color(0xFFFF8FA3);
  static const textDark = Color(0xFF2D1B1E);
  static const textMid = Color(0xFF7A5560);
  static const textLight = Color(0xFFB89AA0);
  static const gold = Color(0xFFE8B84B);
  static const green = Color(0xFF5DB996);
}

// ─── HomeScreen ──────────────────────────────────────────────────────────────
class HomeScreen extends StatefulWidget {
  final String token;
  const HomeScreen({super.key, required this.token});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const String _viewedNotificationCountKey = "viewed_notification_count";
  static const String _viewedFavoriteCountKey = "viewed_favorite_count";

  late Future<Map<String, dynamic>> futureProfile;
  late Future<List<dynamic>> futureBanners;
  late Future<List<dynamic>> futureProducts;
  late Future<int> futureUnreadCount;
  late Future<int> futureFavoriteCount;
  final TextEditingController _searchController = TextEditingController();

  String searchQuery = "";

  int bannerIndex = 0;
  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    futureProfile = HomeService.getProfile();
    futureBanners = HomeService.getBanners();
    futureProducts = HomeService.getProducts();
    futureUnreadCount = _loadNotificationBadgeCount();
    futureFavoriteCount = _loadFavoriteBadgeCount();
  }

  Future<int> _loadUnreadCount() async {
    try {
      final orders = await OrderService.getOrders(widget.token);
      final active = orders.where((order) {
        final status = (order["status"] ?? "").toString().trim().toLowerCase();
        return status == "pending" ||
            status == "processing" ||
            status == "shipped" ||
            status == "in transit" ||
            status == "in_transit";
      }).length;
      return active;
    } catch (_) {
      return 0;
    }
  }

  Future<int> _loadFavoriteCount() async {
    try {
      final favorites = await HomeService.getFavorites();
      return favorites.length;
    } catch (_) {
      return 0;
    }
  }

  Future<int> _loadNotificationBadgeCount() async {
    final prefs = await SharedPreferences.getInstance();
    final viewedCount = prefs.getInt(_viewedNotificationCountKey) ?? 0;
    final totalCount = await _loadUnreadCount();
    final remaining = totalCount - viewedCount;
    return remaining > 0 ? remaining : 0;
  }

  Future<int> _loadFavoriteBadgeCount() async {
    final prefs = await SharedPreferences.getInstance();
    final viewedCount = prefs.getInt(_viewedFavoriteCountKey) ?? 0;
    final totalCount = await _loadFavoriteCount();
    final remaining = totalCount - viewedCount;
    return remaining > 0 ? remaining : 0;
  }

  Future<void> _markNotificationsViewed() async {
    final prefs = await SharedPreferences.getInstance();
    final totalCount = await _loadUnreadCount();
    await prefs.setInt(_viewedNotificationCountKey, totalCount);
  }

  Future<void> _markFavoritesViewed() async {
    final prefs = await SharedPreferences.getInstance();
    final totalCount = await _loadFavoriteCount();
    await prefs.setInt(_viewedFavoriteCountKey, totalCount);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: CustomBottomNav(
        token: widget.token,
        initialIndex: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            _buildTopBar(),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SearchBar(
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() {
                        searchQuery = value.trim().toLowerCase();
                      });
                    },
                    onClear: () {
                      _searchController.clear();
                      setState(() {
                        searchQuery = "";
                      });
                    },
                  ),
                  const SizedBox(height: 24),
                  _BannerSection(
                    futureBanners: futureBanners,
                    bannerIndex: bannerIndex,
                    pageController: _pageController,
                    onPageChanged: (i) => setState(() => bannerIndex = i),
                  ),
                  const SizedBox(height: 28),
                  _CategorySection(token: widget.token),
                  const SizedBox(height: 28),
                  _SectionHeader(
                    title: "Featured Products",
                    onSeeAll: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MenuPage(token: widget.token),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 14),
                  _ProductSection(
                    futureProducts: futureProducts,
                    searchQuery: searchQuery,
                    onFavoritesChanged: () {
                      setState(() {
                        futureFavoriteCount = _loadFavoriteBadgeCount();
                      });
                    },
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Top bar ──────────────────────────────────────────────────────────────
  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: FutureBuilder<Map<String, dynamic>>(
        future: futureProfile,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SizedBox(
              height: 56,
              child: Center(
                child: CircularProgressIndicator(
                  color: AppColors.primary,
                  strokeWidth: 2,
                ),
              ),
            );
          }

          if (snapshot.hasError || !snapshot.hasData)
            return const SizedBox(height: 56);

          final user = snapshot.data!;
          final imageUrl = user["profile_image"] as String?;

          return Row(
            children: [
              // Avatar with pink ring
              Container(
                padding: const EdgeInsets.all(2.5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.accent],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: CircleAvatar(
                  radius: 24,
                  backgroundColor: AppColors.surface,
                  child: CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.primaryPale,
                    backgroundImage: imageUrl != null
                        ? NetworkImage(imageUrl)
                        : null,
                    child: imageUrl == null
                        ? const Icon(
                            Icons.person_rounded,
                            color: AppColors.primary,
                            size: 22,
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              // Greeting
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Hello, ${user["name"] ?? "Gorgeous"} 👋",
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user["email"] ?? "",
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textLight,
                        letterSpacing: 0.1,
                      ),
                    ),
                  ],
                ),
              ),
              // Icon buttons
              FutureBuilder<int>(
                future: futureUnreadCount,
                builder: (context, unreadSnapshot) {
                  final badgeCount = unreadSnapshot.data ?? 0;

                  return _IconButton(
                    icon: Icons.notifications_none_rounded,
                    badgeCount: badgeCount,
                    onTap: () async {
                      setState(() {
                        futureUnreadCount = Future.value(0);
                      });
                      await _markNotificationsViewed();

                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => NotificationPage(token: widget.token),
                        ),
                      );

                      if (!mounted) return;
                      setState(() {
                        futureUnreadCount = _loadNotificationBadgeCount();
                      });
                    },
                  );
                },
              ),
              const SizedBox(width: 8),
              FutureBuilder<int>(
                future: futureFavoriteCount,
                builder: (context, favoriteSnapshot) {
                  final favoriteCount = favoriteSnapshot.data ?? 0;

                  return _IconButton(
                    icon: Icons.favorite_border_rounded,
                    badgeCount: favoriteCount,
                    onTap: () async {
                      setState(() {
                        futureFavoriteCount = Future.value(0);
                      });
                      await _markFavoritesViewed();

                      await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const FavoritePage()),
                      );

                      if (!mounted) return;
                      setState(() {
                        futureFavoriteCount = _loadFavoriteBadgeCount();
                      });
                    },
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

// ─── Small icon button ────────────────────────────────────────────────────────
class _IconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final int badgeCount;

  const _IconButton({
    required this.icon,
    required this.onTap,
    this.badgeCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primaryPale,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20, color: AppColors.primary),
          ),
          if (badgeCount > 0)
            Positioned(
              top: -3,
              right: -3,
              child: Container(
                constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
                padding: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE54B4B),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: Colors.white, width: 1.3),
                ),
                child: Text(
                  badgeCount > 99 ? "99+" : "$badgeCount",
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─── Search bar ───────────────────────────────────────────────────────────────
class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const _SearchBar({
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: const TextStyle(fontSize: 14, color: AppColors.textDark),
        decoration: InputDecoration(
          hintText: "Search jewellery…",
          hintStyle: const TextStyle(fontSize: 14, color: AppColors.textLight),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.primary,
            size: 22,
          ),
          suffixIcon: controller.text.isEmpty
              ? Container(
                  margin: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.search_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                )
              : GestureDetector(
                  onTap: onClear,
                  child: Container(
                    margin: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }
}

// ─── Banner section ───────────────────────────────────────────────────────────
class _BannerSection extends StatelessWidget {
  final Future<List<dynamic>> futureBanners;
  final int bannerIndex;
  final PageController pageController;
  final ValueChanged<int> onPageChanged;

  const _BannerSection({
    required this.futureBanners,
    required this.bannerIndex,
    required this.pageController,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<dynamic>>(
      future: futureBanners,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Container(
            height: 160,
            decoration: BoxDecoration(
              color: AppColors.primaryPale,
              borderRadius: BorderRadius.circular(20),
            ),
          );
        }

        final banners = snapshot.data!;

        return Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: SizedBox(
                height: 160,
                child: PageView.builder(
                  controller: pageController,
                  itemCount: banners.length,
                  onPageChanged: onPageChanged,
                  itemBuilder: (_, i) => Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(banners[i]["image"], fit: BoxFit.cover),
                      // subtle gradient overlay for readability
                      Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [Color(0x55000000), Colors.transparent],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                banners.length,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: bannerIndex == i ? 20 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: bannerIndex == i
                        ? AppColors.primary
                        : AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ─── Section header ───────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;
  const _SectionHeader({required this.title, this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
              letterSpacing: 0.3,
            ),
          ),
        ),
        if (onSeeAll != null)
          GestureDetector(
            onTap: onSeeAll,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.primaryPale,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                "See all",
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ─── Category section ─────────────────────────────────────────────────────────
class _CategorySection extends StatelessWidget {
  final String token;
  const _CategorySection({required this.token});

  @override
  Widget build(BuildContext context) {
    final categories = [
      {
        "id": 1,
        "image": "assets/images/bracelet.jpg",
        "name": "Bracelets",
        "emoji": "💎",
      },
      {
        "id": 2,
        "image": "assets/images/earrings.jpg",
        "name": "Earrings",
        "emoji": "✨",
      },
      {
        "id": 3,
        "image": "assets/images/nacklace.jpg",
        "name": "Necklaces",
        "emoji": "📿",
      },
      {
        "id": 4,
        "image": "assets/images/ring.jpg",
        "name": "Rings",
        "emoji": "💍",
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(title: "Categories"),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: categories.map((cat) {
            return GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      MenuPage(token: token, categoryId: cat["id"] as int),
                ),
              ),
              child: Column(
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      shape: BoxShape.circle,
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x1AE8637A),
                          blurRadius: 12,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        cat["image"] as String,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    cat["name"] as String,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMid,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

// ─── Product section ──────────────────────────────────────────────────────────
class _ProductSection extends StatelessWidget {
  final Future<List<dynamic>> futureProducts;
  final String searchQuery;
  final VoidCallback? onFavoritesChanged;

  const _ProductSection({
    required this.futureProducts,
    required this.searchQuery,
    this.onFavoritesChanged,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<dynamic>>(
      future: futureProducts,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return SizedBox(
            height: 240,
            child: Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
                strokeWidth: 2,
              ),
            ),
          );
        }

        final products = snapshot.data!;
        final filteredProducts = products.where((product) {
          if (searchQuery.isEmpty) return true;

          final name = (product["name"] ?? "").toString().toLowerCase();
          final description = (product["description"] ?? "")
              .toString()
              .toLowerCase();
          return name.contains(searchQuery) ||
              description.contains(searchQuery);
        }).toList();

        if (filteredProducts.isEmpty) {
          return const SizedBox(
            height: 220,
            child: Center(
              child: Text(
                "No products match your search",
                style: TextStyle(fontSize: 13, color: AppColors.textLight),
              ),
            ),
          );
        }

        return SizedBox(
          height: 260,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: filteredProducts.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (context, i) => SizedBox(
              width: 175,
              child: _ProductCard(
                product: filteredProducts[i],
                onFavoritesChanged: onFavoritesChanged,
              ),
            ),
          ),
        );
      },
    );
  }
}

// ─── Product card ─────────────────────────────────────────────────────────────
class _ProductCard extends StatefulWidget {
  final dynamic product;
  final VoidCallback? onFavoritesChanged;

  const _ProductCard({required this.product, this.onFavoritesChanged});

  @override
  State<_ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<_ProductCard> {
  bool _isFavorite = false;
  int? _favoriteId;
  bool _isFavoriteLoading = false;

  @override
  void initState() {
    super.initState();
    _loadFavoriteState();
  }

  Future<void> _loadFavoriteState() async {
    final productId = widget.product["id"] as int?;
    if (productId == null) return;

    try {
      final favorites = await HomeService.getFavorites();
      int? matchedId;

      for (final item in favorites) {
        if (item is Map<String, dynamic> && item["product"] == productId) {
          matchedId = item["id"] as int?;
          break;
        }
      }

      if (!mounted) return;
      setState(() {
        _favoriteId = matchedId;
        _isFavorite = matchedId != null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _favoriteId = null;
        _isFavorite = false;
      });
    }
  }

  Future<void> _toggleFavorite() async {
    final productId = widget.product["id"] as int?;
    if (productId == null || _isFavoriteLoading) return;

    setState(() => _isFavoriteLoading = true);

    try {
      if (_isFavorite) {
        int? currentFavoriteId = _favoriteId;

        if (currentFavoriteId == null) {
          final favorites = await HomeService.getFavorites();
          for (final item in favorites) {
            if (item is Map<String, dynamic> && item["product"] == productId) {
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
          _isFavorite = false;
          _favoriteId = null;
        });
      } else {
        final favorite = await HomeService.addFavorite(productId);

        if (!mounted) return;
        setState(() {
          _isFavorite = true;
          _favoriteId = favorite["id"] as int?;
        });
      }

      widget.onFavoritesChanged?.call();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not update favorite")),
      );
    } finally {
      if (mounted) {
        setState(() => _isFavoriteLoading = false);
      }
    }
  }

  int _getDiscountPercent() {
    final dynamic raw =
        widget.product["discount_percent"] ?? widget.product["discount"] ?? widget.product["off"];
    final double value = double.tryParse(raw?.toString() ?? "0") ?? 0;
    return value > 0 ? value.round() : 0;
  }

  List<Widget> _buildStars(double rating) {
    final int full = rating.floor();
    final bool half = (rating - full) >= 0.5;
    final List<Widget> stars = [];

    for (int i = 0; i < full; i++) {
      stars.add(
        const Icon(Icons.star_rounded, size: 12, color: AppColors.gold),
      );
    }
    if (half) {
      stars.add(
        const Icon(Icons.star_half_rounded, size: 12, color: AppColors.gold),
      );
    }
    while (stars.length < 5) {
      stars.add(
        const Icon(Icons.star_outline_rounded, size: 12, color: AppColors.gold),
      );
    }
    return stars;
  }

  @override
  Widget build(BuildContext context) {
    final double rating =
        double.tryParse(widget.product["rating"]?.toString() ?? "0") ?? 0;
    final int discountPercent = _getDiscountPercent();

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ProductDetailPage(productId: widget.product["id"]),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Color(0x10000000),
              blurRadius: 14,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image area
            Stack(
              children: [
                Container(
                  height: 120,
                  decoration: const BoxDecoration(
                    color: AppColors.cardSurface,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                    child: Image.network(
                      widget.product["image"],
                      fit: BoxFit.contain,
                      width: double.infinity,
                    ),
                  ),
                ),
                // Discount badge (from API)
                if (discountPercent > 0)
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        "$discountPercent% OFF",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                // Wishlist
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: _toggleFavorite,
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: _isFavoriteLoading
                          ? const Padding(
                              padding: EdgeInsets.all(7),
                              child: CircularProgressIndicator(
                                strokeWidth: 1.8,
                                color: AppColors.primary,
                              ),
                            )
                          : Icon(
                              _isFavorite
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              size: 15,
                              color: AppColors.primary,
                            ),
                    ),
                  ),
                ),
              ],
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.product["name"] ?? "",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                      letterSpacing: 0.1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Stars
                  Row(children: _buildStars(rating)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "\$${widget.product["price"]}",
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                      // Buy now pill
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.primary, AppColors.accent],
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          "Buy",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
