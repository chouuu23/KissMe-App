import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:typed_data'; 
import '../services/profile_service.dart';
import 'privacy_settings_page.dart';
import 'payment_history_page.dart';
import 'order_history_page.dart';
import 'address_page.dart';
import 'widgets/custom_bottom_nav.dart';

class ProfilePage extends StatefulWidget {
  final String token;

  const ProfilePage({super.key, required this.token});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {

  late Future<Map<String, dynamic>> futureProfile;

  XFile? imageFile;
  Uint8List? imageBytes;

  final ImagePicker picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    futureProfile = ProfileService.getProfile(widget.token);
  }

  /// Reload Profile
  Future refreshProfile() async {
    setState(() {
      futureProfile = ProfileService.getProfile(widget.token);
    });
  }

  /// Pick image
  Future pickImage() async {

    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (picked != null) {

      imageBytes = await picked.readAsBytes();

      setState(() {
        imageFile = picked;
      });

      await uploadProfileImage();
    }
  }

  /// Upload image to Django
  Future uploadProfileImage() async {

    if (imageFile == null) return;

    var request = http.MultipartRequest(
      'PATCH',
      Uri.parse("http://127.0.0.1:8000/api/profile/"),
    );

    request.headers['Authorization'] = "Bearer ${widget.token}";

    request.files.add(
      http.MultipartFile.fromBytes(
        'profile_image',
        imageBytes!,
        filename: imageFile!.name,
      ),
    );

    var response = await request.send();

    if (response.statusCode == 200) {
      refreshProfile();
    }
  }

  Widget menuItem({
    required IconData icon,
    required String title,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white70,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [

            Icon(icon, color: Colors.redAccent),

            const SizedBox(width: 16),

            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontSize: 15),
              ),
            ),

            const Icon(Icons.chevron_right, color: Colors.redAccent)

          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xFFD8C3C3),

      bottomNavigationBar: CustomBottomNav(
        token: widget.token,
        initialIndex: 3,
      ),

      body: SafeArea(
        child: FutureBuilder<Map<String, dynamic>>(

          future: futureProfile,

          builder: (context, snapshot) {

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [

                    const Text(
                      "Failed to load profile",
                      style: TextStyle(fontSize: 16),
                    ),

                    const SizedBox(height: 10),

                    ElevatedButton(
                      onPressed: refreshProfile,
                      child: const Text("Retry"),
                    )

                  ],
                ),
              );
            }

            final user = snapshot.data!;

            return RefreshIndicator(

              onRefresh: refreshProfile,

              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 18),

                children: [

                  const SizedBox(height: 10),

                  /// HEADER
                  Row(
                    children: [

                      IconButton(
                        icon: const Icon(Icons.arrow_back),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                      ),

                      const Expanded(
                        child: Center(
                          child: Text(
                            "Profile",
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

                  const SizedBox(height: 20),

                  /// PROFILE IMAGE
                  Center(
                    child: Stack(
                      children: [

                        CircleAvatar(
                          radius: 55,
                          backgroundImage: imageBytes != null
                              ? MemoryImage(imageBytes!)
                              : (user["profile_image"] != null
                                  ? NetworkImage(user["profile_image"])
                                  : null) as ImageProvider?,
                          child: user["profile_image"] == null && imageBytes == null
                              ? const Icon(Icons.person, size: 50)
                              : null,
                        ),

                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: pickImage,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(
                                color: Colors.redAccent,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.edit,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),

                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  /// NAME
                  Center(
                    child: Text(
                      user["name"] ?? "",
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(height: 4),

                  /// EMAIL
                  Center(
                    child: Text(
                      user["email"] ?? "",
                      style: const TextStyle(color: Colors.black54),
                    ),
                  ),

                  const SizedBox(height: 30),

                  /// MENU
                  menuItem(
                    icon: Icons.lock_outline,
                    title: "Privacy & Setting",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PrivacySettingsPage(
                            token: widget.token,
                          ),
                        ),
                      );
                    },
                  ),

                  menuItem(
                    icon: Icons.credit_card,
                    title: "Payment History",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PaymentHistoryPage(
                            token: widget.token,
                          ),
                        ),
                      );
                    },
                  ),

                  menuItem(
                    icon: Icons.receipt_long,
                    title: "Order History",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => OrderHistoryPage(
                            token: widget.token,
                          ),
                        ),
                      );
                    },
                  ),

                  menuItem(
                    icon: Icons.location_on_outlined,
                    title: "Address",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AddressPage(
                            token: widget.token,
                          ),
                        ),
                      );
                    },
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