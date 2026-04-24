import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'welcome.dart';
import 'homescreen.dart';
import 'services/auth_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const AUBApp());
}

class AUBApp extends StatelessWidget {
  const AUBApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFE8637A)),
        fontFamily: 'KhmerMool1',
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: SmoothPageTransitionsBuilder(),
            TargetPlatform.iOS: SmoothPageTransitionsBuilder(),
            TargetPlatform.linux: SmoothPageTransitionsBuilder(),
            TargetPlatform.macOS: SmoothPageTransitionsBuilder(),
            TargetPlatform.windows: SmoothPageTransitionsBuilder(),
            TargetPlatform.fuchsia: SmoothPageTransitionsBuilder(),
          },
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

class SmoothPageTransitionsBuilder extends PageTransitionsBuilder {
  const SmoothPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );

    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.03, 0),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}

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

// ─── Splash Screen ────────────────────────────────────────────────────────────
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // ── Controllers ─────────────────────────────────────────────────────────
  late AnimationController _logoController;
  late AnimationController _textController;
  late AnimationController _dotsController;
  late AnimationController _bgController;

  // ── Animations ───────────────────────────────────────────────────────────
  late Animation<double> _logoScale;
  late Animation<double> _logoOpacity;
  late Animation<double> _textOpacity;
  late Animation<Offset> _textSlide;
  late Animation<double> _taglineOpacity;
  late Animation<Offset> _taglineSlide;
  late Animation<double> _bgScale;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _startSequence();
  }

  void _setupAnimations() {
    // Background bloom
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _bgScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _bgController, curve: Curves.easeOutCubic),
    );

    // Logo pop
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _logoScale = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.elasticOut),
    );
    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
      ),
    );

    // Brand text slide up
    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _textOpacity = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _textController, curve: Curves.easeOut));
    _textSlide = Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero)
        .animate(
          CurvedAnimation(parent: _textController, curve: Curves.easeOutCubic),
        );
    _taglineOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _textController,
        curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
      ),
    );
    _taglineSlide = Tween<Offset>(begin: const Offset(0, 0.8), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _textController,
            curve: const Interval(0.3, 1.0, curve: Curves.easeOutCubic),
          ),
        );

    // Dots pulse
    _dotsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  void _startSequence() async {
    // 1. Background blooms
    _bgController.forward();
    await Future.delayed(const Duration(milliseconds: 300));

    // 2. Logo pops in
    _logoController.forward();
    await Future.delayed(const Duration(milliseconds: 500));

    // 3. Text slides up
    _textController.forward();
    await Future.delayed(const Duration(milliseconds: 1800));

    // 4. Navigate
    if (!mounted) return;
    final isLoggedIn = await AuthService.isUserLoggedIn();
    if (!mounted) return;

    if (isLoggedIn) {
      final token = await AuthService.getAccessToken();
      Navigator.pushReplacement(context, _fadeRoute(HomeScreen(token: token)));
    } else {
      Navigator.pushReplacement(context, _fadeRoute(const WelcomeScreen()));
    }
  }

  PageRoute _fadeRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (_, __, ___) => page,
      transitionDuration: const Duration(milliseconds: 500),
      transitionsBuilder: (_, animation, __, child) =>
          FadeTransition(opacity: animation, child: child),
    );
  }

  @override
  void dispose() {
    _logoController.dispose();
    _textController.dispose();
    _dotsController.dispose();
    _bgController.dispose();
    super.dispose();
  }

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // ── Decorative background blobs ────────────────────────────
          AnimatedBuilder(
            animation: _bgScale,
            builder: (_, __) => Stack(
              children: [
                // Top-right blob
                Positioned(
                  top: -size.width * 0.3,
                  right: -size.width * 0.2,
                  child: Transform.scale(
                    scale: _bgScale.value,
                    child: Container(
                      width: size.width * 0.8,
                      height: size.width * 0.8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AppColors.primaryLight.withOpacity(0.35),
                            AppColors.primaryPale.withOpacity(0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Bottom-left blob
                Positioned(
                  bottom: -size.width * 0.25,
                  left: -size.width * 0.15,
                  child: Transform.scale(
                    scale: _bgScale.value,
                    child: Container(
                      width: size.width * 0.7,
                      height: size.width * 0.7,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AppColors.accent.withOpacity(0.25),
                            AppColors.primaryPale.withOpacity(0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Center glow ring (behind logo)
                Positioned(
                  top: size.height * 0.28,
                  left: size.width / 2 - size.width * 0.28,
                  child: Transform.scale(
                    scale: _bgScale.value,
                    child: Container(
                      width: size.width * 0.56,
                      height: size.width * 0.56,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AppColors.primaryPale.withOpacity(0.7),
                            AppColors.background.withOpacity(0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Small floating dots decoration ─────────────────────────
          ..._floatingDots(size),

          // ── Main content ───────────────────────────────────────────
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ── Logo ──────────────────────────────────────────────
                AnimatedBuilder(
                  animation: _logoController,
                  builder: (_, child) => Opacity(
                    opacity: _logoOpacity.value,
                    child: Transform.scale(
                      scale: _logoScale.value,
                      child: child,
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Outer glow ring
                      Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              AppColors.primaryLight.withOpacity(0.3),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                      // Gradient stroke ring
                      Container(
                        width: 132,
                        height: 132,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const SweepGradient(
                            colors: [
                              AppColors.primary,
                              AppColors.accent,
                              AppColors.primaryLight,
                              AppColors.primary,
                            ],
                            stops: [0.0, 0.35, 0.7, 1.0],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.20),
                              blurRadius: 24,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Container(
                          margin: const EdgeInsets.all(2.2),
                          decoration: const BoxDecoration(
                            color: AppColors.surface,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      // White card behind logo
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.22),
                              blurRadius: 34,
                              offset: const Offset(0, 12),
                            ),
                            BoxShadow(
                              color: AppColors.primaryLight.withOpacity(0.12),
                              blurRadius: 60,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(20),
                        child: Image.asset(
                          'assets/images/Logo1.png',
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => Stack(
                            alignment: Alignment.center,
                            children: const [
                              Icon(
                                Icons.brightness_1_rounded,
                                size: 64,
                                color: AppColors.primaryPale,
                              ),
                              Icon(
                                Icons.diamond_rounded,
                                size: 44,
                                color: AppColors.primary,
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Small sparkle accent
                      Positioned(
                        top: 22,
                        right: 24,
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withOpacity(0.16),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.auto_awesome_rounded,
                            size: 12,
                            color: AppColors.accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // ── Brand name ────────────────────────────────────────
                AnimatedBuilder(
                  animation: _textController,
                  builder: (_, child) => FadeTransition(
                    opacity: _textOpacity,
                    child: SlideTransition(position: _textSlide, child: child),
                  ),
                  child: ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(
                      colors: [AppColors.primary, AppColors.accent],
                    ).createShader(bounds),
                    child: const Text(
                      "KissMe",
                      style: TextStyle(
                        fontSize: 38,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // ── Tagline ───────────────────────────────────────────
                AnimatedBuilder(
                  animation: _textController,
                  builder: (_, child) => FadeTransition(
                    opacity: _taglineOpacity,
                    child: SlideTransition(
                      position: _taglineSlide,
                      child: child,
                    ),
                  ),
                  child: const Text(
                    "Jewellery that speaks your heart 💕",
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textLight,
                      letterSpacing: 0.3,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),

                const SizedBox(height: 60),

                // ── Animated loading dots ─────────────────────────────
                AnimatedBuilder(
                  animation: _dotsController,
                  builder: (_, __) => Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(3, (i) {
                      final delay = i / 3;
                      final t = (_dotsController.value - delay).clamp(0.0, 1.0);
                      final curve = (t < 0.5)
                          ? Curves.easeOut.transform(t * 2)
                          : 1.0 - Curves.easeIn.transform((t - 0.5) * 2);
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: 8 + curve * 4,
                        height: 8 + curve * 4,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color.lerp(
                            AppColors.primaryLight,
                            AppColors.primary,
                            curve,
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),

          // ── Bottom brand watermark ─────────────────────────────────
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: AnimatedBuilder(
              animation: _textController,
              builder: (_, child) =>
                  FadeTransition(opacity: _taglineOpacity, child: child),
              child: const Center(
                child: Text(
                  "Made with ♥ in Cambodia",
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textLight,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Floating accent dots ──────────────────────────────────────────────────
  List<Widget> _floatingDots(Size size) {
    final dots = [
      _DotConfig(0.08, 0.14, 10, AppColors.primaryLight, 0.5),
      _DotConfig(0.82, 0.10, 7, AppColors.accent, 0.4),
      _DotConfig(0.15, 0.72, 8, AppColors.primaryLight, 0.35),
      _DotConfig(0.88, 0.65, 12, AppColors.primaryPale, 0.6),
      _DotConfig(0.50, 0.88, 6, AppColors.accent, 0.3),
      _DotConfig(0.72, 0.30, 5, AppColors.primaryLight, 0.45),
    ];

    return dots.map((d) {
      return Positioned(
        left: d.x * size.width,
        top: d.y * size.height,
        child: AnimatedBuilder(
          animation: _bgController,
          builder: (_, __) => Opacity(
            opacity: _bgScale.value * d.opacity,
            child: Container(
              width: d.size,
              height: d.size,
              decoration: BoxDecoration(color: d.color, shape: BoxShape.circle),
            ),
          ),
        ),
      );
    }).toList();
  }
}

class _DotConfig {
  final double x, y, size, opacity;
  final Color color;
  const _DotConfig(this.x, this.y, this.size, this.color, this.opacity);
}
