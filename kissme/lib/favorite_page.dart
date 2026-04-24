import 'package:flutter/material.dart';
import 'product_detail_page.dart';
import 'services/home_service.dart';

class FavoritePage extends StatefulWidget {
  const FavoritePage({super.key});

  @override
  State<FavoritePage> createState() => _FavoritePageState();
}

class _FavoritePageState extends State<FavoritePage> {
  late Future<List<dynamic>> _futureFavorites;

  @override
  void initState() {
    super.initState();
    _futureFavorites = HomeService.getFavorites();
  }

  Future<void> _reloadFavorites() async {
    setState(() {
      _futureFavorites = HomeService.getFavorites();
    });
  }

  Future<void> _removeFavorite(int favoriteId) async {
    try {
      await HomeService.removeFavorite(favoriteId);
      await _reloadFavorites();

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Removed from favorites')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'My Favorites',
          style: TextStyle(
            color: Color(0xFF2D1B1E),
            fontWeight: FontWeight.w800,
          ),
        ),
        iconTheme: const IconThemeData(color: Color(0xFFE8637A)),
      ),
      body: RefreshIndicator(
        onRefresh: _reloadFavorites,
        child: FutureBuilder<List<dynamic>>(
          future: _futureFavorites,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: Color(0xFFE8637A)),
              );
            }

            if (snapshot.hasError) {
              return ListView(
                children: const [
                  SizedBox(height: 180),
                  Center(
                    child: Text(
                      'Failed to load favorites',
                      style: TextStyle(color: Color(0xFF7A5560), fontSize: 15),
                    ),
                  ),
                ],
              );
            }

            final favorites = snapshot.data ?? [];

            if (favorites.isEmpty) {
              return ListView(
                children: const [
                  SizedBox(height: 120),
                  Icon(
                    Icons.favorite_border_rounded,
                    size: 56,
                    color: Color(0xFFF5A3B0),
                  ),
                  SizedBox(height: 12),
                  Center(
                    child: Text(
                      'No favorites yet',
                      style: TextStyle(
                        color: Color(0xFF7A5560),
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  SizedBox(height: 6),
                  Center(
                    child: Text(
                      'Tap the heart on a product to save it here.',
                      style: TextStyle(color: Color(0xFFB89AA0), fontSize: 13),
                    ),
                  ),
                ],
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              itemCount: favorites.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final favorite = favorites[index] as Map<String, dynamic>;
                final int favoriteId = favorite['id'] as int;
                final int productId = favorite['product'] as int;
                final String productName =
                    favorite['product_name']?.toString() ?? 'Unknown Product';
                final String productPrice =
                    favorite['product_price']?.toString() ?? '-';
                final String? productImage =
                    favorite['product_image'] as String?;

                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProductDetailPage(productId: productId),
                      ),
                    ).then((_) => _reloadFavorites());
                  },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x12000000),
                          blurRadius: 12,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: productImage != null && productImage.isNotEmpty
                              ? Image.network(
                                  productImage,
                                  width: 72,
                                  height: 72,
                                  fit: BoxFit.cover,
                                )
                              : Container(
                                  width: 72,
                                  height: 72,
                                  color: const Color(0xFFFCE8EC),
                                  child: const Icon(
                                    Icons.image_not_supported_rounded,
                                    color: Color(0xFFF5A3B0),
                                  ),
                                ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                productName,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF2D1B1E),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '\$$productPrice',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFFE8637A),
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => _removeFavorite(favoriteId),
                          icon: const Icon(
                            Icons.favorite_rounded,
                            color: Color(0xFFE8637A),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
