import 'package:flutter/material.dart';
import '../cart_page.dart';
import '../homescreen.dart';
import '../menu.dart';
import '../profile.dart';

class CustomBottomNav extends StatefulWidget {
  final String token;
  final int initialIndex;

  const CustomBottomNav({
    super.key,
    required this.token,
    this.initialIndex = 1,
  });

  @override
  State<CustomBottomNav> createState() => _CustomBottomNavState();
}

class _CustomBottomNavState extends State<CustomBottomNav> {
  late int selectedIndex;

  @override
  void initState() {
    super.initState();
    selectedIndex = widget.initialIndex;
  }

  Widget navItem({
    required IconData icon,
    required int index,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: () {
        setState(() => selectedIndex = index);
        onTap();
      },
      child: Icon(
        icon,
        size: 26,
        color: selectedIndex == index ? Colors.pink : Colors.black54,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          /// HOME
          navItem(
            icon: Icons.home_outlined,
            index: 0,
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => HomeScreen(token: widget.token)),
              );
            },
          ),

          /// MENU
          navItem(
            icon: Icons.grid_view,
            index: 1,
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => MenuPage(token: widget.token)),
              );
            },
          ),

          /// CART
          navItem(
            icon: Icons.shopping_cart_outlined,
            index: 2,
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => CartPage(token: widget.token),
                ),
              );
            },
          ),

          /// PROFILE
          navItem(
            icon: Icons.person_outline,
            index: 3,
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => ProfilePage(token: widget.token),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
