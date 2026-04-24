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
import 'homescreen.dart';
import 'widgets/custom_bottom_nav.dart';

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

// ─── ProfilePage ──────────────────────────────────────────────────────────────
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
  bool isUploading = false;

  final ImagePicker picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    futureProfile = ProfileService.getProfile(widget.token);
  }

  Future refreshProfile() async {
    setState(() {
      futureProfile = ProfileService.getProfile(widget.token);
    });
  }

  Future pickImage() async {
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked != null) {
      imageBytes = await picked.readAsBytes();
      setState(() => imageFile = picked);
      await _uploadProfileImage();
    }
  }

  Future _uploadProfileImage() async {
    if (imageFile == null) return;
    setState(() => isUploading = true);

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
    setState(() => isUploading = false);
    if (response.statusCode == 200) refreshProfile();
  }

  void _handleBackPressed() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => HomeScreen(token: widget.token)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: CustomBottomNav(
        token: widget.token,
        initialIndex: 3,
      ),
      body: SafeArea(
        child: FutureBuilder<Map<String, dynamic>>(
          future: futureProfile,
          builder: (context, snapshot) {
            // ── Loading ──────────────────────────────────────────────────
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(
                  color: AppColors.primary,
                  strokeWidth: 2,
                ),
              );
            }

            // ── Error ────────────────────────────────────────────────────
            if (snapshot.hasError) {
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
                        size: 32,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      "Failed to load profile",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMid,
                      ),
                    ),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: refreshProfile,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          "Retry",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }

            final user = snapshot.data!;

            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: refreshProfile,
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  // ── Hero header ──────────────────────────────────────
                  Container(
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.vertical(
                        bottom: Radius.circular(32),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x12000000),
                          blurRadius: 20,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Top bar
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                          child: Row(
                            children: [
                              GestureDetector(
                                onTap: _handleBackPressed,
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
                              const Expanded(
                                child: Center(
                                  child: Text(
                                    "My Profile",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textDark,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                ),
                              ),
                              // Settings shortcut
                              GestureDetector(
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => PrivacySettingsPage(
                                      token: widget.token,
                                    ),
                                  ),
                                ),
                                child: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: const BoxDecoration(
                                    color: AppColors.primaryPale,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.settings_rounded,
                                    size: 18,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Avatar
                        Stack(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  colors: [AppColors.primary, AppColors.accent],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x30E8637A),
                                    blurRadius: 16,
                                    offset: Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: CircleAvatar(
                                radius: 52,
                                backgroundColor: AppColors.cardSurface,
                                backgroundImage: imageBytes != null
                                    ? MemoryImage(imageBytes!)
                                    : (user["profile_image"] != null
                                              ? NetworkImage(
                                                  user["profile_image"],
                                                )
                                              : null)
                                          as ImageProvider?,
                                child:
                                    user["profile_image"] == null &&
                                        imageBytes == null
                                    ? const Icon(
                                        Icons.person_rounded,
                                        size: 46,
                                        color: AppColors.primary,
                                      )
                                    : null,
                              ),
                            ),
                            // Edit / upload indicator
                            Positioned(
                              bottom: 2,
                              right: 2,
                              child: GestureDetector(
                                onTap: pickImage,
                                child: Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: isUploading
                                        ? AppColors.primaryLight
                                        : AppColors.primary,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.surface,
                                      width: 2,
                                    ),
                                  ),
                                  child: isUploading
                                      ? const Padding(
                                          padding: EdgeInsets.all(7),
                                          child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.camera_alt_rounded,
                                          size: 15,
                                          color: Colors.white,
                                        ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 14),

                        // Name
                        Text(
                          user["name"] ?? "",
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textDark,
                            letterSpacing: 0.2,
                          ),
                        ),

                        const SizedBox(height: 4),

                        // Email
                        Text(
                          user["email"] ?? "",
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textLight,
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Stats row
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 30),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _statItem("Orders", "12"),
                              _statDivider(),
                              _statItem("Reviews", "5"),
                              _statDivider(),
                              _statItem("Wishlist", "8"),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // ── Menu section ─────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Section label
                        const Padding(
                          padding: EdgeInsets.only(left: 4, bottom: 14),
                          child: Text(
                            "Account",
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textLight,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),

                        _menuItem(
                          icon: Icons.lock_outline_rounded,
                          title: "Privacy & Settings",
                          subtitle: "Password, notifications",
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  PrivacySettingsPage(token: widget.token),
                            ),
                          ),
                        ),

                        _menuItem(
                          icon: Icons.location_on_outlined,
                          title: "Address",
                          subtitle: "Manage delivery locations",
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AddressPage(token: widget.token),
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        const Padding(
                          padding: EdgeInsets.only(left: 4, bottom: 14),
                          child: Text(
                            "Activity",
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textLight,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),

                        _menuItem(
                          icon: Icons.receipt_long_rounded,
                          title: "Order History",
                          subtitle: "View your past orders",
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  OrderHistoryPage(token: widget.token),
                            ),
                          ),
                        ),

                        _menuItem(
                          icon: Icons.credit_card_rounded,
                          title: "Payment History",
                          subtitle: "Transactions & receipts",
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  PaymentHistoryPage(token: widget.token),
                            ),
                          ),
                        ),

                        const SizedBox(height: 32),
                      ],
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

  // ── Stat item ─────────────────────────────────────────────────────────────
  Widget _statItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textLight,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _statDivider() {
    return Container(width: 1, height: 28, color: const Color(0xFFF0E0E4));
  }

  // ── Menu item ─────────────────────────────────────────────────────────────
  Widget _menuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A000000),
              blurRadius: 12,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            // Icon bubble
            Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                color: AppColors.primaryPale,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: 14),
            // Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textLight,
                    ),
                  ),
                ],
              ),
            ),
            // Arrow
            Container(
              width: 28,
              height: 28,
              decoration: const BoxDecoration(
                color: AppColors.primaryPale,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 12,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
