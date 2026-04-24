import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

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
}

// ─── Status helpers ───────────────────────────────────────────────────────────
Color _statusColor(String s) {
  switch (s.toLowerCase()) {
    case "paid":
    case "completed": return const Color(0xFF5DB996);
    case "pending":   return const Color(0xFFE8A23A);
    case "failed":    return const Color(0xFFE05C5C);
    default:          return AppColors.textLight;
  }
}

Color _statusPale(String s) {
  switch (s.toLowerCase()) {
    case "paid":
    case "completed": return const Color(0xFFE8F8F2);
    case "pending":   return const Color(0xFFFFF4E5);
    case "failed":    return const Color(0xFFFDECEC);
    default:          return AppColors.primaryPale;
  }
}

IconData _statusIcon(String s) {
  switch (s.toLowerCase()) {
    case "paid":
    case "completed": return Icons.check_circle_rounded;
    case "pending":   return Icons.hourglass_bottom_rounded;
    case "failed":    return Icons.cancel_rounded;
    default:          return Icons.info_rounded;
  }
}

String _statusLabel(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

// ─── PaymentHistoryPage ───────────────────────────────────────────────────────
class PaymentHistoryPage extends StatefulWidget {
  final String token;
  const PaymentHistoryPage({super.key, required this.token});

  @override
  State<PaymentHistoryPage> createState() => _PaymentHistoryPageState();
}

class _PaymentHistoryPageState extends State<PaymentHistoryPage> {
  late Future<List<dynamic>> futurePayments;

  @override
  void initState() {
    super.initState();
    futurePayments = _fetchPayments();
  }

  Future<List<dynamic>> _fetchPayments() async {
    final response = await http.get(
      Uri.parse("http://127.0.0.1:8000/api/payments/"),
      headers: {"Authorization": "Bearer ${widget.token}"},
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception("Failed to load payment history");
  }

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [

            // ── Top bar ────────────────────────────────────────────────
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
                          "Payment History",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textDark,
                            letterSpacing: 0.3,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          "All your transactions in one place",
                          style: TextStyle(
                              fontSize: 11, color: AppColors.textLight),
                        ),
                      ],
                    ),
                  ),
                  // Credit card icon
                  Container(
                    width: 40, height: 40,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryPale,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.credit_card_rounded,
                        size: 18, color: AppColors.primary),
                  ),
                ],
              ),
            ),

            // ── List ───────────────────────────────────────────────────
            Expanded(
              child: FutureBuilder<List<dynamic>>(
                future: futurePayments,
                builder: (context, snapshot) {

                  // Loading
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                          color: AppColors.primary, strokeWidth: 2),
                    );
                  }

                  // Error
                  if (snapshot.hasError) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 72, height: 72,
                            decoration: const BoxDecoration(
                              color: AppColors.primaryPale,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.error_outline_rounded,
                                color: AppColors.primary, size: 32),
                          ),
                          const SizedBox(height: 12),
                          const Text("Error loading payments",
                              style: TextStyle(
                                  color: AppColors.textMid, fontSize: 13)),
                        ],
                      ),
                    );
                  }

                  final payments = snapshot.data!;

                  // Empty
                  if (payments.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 90, height: 90,
                            decoration: const BoxDecoration(
                              color: AppColors.primaryPale,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.receipt_rounded,
                                color: AppColors.primary, size: 40),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            "No payments yet",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            "Your transaction history will appear here",
                            style: TextStyle(
                                fontSize: 13, color: AppColors.textLight),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                    itemCount: payments.length,
                    itemBuilder: (_, i) => _paymentCard(payments[i]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Payment card ──────────────────────────────────────────────────────────
  Widget _paymentCard(Map payment) {
    final String status = payment["status"] ?? "pending";
    final String date   = (payment["paid_at"] ?? "-").toString().split("T")[0];

    return GestureDetector(
      onTap: () => _showPaymentDetails(payment),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0F000000),
              blurRadius: 14,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [

            // ── Card header ────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              decoration: BoxDecoration(
                color: _statusPale(status),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: _statusColor(status).withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(_statusIcon(status),
                        size: 20, color: _statusColor(status)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          payment["description"] ?? "Payment",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                            color: AppColors.textDark,
                          ),
                        ),
                        Text(
                          date,
                          style: const TextStyle(
                              fontSize: 11, color: AppColors.textLight),
                        ),
                      ],
                    ),
                  ),
                  // Status badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: _statusColor(status),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _statusLabel(status),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Card body ──────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              child: Row(
                children: [

                  // Method pill
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.primaryPale,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.qr_code_rounded,
                            size: 13, color: AppColors.primary),
                        SizedBox(width: 5),
                        Text(
                          "Bakong",
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Order ID pill
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      "ORD${payment["order_id"]}",
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMid,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  const Spacer(),

                  // Amount
                  Text(
                    "\$${payment["amount"]}",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.arrow_forward_ios_rounded,
                      size: 12, color: AppColors.primaryLight),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Payment detail sheet ──────────────────────────────────────────────────
  void _showPaymentDetails(Map payment) {
    final String status = payment["status"] ?? "pending";
    final String date   = (payment["paid_at"] ?? "-").toString().split("T")[0];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // Drag handle
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8D0D4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Title row
            Row(
              children: [
                Container(
                  width: 46, height: 46,
                  decoration: BoxDecoration(
                    color: _statusPale(status),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(_statusIcon(status),
                      color: _statusColor(status), size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Payment Details",
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDark,
                        ),
                      ),
                      Text(
                        _statusLabel(status),
                        style: TextStyle(
                          fontSize: 12,
                          color: _statusColor(status),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Amount banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.accent],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x30E8637A),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Text(
                    "Amount Paid",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "\$${payment["amount"]}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Detail rows card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _detailRow(Icons.tag_rounded,
                      "Payment ID", "#${payment["id"]}"),
                  _divider(),
                  _detailRow(Icons.shopping_bag_outlined,
                      "Order ID", "ORD${payment["order_id"]}"),
                  _divider(),
                  _detailRow(Icons.qr_code_rounded,
                      "Method", "Bakong"),
                  _divider(),
                  _detailRow(Icons.calendar_today_rounded,
                      "Date", date),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Close button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () => Navigator.pop(context),
                child: Ink(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.accent],
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Center(
                    child: Text(
                      "Close",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Icon(icon, size: 15, color: AppColors.primaryLight),
          const SizedBox(width: 10),
          Text(label,
              style: const TextStyle(
                  fontSize: 12, color: AppColors.textLight)),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() =>
      Container(height: 1, color: const Color(0xFFF0E0E4));
}