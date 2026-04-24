import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:qr_flutter/qr_flutter.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter/services.dart';
import 'homescreen.dart';

// ─── Design Tokens ────────────────────────────────────────────────────────────
class AppColors {
  static const background   = Color(0xFFFDF5F5);
  static const surface      = Color(0xFFFFFFFF);
  static const cardSurface  = Color(0xFFFFF0F0);
  static const primary      = Color(0xFFE8637A);
  static const primaryLight = Color(0xFFF5A3B0);
  static const primaryPale  = Color(0xFFFCE8EC);
  static const accent       = Color(0xFFFF8FA3);
  static const textDark     = Color(0xFF2D1B1E);
  static const textMid      = Color(0xFF7A5560);
  static const textLight    = Color(0xFFB89AA0);
  static const gold         = Color(0xFFE8B84B);
  static const green        = Color(0xFF5DB996);
  static const greenPale    = Color(0xFFE8F8F2);
}

// ─── PaymentPage ──────────────────────────────────────────────────────────────
class PaymentPage extends StatefulWidget {
  final String token;
  final double amount;

  const PaymentPage({
    super.key,
    required this.token,
    required this.amount,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage>
    with SingleTickerProviderStateMixin {

  static const String _successAnimationAsset =
      'assets/animations/Congratulation.json';

  String? qrData;
  String? md5;
  bool isPaid = false;
  String? errorMessage;
  Timer? timer;
  late final DateTime _createdAt;
  late final String _orderRef;

  late AnimationController scanController;
  late Animation<double> scanAnimation;

  @override
  void initState() {
    super.initState();
    _createdAt = DateTime.now();
    _orderRef = 'KM${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}';
    _generateQR();

    scanController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    scanAnimation = Tween<double>(begin: 0, end: 220).animate(
      CurvedAnimation(parent: scanController, curve: Curves.easeInOut),
    );
  }

  // ── Generate QR ────────────────────────────────────────────────────────────
  Future<void> _generateQR() async {
    setState(() {
      errorMessage = null;
      qrData = null;
      md5 = null;
    });

    try {
      final response = await http.post(
        Uri.parse("http://127.0.0.1:8000/api/bakong/generate/"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer ${widget.token}",
        },
        body: jsonEncode({
          "amount": widget.amount,
          "currency": "KHR",
          "bill_number": "INV${DateTime.now().millisecondsSinceEpoch}",
        }),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        setState(() {
          qrData = data["qr"];
          md5 = data["md5"];
        });
        _startChecking();
      } else if (response.statusCode >= 400) {
        final errorData = jsonDecode(response.body);
        setState(() {
          errorMessage = errorData["detail"] ?? "Failed to generate QR code. Please try again.";
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = "Network error: ${e.toString()}";
      });
      debugPrint("QR Error: $e");
    }
  }

  // ── Poll payment status ─────────────────────────────────────────────────────
  void _startChecking() {
    timer = Timer.periodic(const Duration(seconds: 3), (t) async {
      if (md5 == null) return;
      try {
        final response = await http.get(
          Uri.parse("http://127.0.0.1:8000/api/bakong/check/$md5/"),
          headers: {"Authorization": "Bearer ${widget.token}"},
        );
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          if (data["is_paid"] == true || data["raw"] == "PAID") {
            setState(() => isPaid = true);
            t.cancel();
          }
        }
      } catch (e) {
        debugPrint("Payment check error: $e");
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    scanController.dispose();
    super.dispose();
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [

            // ── Top bar ──────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius:
                    BorderRadius.vertical(bottom: Radius.circular(28)),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x12000000),
                    blurRadius: 16,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 40, height: 40,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryPale,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.arrow_back_ios_new_rounded,
                          size: 16, color: AppColors.primary),
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Payment",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textDark,
                            letterSpacing: 0.3,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          "Scan to complete your order",
                          style: TextStyle(
                              fontSize: 11, color: AppColors.textLight),
                        ),
                      ],
                    ),
                  ),
                  // Lock icon – trust signal
                  _statusChip(),
                ],
              ),
            ),

            // ── Scrollable body ──────────────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                child: Column(
                  children: [

                    // ── Amount pill ────────────────────────────────────
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 28, vertical: 14),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.primary, AppColors.accent],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x35E8637A),
                            blurRadius: 16,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          const Text(
                            "Total Amount",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                              letterSpacing: 0.3,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "\$${widget.amount.toStringAsFixed(2)}",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 3),
                          const Text(
                            "USD • Secured by Bakong",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // ── QR card ────────────────────────────────────────
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x0F000000),
                            blurRadius: 20,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [

                          // Merchant name
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 32, height: 32,
                                decoration: const BoxDecoration(
                                  color: AppColors.primaryPale,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.storefront_rounded,
                                    size: 16, color: AppColors.primary),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                "KissMe Store",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textDark,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),

                          // ── QR / loading / success area ──────────────
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 280),
                            width: 240,
                            height: isPaid ? 270 : 240,
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isPaid
                                    ? AppColors.green
                                    : AppColors.primaryLight,
                                width: 2,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 350),
                                switchInCurve: Curves.easeOut,
                                switchOutCurve: Curves.easeIn,
                                child: _qrContent(),
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),

                          // Instruction & Refresh button
                          if (!isPaid) ...[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 10),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryPale,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: const [
                                        Icon(Icons.info_outline_rounded,
                                            size: 15, color: AppColors.primary),
                                        SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            "Open ABA / Wing app & scan to pay",
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: AppColors.primary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                GestureDetector(
                                  onTap: _generateQR,
                                  child: Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryPale,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                        Icons.refresh_rounded,
                                        size: 18,
                                        color: AppColors.primary),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // ── Steps card ─────────────────────────────────────
                    if (!isPaid)
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x0A000000),
                              blurRadius: 14,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "How to pay",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 14),
                            _step("1", "Open your ABA or Wing mobile app"),
                            _step("2", "Tap on Scan QR code"),
                            _step("3", "Point camera at the QR above"),
                            _step("4", "Confirm & complete the payment"),
                          ],
                        ),
                      ),

                    const SizedBox(height: 28),

                    // ── CTA button ─────────────────────────────────────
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
                        onPressed: () {
                          if (!isPaid) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: AppColors.primary,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                content: const Text(
                                  "Please complete the payment first 💳",
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            );
                            return;
                          }
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  HomeScreen(token: widget.token),
                            ),
                            (route) => false,
                          );
                        },
                        child: Ink(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: isPaid
                                  ? [AppColors.green, const Color(0xFF7ECFB3)]
                                  : [AppColors.primary, AppColors.accent],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: isPaid
                                    ? const Color(0x305DB996)
                                    : const Color(0x35E8637A),
                                blurRadius: 14,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  isPaid
                                      ? Icons.check_circle_rounded
                                      : Icons.payment_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  isPaid ? "Back to Home" : "I've Paid",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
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
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── QR content switcher ───────────────────────────────────────────────────
  Widget _qrContent() {
    // Error state
    if (errorMessage != null) {
      return Center(
        key: const ValueKey('error-state'),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: const Color(0xFFFFEBEE),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.error_outline_rounded,
                  size: 28, color: Color(0xFFD32F2F)),
            ),
            const SizedBox(height: 12),
            Text(
              "QR Generation Failed",
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textLight,
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: _generateQR,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.refresh_rounded,
                        size: 14, color: Colors.white),
                    SizedBox(width: 6),
                    Text(
                      "Retry",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Loading
    if (qrData == null) {
      return const Center(
        key: ValueKey('loading-state'),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
                color: AppColors.primary, strokeWidth: 2),
            SizedBox(height: 14),
            Text(
              "Generating QR…",
              style: TextStyle(
                  fontSize: 12, color: AppColors.textLight),
            ),
          ],
        ),
      );
    }

    // Success
    if (isPaid) {
      return FutureBuilder<String>(
        key: const ValueKey('paid-state'),
        future: rootBundle.loadString(_successAnimationAsset),
        builder: (context, snapshot) {
          final hasAnimation = snapshot.connectionState == ConnectionState.done &&
              !snapshot.hasError &&
              snapshot.data != null &&
              snapshot.data!.isNotEmpty;

          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (hasAnimation)
                Lottie.asset(
                  _successAnimationAsset,
                  height: 90,
                  repeat: false,
                )
              else
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    color: AppColors.greenPale,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.green,
                    size: 50,
                  ),
                ),
              const SizedBox(height: 8),
              const Text(
                "Payment Successful!",
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.green,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                "Thank you for your order",
                style: TextStyle(
                    fontSize: 12, color: AppColors.textLight),
              ),
              const SizedBox(height: 10),
              _miniReceipt(),
            ],
          );
        },
      );
    }

    // QR with scan line
    return Stack(
      key: const ValueKey('qr-state'),
      children: [
        Center(
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: QrImageView(
              data: qrData!,
              size: 210,
              eyeStyle: const QrEyeStyle(
                eyeShape: QrEyeShape.square,
                color: AppColors.textDark,
              ),
              dataModuleStyle: const QrDataModuleStyle(
                dataModuleShape: QrDataModuleShape.square,
                color: AppColors.textDark,
              ),
            ),
          ),
        ),
        // Animated scan line
        AnimatedBuilder(
          animation: scanAnimation,
          builder: (_, child) => Positioned(
            top: scanAnimation.value,
            left: 10,
            right: 10,
            child: Container(
              height: 2.5,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Colors.transparent,
                    AppColors.primary,
                    Colors.transparent,
                  ],
                ),
                borderRadius: BorderRadius.circular(2),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x55E8637A),
                    blurRadius: 6,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _statusChip() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOut,
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: isPaid ? AppColors.greenPale : AppColors.primaryPale,
        shape: BoxShape.circle,
      ),
      child: Icon(
        isPaid ? Icons.verified_rounded : Icons.lock_rounded,
        size: 19,
        color: isPaid ? AppColors.green : AppColors.primary,
      ),
    );
  }

  Widget _miniReceipt() {
    final paidTime = DateTime.now();
    final created =
        '${_createdAt.hour.toString().padLeft(2, '0')}:${_createdAt.minute.toString().padLeft(2, '0')}';
    final completed =
        '${paidTime.hour.toString().padLeft(2, '0')}:${paidTime.minute.toString().padLeft(2, '0')}';

    return Container(
      width: 196,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD7F1E7)),
      ),
      child: Column(
        children: [
          _receiptRow('Ref', _orderRef),
          const SizedBox(height: 6),
          _receiptRow('Started', created),
          const SizedBox(height: 6),
          _receiptRow('Paid', completed),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 7),
            child: Divider(height: 1, color: Color(0xFFE9EFED)),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total',
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.textLight,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '\$${widget.amount.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.green,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _receiptRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textLight,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textMid,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  // ── Step widget ───────────────────────────────────────────────────────────
  Widget _step(String number, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 26, height: 26,
            decoration: const BoxDecoration(
              color: AppColors.primaryPale,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                number,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textMid,
            ),
          ),
        ],
      ),
    );
  }
}