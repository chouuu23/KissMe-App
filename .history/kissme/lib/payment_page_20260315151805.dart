import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:qr_flutter/qr_flutter.dart';
import 'package:lottie/lottie.dart';
import 'homescreen.dart';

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

  String? qrData;
  String? md5;
  bool isPaid = false;

  Timer? timer;

  late AnimationController scanController;
  late Animation<double> scanAnimation;

  @override
  void initState() {
    super.initState();

    generateQR();

    scanController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    scanAnimation = Tween<double>(
      begin: 0,
      end: 220,
    ).animate(scanController);
  }

  /// GENERATE QR FROM BACKEND
  Future<void> generateQR() async {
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
      );

      if (response.statusCode == 201) {

        final data = jsonDecode(response.body);

        setState(() {
          qrData = data["qr"];
          md5 = data["md5"];
        });

        startCheckingPayment();
      }

    } catch (e) {
      debugPrint("QR Error: $e");
    }
  }

  /// CHECK PAYMENT STATUS
  void startCheckingPayment() {

    timer = Timer.periodic(const Duration(seconds: 3), (timer) async {

      if (md5 == null) return;

      try {

        final response = await http.get(
          Uri.parse("http://127.0.0.1:8000/api/bakong/check/$md5/"),
          headers: {
            "Authorization": "Bearer ${widget.token}"
          },
        );

        if (response.statusCode == 200) {

          final data = jsonDecode(response.body);

          if (data["is_paid"] == true || data["raw"] == "PAID") {

            setState(() {
              isPaid = true;
            });

            timer.cancel();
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

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: const Color(0xffF6F6F6),

      appBar: AppBar(
        title: const Text("Payment"),
        centerTitle: true,
        backgroundColor: const Color(0xffE21C23),
      ),

      body: SingleChildScrollView(
        child: Column(
          children: [

            /// HEADER
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 30),
              decoration: const BoxDecoration(
                color: Color(0xffE21C23),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Column(
                children: const [

                  Icon(
                    Icons.qr_code_scanner,
                    color: Colors.white,
                    size: 40,
                  ),

                  SizedBox(height: 10),

                  Text(
                    "Scan. Pay. Done.",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                    ),
                  ),

                ],
              ),
            ),

            const SizedBox(height: 30),

            /// QR CARD
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(22),

              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),

                boxShadow: [
                  BoxShadow(
                    blurRadius: 10,
                    color: Colors.black.withOpacity(0.08),
                    offset: const Offset(0,5),
                  )
                ],
              ),

              child: Column(
                children: [

                  /// QR AREA
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Colors.grey.shade300,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),

                    child: qrData == null
                        ? const Padding(
                            padding: EdgeInsets.all(40),
                            child: CircularProgressIndicator(),
                          )

                        /// SUCCESS STATE
                        : isPaid
                            ? Column(
                                children: [

                                  Lottie.asset(
                                    'assets/animations/success.json',
                                    height: 120,
                                    repeat: false,
                                  ),

                                  const SizedBox(height: 10),

                                  const Text(
                                    "Payment Successful",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green,
                                    ),
                                  )

                                ],
                              )

                        /// QR + SCAN ANIMATION
                        : SizedBox(
                            width: 220,
                            height: 220,

                            child: Stack(
                              children: [

                                Center(
                                  child: QrImageView(
                                    data: qrData!,
                                    size: 220,
                                  ),
                                ),

                                AnimatedBuilder(
                                  animation: scanAnimation,
                                  builder: (context, child) {
                                    return Positioned(
                                      top: scanAnimation.value,
                                      left: 0,
                                      right: 0,
                                      child: Container(
                                        height: 3,
                                        color: const Color(0xffE21C23),
                                      ),
                                    );
                                  },
                                )

                              ],
                            ),
                          ),
                  ),

                  const SizedBox(height: 20),

                  /// MERCHANT
                  const Text(
                    "KissMe Store",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  /// AMOUNT
                  Text(
                    "\$${widget.amount.toStringAsFixed(2)}",
                    style: const TextStyle(
                      fontSize: 24,
                      color: Color(0xffE21C23),
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    "Open ABA Mobile App and scan QR to pay",
                    style: TextStyle(
                      color: Colors.grey,
                    ),
                  ),

                ],
              ),
            ),

            const SizedBox(height: 40),

            /// PAYMENT DONE BUTTON
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),

              child: SizedBox(
                width: double.infinity,
                height: 55,

                child: ElevatedButton(

                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xffE21C23),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),

                  onPressed: () {

                    if (!isPaid) {

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Please complete payment first"),
                        ),
                      );

                      return;
                    }

                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            HomeScreen(token: widget.token),
                      ),
                      (route) => false,
                    );

                  },

                  child: const Text(
                    "Payment Done",
                    style: TextStyle(fontSize: 16),
                  ),

                ),
              ),
            ),

            const SizedBox(height: 30),

          ],
        ),
      ),
    );
  }
}