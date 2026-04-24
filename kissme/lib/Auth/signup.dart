import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'login_page.dart';

// ─── Design Tokens ────────────────────────────────────────────────────────────
class AppColors {
  static const background = Color(0xFFFDF5F5);
  static const surface = Color(0xFFFFFFFF);
  static const primary = Color(0xFFE8637A);
  static const primaryLight = Color(0xFFF5A3B0);
  static const primaryPale = Color(0xFFFCE8EC);
  static const accent = Color(0xFFFF8FA3);
  static const textDark = Color(0xFF2D1B1E);
  static const textMid = Color(0xFF7A5560);
  static const textLight = Color(0xFFB89AA0);
}

// ─── RegisterPage ─────────────────────────────────────────────────────────────
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage>
    with SingleTickerProviderStateMixin {
  final emailCtrl = TextEditingController();
  final nameCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final addressCtrl = TextEditingController();
  final cityCtrl = TextEditingController();
  final countryCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final confirmCtrl = TextEditingController();

  bool loading = false;
  bool _obscurePw = true;
  bool _obscureCfm = true;

  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic));
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    for (final c in [
      emailCtrl,
      nameCtrl,
      phoneCtrl,
      addressCtrl,
      cityCtrl,
      countryCtrl,
      passwordCtrl,
      confirmCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  // ── Register ───────────────────────────────────────────────────────────────
  Future<void> _register() async {
    if (passwordCtrl.text != confirmCtrl.text) {
      _snack("Passwords do not match", isError: true);
      return;
    }

    setState(() => loading = true);

    try {
      final response = await http.post(
        Uri.parse("http://127.0.0.1:8000/api/register/"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": emailCtrl.text,
          "name": nameCtrl.text,
          "phone_number": phoneCtrl.text,
          "address": addressCtrl.text,
          "city": cityCtrl.text,
          "country": countryCtrl.text,
          "password": passwordCtrl.text,
        }),
      );

      if (!mounted) return;

      if (response.statusCode == 201) {
        _snack("Account created successfully 🎉");
        Navigator.pop(context);
      } else {
        _snack("Registration failed. Please try again.", isError: true);
      }
    } catch (e) {
      _snack("Error: $e", isError: true);
    }

    if (mounted) setState(() => loading = false);
  }

  void _snack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: isError ? AppColors.primary : const Color(0xFF5DB996),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Text(msg, style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // ── Background blobs ─────────────────────────────────────────
          Positioned(
            top: -size.width * 0.28,
            right: -size.width * 0.18,
            child: Container(
              width: size.width * 0.72,
              height: size.width * 0.72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.primaryLight.withOpacity(0.30),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -size.width * 0.22,
            left: -size.width * 0.14,
            child: Container(
              width: size.width * 0.60,
              height: size.width * 0.60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.accent.withOpacity(0.20),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // ── Main content ─────────────────────────────────────────────
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 52),

                      // ── Back button ──────────────────────────────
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

                      const SizedBox(height: 30),

                      // ── Logo mark ────────────────────────────────
                      Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.18),
                              blurRadius: 20,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(12),
                        child: Image.asset(
                          'assets/images/Logo1.png',
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.diamond_rounded,
                            color: AppColors.primary,
                            size: 26,
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ── Heading ──────────────────────────────────
                      ShaderMask(
                        shaderCallback: (bounds) => const LinearGradient(
                          colors: [AppColors.primary, AppColors.accent],
                        ).createShader(bounds),
                        child: const Text(
                          "Create your\naccount ✨",
                          style: TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            height: 1.18,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        "It's free — join the KissMe family",
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textLight,
                        ),
                      ),

                      const SizedBox(height: 34),

                      // ── Section: Personal info ────────────────────
                      _sectionLabel("Personal Info", Icons.person_rounded),
                      const SizedBox(height: 12),

                      _field("Full Name", nameCtrl, icon: Icons.badge_rounded),
                      _field(
                        "Email Address",
                        emailCtrl,
                        icon: Icons.email_outlined,
                        keyboard: TextInputType.emailAddress,
                      ),
                      _field(
                        "Phone Number",
                        phoneCtrl,
                        icon: Icons.phone_rounded,
                        keyboard: TextInputType.phone,
                      ),

                      const SizedBox(height: 10),

                      // ── Section: Address ──────────────────────────
                      _sectionLabel(
                        "Delivery Address",
                        Icons.location_on_rounded,
                      ),
                      const SizedBox(height: 12),

                      _field(
                        "Street Address",
                        addressCtrl,
                        icon: Icons.location_on_outlined,
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: _field(
                              "City",
                              cityCtrl,
                              icon: Icons.location_city_rounded,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _field(
                              "Country",
                              countryCtrl,
                              icon: Icons.flag_rounded,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      // ── Section: Security ─────────────────────────
                      _sectionLabel("Security", Icons.lock_rounded),
                      const SizedBox(height: 12),

                      _passwordField(
                        "Password",
                        passwordCtrl,
                        obscure: _obscurePw,
                        onToggle: () =>
                            setState(() => _obscurePw = !_obscurePw),
                      ),
                      _passwordField(
                        "Confirm Password",
                        confirmCtrl,
                        obscure: _obscureCfm,
                        onToggle: () =>
                            setState(() => _obscureCfm = !_obscureCfm),
                      ),

                      // ── Password match indicator ──────────────────
                      if (confirmCtrl.text.isNotEmpty) ...[
                        Row(
                          children: [
                            Icon(
                              passwordCtrl.text == confirmCtrl.text
                                  ? Icons.check_circle_rounded
                                  : Icons.cancel_rounded,
                              size: 14,
                              color: passwordCtrl.text == confirmCtrl.text
                                  ? const Color(0xFF5DB996)
                                  : AppColors.primary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              passwordCtrl.text == confirmCtrl.text
                                  ? "Passwords match"
                                  : "Passwords do not match",
                              style: TextStyle(
                                fontSize: 11,
                                color: passwordCtrl.text == confirmCtrl.text
                                    ? const Color(0xFF5DB996)
                                    : AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                      ],

                      const SizedBox(height: 28),

                      // ── Register button ───────────────────────────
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
                          onPressed: loading ? null : _register,
                          child: Ink(
                            decoration: BoxDecoration(
                              gradient: loading
                                  ? const LinearGradient(
                                      colors: [
                                        Color(0xFFCCCCCC),
                                        Color(0xFFBBBBBB),
                                      ],
                                    )
                                  : const LinearGradient(
                                      colors: [
                                        AppColors.primary,
                                        AppColors.accent,
                                      ],
                                    ),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: loading
                                  ? []
                                  : [
                                      BoxShadow(
                                        color: AppColors.primary.withOpacity(
                                          0.35,
                                        ),
                                        blurRadius: 16,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                            ),
                            child: Center(
                              child: loading
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2.5,
                                      ),
                                    )
                                  : const Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.person_add_rounded,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                        SizedBox(width: 10),
                                        Text(
                                          "Create Account",
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 0.4,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // ── Already have account ──────────────────────
                      Center(
                        child: RichText(
                          text: TextSpan(
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textLight,
                            ),
                            children: [
                              const TextSpan(text: "Already have an account? "),
                              WidgetSpan(
                                child: GestureDetector(
                                  onTap: () {
                                    Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => const LoginScreen(),
                                      ),
                                    );
                                  },
                                  child: const Text(
                                    "Log in",
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 48),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Section label ─────────────────────────────────────────────────────────
  Widget _sectionLabel(String title, IconData icon) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 16,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Icon(icon, size: 15, color: AppColors.primary),
        const SizedBox(width: 6),
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: AppColors.textDark,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }

  // ── Regular field ─────────────────────────────────────────────────────────
  Widget _field(
    String label,
    TextEditingController ctrl, {
    IconData? icon,
    TextInputType keyboard = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: ctrl,
        keyboardType: keyboard,
        style: const TextStyle(fontSize: 13, color: AppColors.textDark),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(fontSize: 12, color: AppColors.textLight),
          prefixIcon: icon != null
              ? Icon(icon, size: 17, color: AppColors.primaryLight)
              : null,
          filled: true,
          fillColor: AppColors.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFF0E0E4), width: 1.2),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: AppColors.primaryLight,
              width: 1.5,
            ),
          ),
          contentPadding: const EdgeInsets.symmetric(
            vertical: 13,
            horizontal: 14,
          ),
        ),
      ),
    );
  }

  // ── Password field ────────────────────────────────────────────────────────
  Widget _passwordField(
    String label,
    TextEditingController ctrl, {
    required bool obscure,
    required VoidCallback onToggle,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: ctrl,
        obscureText: obscure,
        onChanged: (_) => setState(() {}),
        style: const TextStyle(fontSize: 13, color: AppColors.textDark),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(fontSize: 12, color: AppColors.textLight),
          prefixIcon: const Icon(
            Icons.lock_outline_rounded,
            size: 17,
            color: AppColors.primaryLight,
          ),
          suffixIcon: GestureDetector(
            onTap: onToggle,
            child: Icon(
              obscure ? Icons.visibility_off_rounded : Icons.visibility_rounded,
              size: 17,
              color: AppColors.primaryLight,
            ),
          ),
          filled: true,
          fillColor: AppColors.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFF0E0E4), width: 1.2),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: AppColors.primaryLight,
              width: 1.5,
            ),
          ),
          contentPadding: const EdgeInsets.symmetric(
            vertical: 13,
            horizontal: 14,
          ),
        ),
      ),
    );
  }
}
