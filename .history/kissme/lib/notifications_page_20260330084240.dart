   import 'package:flutter/material.dart';
import 'services/order_service.dart';

class NotificationPage extends StatefulWidget {
  final String token;
  const NotificationPage({super.key, required this.token});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  late Future<List<dynamic>> _futureNotifications;

  @override
  void initState() {
    super.initState();
    _futureNotifications = _loadNotifications();
  }

  Future<List<dynamic>> _loadNotifications() async {
    final orders = await OrderService.getOrders(widget.token);

    final notifications = orders.map((order) {
      final int orderId = int.tryParse(order["id"].toString()) ?? 0;
      final String status = (order["status"] ?? "pending").toString();
      final String createdAt = (order["created_at"] ?? "").toString();

      return {
        "orderId": orderId,
        "status": status,
        "message": _buildMessage(orderId, status),
        "createdAt": createdAt,
      };
    }).toList();

    notifications.sort((a, b) {
      final aDate =
          DateTime.tryParse(a["createdAt"]?.toString() ?? "") ??
          DateTime.fromMillisecondsSinceEpoch(0);
      final bDate =
          DateTime.tryParse(b["createdAt"]?.toString() ?? "") ??
          DateTime.fromMillisecondsSinceEpoch(0);
      return bDate.compareTo(aDate);
    });

    return notifications;
  }

  String _buildMessage(int orderId, String status) {
    final normalized = status.trim().toLowerCase();

    switch (normalized) {
      case "shipped":
      case "in transit":
      case "in_transit":
        return "Your order #$orderId has been shipped";
      case "completed":
      case "delivered":
        return "Your order #$orderId has been delivered";
      case "cancelled":
        return "Your order #$orderId was cancelled";
      default:
        return "Your order #$orderId is being processed";
    }
  }

  IconData _statusIcon(String status) {
    switch (status.trim().toLowerCase()) {
      case "shipped":
      case "in transit":
      case "in_transit":
        return Icons.local_shipping_rounded;
      case "completed":
      case "delivered":
        return Icons.check_circle_rounded;
      case "cancelled":
        return Icons.cancel_rounded;
      default:
        return Icons.hourglass_bottom_rounded;
    }
  }

  Color _statusColor(String status) {
    switch (status.trim().toLowerCase()) {
      case "shipped":
      case "in transit":
      case "in_transit":
        return const Color(0xFF4E8EDB);
      case "completed":
      case "delivered":
        return const Color(0xFF4FB086);
      case "cancelled":
        return const Color(0xFFD95F5F);
      default:
        return const Color(0xFFE39A36);
    }
  }

  String _relativeTime(String dateString) {
    final date = DateTime.tryParse(dateString);
    if (date == null) return "";

    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 1) return "just now";
    if (diff.inMinutes < 60) return "${diff.inMinutes}m ago";
    if (diff.inHours < 24) return "${diff.inHours}h ago";
    return "${diff.inDays}d ago";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "Order Updates",
          style: TextStyle(
            color: Color(0xFF2D1B1E),
            fontWeight: FontWeight.w800,
          ),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Color(0xFFE8637A),
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _futureNotifications,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFFE8637A)),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  "Failed to load notifications",
                  style: TextStyle(color: Colors.grey.shade700),
                ),
              ),
            );
          }

          final items = snapshot.data ?? [];
          if (items.isEmpty) {
            return const Center(
              child: Text(
                "No order updates yet",
                style: TextStyle(color: Color(0xFF7A5560)),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, index) {
              final item = items[index] as Map<String, dynamic>;
              final color = _statusColor(item["status"].toString());

              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0F000000),
                      blurRadius: 10,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _statusIcon(item["status"].toString()),
                        color: color,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item["message"].toString(),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF2D1B1E),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _relativeTime(item["createdAt"].toString()),
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFFB89AA0),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
