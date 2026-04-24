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
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xffEAD8D8),
      bottomNavigationBar: CustomBottomNav(
        token: widget.token,
        initialIndex: 0,
      ),

      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [

            const SizedBox(height: 10),

            /// HEADER
            _header(),

            const SizedBox(height: 15),

            /// SEARCH
            const SearchSection(),

            const SizedBox(height: 20),

            /// BANNER
            _bannerSection(),

            const SizedBox(height: 20),

            /// CATEGORY
            CategorySection(token: widget.token),

            const SizedBox(height: 20),

            const Text(
              "Feature Products",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            _productSection(),

            const SizedBox(height: 30),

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
          height: 60,
          child: Center(child: CircularProgressIndicator()),
        );
      }

      if (snapshot.hasError || !snapshot.hasData) {
        return const SizedBox();
      }

      final user = snapshot.data!;

      final imageUrl = user["profile_image"];

      return Row(
        children: [

          /// PROFILE IMAGE
          CircleAvatar(
            radius: 26,
            backgroundColor: Colors.white,
            child: CircleAvatar(
              radius: 24,
              backgroundImage: imageUrl != null
                  ? NetworkImage(imageUrl)
                  : null,
              child: imageUrl == null
                  ? const Icon(Icons.person, color: Colors.grey)
                  : null,
            ),
          ),

          const SizedBox(width: 12),

          /// USER INFO
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Text(
                  "Welcome ${user["name"] ?? ""}!",
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black54,
                  ),
                ),

                Text(
                  user["email"] ?? "",
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          const Icon(Icons.favorite_border, size: 26)
        ],
      );
    },
  );
}

////////////////////////////////////////////////////////
/// BANNER
////////////////////////////////////////////////////////

  Widget _bannerSection() {
    return FutureBuilder<List<dynamic>>(
      future: futureBanners,
      builder: (context, snapshot) {

        if (!snapshot.hasData) {
          return const SizedBox(height: 150);
        }

        final banners = snapshot.data!;

        return Column(
          children: [

            SizedBox(
              height: 150,
              child: PageView.builder(
                controller: pageController,
                itemCount: banners.length,
                onPageChanged: (i){
                  setState(() {
                    bannerIndex = i;
                  });
                },
                itemBuilder: (context,index){

                  return ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Image.network(
                      banners[index]["image"],
                      fit: BoxFit.cover,
                      width: double.infinity,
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
                  margin: const EdgeInsets.symmetric(horizontal:3),
                  width: bannerIndex == index ? 10 : 6,
                  height: bannerIndex == index ? 10 : 6,
                  decoration: BoxDecoration(
                    color: bannerIndex == index
                        ? Colors.black
                        : Colors.black26,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            )
          ],
        );
      },
    );
  }

////////////////////////////////////////////////////////
/// PRODUCTS
////////////////////////////////////////////////////////

  Widget _productSection(){
    return FutureBuilder<List<dynamic>>(
      future: futureProducts,
      builder: (context,snapshot){

        if(!snapshot.hasData){
          return const SizedBox();
        }

        final products = snapshot.data!;

        return SizedBox(
          height: 260,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: products.length,
            separatorBuilder: (_,__) => const SizedBox(width:12),
            itemBuilder: (context,index){

              return SizedBox(
                width: 180,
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

    return TextField(
      decoration: InputDecoration(
        hintText: "Search",
        prefixIcon: const Icon(Icons.search),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide.none,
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
      {"id":1,"image":"assets/images/bracelet.jpg","name":"Bracelets"},
      {"id":2,"image":"assets/images/earrings.jpg","name":"Earrings"},
      {"id":3,"image":"assets/images/nacklace.jpg","name":"Necklaces"},
      {"id":4,"image":"assets/images/ring.jpg","name":"Rings"},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        const Text(
          "Category",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),

        const SizedBox(height:10),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: categories.map((cat){

            return GestureDetector(
              onTap: (){
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MenuPage(
                      token: token,
                      categoryId: cat["id"] as int,
                    ),
                  ),
                );
              },

              child: Column(
                children: [

                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.redAccent,
                        width: 2,
                      ),
                    ),

                    child: CircleAvatar(
                      radius: 26,
                      backgroundImage: AssetImage(cat["image"] as String),
                    ),
                  ),

                  const SizedBox(height:6),

                  Text(
                    cat["name"] as String,
                    style: const TextStyle(fontSize:12),
                  )
                ],
              ),
            );

          }).toList(),
        )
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

  void openDetail(BuildContext context){

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailPage(
          productId: product["id"],
        ),
      ),
    );
  }

  List<Widget> buildStars(double rating){

    List<Widget> stars = [];

    int full = rating.floor();
    bool half = (rating - full) >= 0.5;

    for(int i=0;i<full;i++){
      stars.add(const Icon(Icons.star,size:13,color:Colors.amber));
    }

    if(half){
      stars.add(const Icon(Icons.star_half,size:13,color:Colors.amber));
    }

    while(stars.length < 5){
      stars.add(const Icon(Icons.star_border,size:13,color:Colors.amber));
    }

    return stars;
  }

  @override
  Widget build(BuildContext context) {

    double rating = 0;
    if(product["rating"] != null){
      rating = double.tryParse(product["rating"].toString()) ?? 0;
    }

    return GestureDetector(
      onTap: ()=>openDetail(context),

      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xffF6EEEE),
          borderRadius: BorderRadius.circular(18),
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Container(
              height: 110,
              decoration: BoxDecoration(
                color: const Color(0xffECE6E6),
                borderRadius: BorderRadius.circular(16),
              ),

              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  product["image"],
                  fit: BoxFit.contain,
                  width: double.infinity,
                ),
              ),
            ),

            const SizedBox(height:8),

            Text(
              product["name"],
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontStyle: FontStyle.italic,
              ),
            ),

            const SizedBox(height:6),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [

                Text(
                  "\$${product["price"]}",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal:10,
                    vertical:5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    "Buy now",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                    ),
                  ),
                )
              ],
            ),

            const SizedBox(height:5),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [

                const Text(
                  "40% off",
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 12,
                  ),
                ),

                Row(
                  children: [
                    const Text("Rating:",style:TextStyle(fontSize:11)),
                    const SizedBox(width:4),
                    ...buildStars(rating),
                  ],
                )
              ],
            )
          ],
        ),
      ),
    );
  }
}