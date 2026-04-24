import 'package:flutter/material.dart';
import 'services/home_service.dart';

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

  @override
  void initState() {
    super.initState();
    futureProduct = HomeService.getProductDetail(widget.productId);
  }

  ////////////////////////////////////////////////////////////
  /// ADD TO CART
  ////////////////////////////////////////////////////////////

  Future<void> addToCart(int productId) async {

    if (isAdding) return;

    setState(() {
      isAdding = true;
    });

    try {

      await HomeService.addToCart(productId, quantity);

      if (!mounted) return;

      showDialog(
        context: context,
        builder: (context){
          return AlertDialog(
            title: const Text("Success"),
            content: const Text("Product added to cart"),
            actions: [
              TextButton(
                onPressed: (){
                  Navigator.pop(context);
                },
                child: const Text("OK"),
              )
            ],
          );
        }
      );

    } catch (e) {

      if (!mounted) return;

      showDialog(
        context: context,
        builder: (context){
          return AlertDialog(
            title: const Text("Error"),
            content: Text(e.toString()),
            actions: [
              TextButton(
                onPressed: (){
                  Navigator.pop(context);
                },
                child: const Text("OK"),
              )
            ],
          );
        }
      );

    }

    setState(() {
      isAdding = false;
    });
  }

  ////////////////////////////////////////////////////////////
  /// RATING STARS
  ////////////////////////////////////////////////////////////

  List<Widget> buildRatingStars(double rating){

    List<Widget> stars = [];

    int fullStars = rating.floor();
    bool halfStar = (rating - fullStars) >= 0.5;

    for(int i = 0; i < fullStars; i++){
      stars.add(const Icon(Icons.star, color: Colors.amber, size: 18));
    }

    if(halfStar){
      stars.add(const Icon(Icons.star_half, color: Colors.amber, size: 18));
    }

    while(stars.length < 5){
      stars.add(const Icon(Icons.star_border, color: Colors.amber, size: 18));
    }

    return stars;
  }

  ////////////////////////////////////////////////////////////
  /// BUILD
  ////////////////////////////////////////////////////////////

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xFFD8C3C3),

      body: SafeArea(
        child: FutureBuilder<Map<String,dynamic>>(

          future: futureProduct,

          builder:(context,snapshot){

            if(snapshot.connectionState == ConnectionState.waiting){
              return const Center(child:CircularProgressIndicator());
            }

            if(!snapshot.hasData){
              return const Center(child:Text("Failed to load product"));
            }

            final product = snapshot.data!;

            double rating =
                double.tryParse(product["rating"]?.toString() ?? "0") ?? 0;

            List images = product["images"] ?? [];

            if(images.isEmpty && product["image"] != null){
              images = [
                {
                  "image": product["image"],
                  "price": product["price"],
                  "description": product["description"],
                }
              ];
            }

            final selectedVariant =
                images.isNotEmpty ? images[selectedImageIndex] : {};

            final imageUrl = selectedVariant["image"] ?? "";

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal:16),

              child: Column(
                children: [

                  const SizedBox(height:10),

                  /////////////////////////////////////////////////////////
                  /// HEADER
                  /////////////////////////////////////////////////////////

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [

                      Row(
                        children: [

                          IconButton(
                            icon: const Icon(Icons.arrow_back),
                            onPressed: (){
                              Navigator.pop(context);
                            },
                          ),

                          const Text(
                            "Details Products",
                            style: TextStyle(
                              fontSize:18,
                              fontWeight:FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      Row(
                        children: [

                          const Icon(Icons.favorite_border),

                          const SizedBox(width:12),

                          GestureDetector(
                            onTap: (){
                              addToCart(product["id"]);
                            },
                            child: const Icon(Icons.shopping_cart_outlined),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height:10),

                  /////////////////////////////////////////////////////////
                  /// MAIN IMAGE
                  /////////////////////////////////////////////////////////

                  Container(
                    height:260,
                    decoration: BoxDecoration(
                      color: const Color(0xFFECE6E6),
                      borderRadius: BorderRadius.circular(20),
                    ),

                    child: Center(
                      child: imageUrl.isNotEmpty
                          ? Image.network(
                              imageUrl,
                              fit: BoxFit.contain,
                            )
                          : const Icon(Icons.image, size: 80),
                    ),
                  ),

                  const SizedBox(height:12),

                  /////////////////////////////////////////////////////////
                  /// THUMBNAILS
                  /////////////////////////////////////////////////////////

                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(images.length,(index){

                        bool isSelected = selectedImageIndex == index;

                        return GestureDetector(
                          onTap: (){
                            setState(() {
                              selectedImageIndex = index;
                            });
                          },

                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal:6),
                            padding: const EdgeInsets.all(6),

                            decoration: BoxDecoration(
                              border: Border.all(
                                color: isSelected
                                    ? Colors.blue
                                    : Colors.redAccent,
                                width:2,
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),

                            child: Image.network(
                              images[index]["image"],
                              width:60,
                              height:60,
                              fit: BoxFit.cover,
                            ),
                          ),
                        );

                      }),
                    ),
                  ),

                  const SizedBox(height:20),

                  /////////////////////////////////////////////////////////
                  /// PRODUCT DETAILS
                  /////////////////////////////////////////////////////////

                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(18),

                      decoration: const BoxDecoration(
                        color: Color(0xFFECE6E6),
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(25),
                        ),
                      ),

                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          ////////////////////////////////////////////////////
                          /// NAME
                          ////////////////////////////////////////////////////

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal:12,
                              vertical:4,
                            ),

                            decoration: BoxDecoration(
                              color: const Color(0xFFD8C3C3),
                              borderRadius: BorderRadius.circular(8),
                            ),

                            child: Text(
                              product["name"] ?? "Product",
                              style: const TextStyle(
                                fontWeight:FontWeight.bold,
                                fontSize:16,
                              ),
                            ),
                          ),

                          const SizedBox(height:10),

                          ////////////////////////////////////////////////////
                          /// PRICE
                          ////////////////////////////////////////////////////

                          Text(
                            "Price: \$${selectedVariant["price"] ?? product["price"]}",
                            style: const TextStyle(
                              fontSize:16,
                              color:Colors.red,
                            ),
                          ),

                          const SizedBox(height:8),

                          ////////////////////////////////////////////////////
                          /// RATING
                          ////////////////////////////////////////////////////

                          Row(
                            children: [
                              const Text("Rating: "),
                              ...buildRatingStars(rating),
                            ],
                          ),

                          const SizedBox(height:10),

                          ////////////////////////////////////////////////////
                          /// DESCRIPTION
                          ////////////////////////////////////////////////////

                          Text(
                            "Descriptions: ${selectedVariant["description"] ?? product["description"] ?? "No description"}",
                          ),

                          const SizedBox(height:20),

                          ////////////////////////////////////////////////////
                          /// QUANTITY
                          ////////////////////////////////////////////////////

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [

                              const Text(
                                "Quantity",
                                style: TextStyle(fontSize:16),
                              ),

                              Row(
                                children: [

                                  IconButton(
                                    icon: const Icon(Icons.remove),
                                    onPressed: (){
                                      if(quantity > 1){
                                        setState(() {
                                          quantity--;
                                        });
                                      }
                                    },
                                  ),

                                  Text(quantity.toString()),

                                  IconButton(
                                    icon: const Icon(Icons.add),
                                    onPressed: (){
                                      setState(() {
                                        quantity++;
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),

                          const Spacer(),

                          ////////////////////////////////////////////////////
                          /// ADD TO CART BUTTON
                          ////////////////////////////////////////////////////

                          Center(
                            child: ElevatedButton(

                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.redAccent,
                                padding: const EdgeInsets.symmetric(
                                  horizontal:40,
                                  vertical:12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),

                              onPressed: isAdding
                                  ? null
                                  : (){
                                      addToCart(product["id"]);
                                    },

                              child: isAdding
                                  ? const CircularProgressIndicator(color: Colors.white)
                                  : const Text(
                                      "Add To Cart",
                                      style: TextStyle(fontSize:16),
                                    ),
                            ),
                          ),

                        ],
                      ),
                    ),
                  ),

                ],
              ),
            );

          },
        ),
      ),
    );
  }
}