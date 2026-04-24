import 'package:flutter/material.dart';
import '../services/order_service.dart';

class OrderHistoryPage extends StatefulWidget {

  final String token;

  const OrderHistoryPage({
    super.key,
    required this.token
  });

  @override
  State<OrderHistoryPage> createState() => _OrderHistoryPageState();
}

class _OrderHistoryPageState extends State<OrderHistoryPage> {

  late Future<List<dynamic>> futureOrders;

  String selectedFilter = "all";

  @override
  void initState() {
    super.initState();
    futureOrders = OrderService.getOrders(widget.token);
  }

  Color getStatusColor(String status) {
    switch (status) {
      case "completed":
        return Colors.green;
      case "shipped":
        return Colors.blue;
      case "pending":
        return Colors.orange;
      case "cancelled":
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData getStatusIcon(String status) {
    switch (status) {
      case "completed":
        return Icons.check_circle;
      case "shipped":
        return Icons.local_shipping;
      case "pending":
        return Icons.hourglass_bottom;
      case "cancelled":
        return Icons.cancel;
      default:
        return Icons.info;
    }
  }

  String getStatusLabel(String status) {

    switch (status) {

      case "pending":
        return "Processing";

      case "shipped":
        return "In Transit";

      case "completed":
        return "Delivered";

      case "cancelled":
        return "Cancelled";

      default:
        return status;
    }
  }

  List<dynamic> filterOrders(List orders) {

    if (selectedFilter == "all") return orders;

    return orders.where((o) => o["status"] == selectedFilter).toList();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xFFD8C3C3),

      body: SafeArea(
        child: Column(
          children: [

            /// HEADER
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              child: Row(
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
                        "Order History",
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
            ),

            /// FILTERS
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [

                  buildFilter("All", "all"),
                  const SizedBox(width: 10),

                  buildFilter("Processing", "pending"),
                  const SizedBox(width: 10),

                  buildFilter("In Transit", "shipped"),
                  const SizedBox(width: 10),

                  buildFilter("Delivered", "completed"),
                  const SizedBox(width: 10),

                  buildFilter("Cancelled", "cancelled"),
                ],
              ),
            ),

            const SizedBox(height: 20),

            /// ORDERS
            Expanded(
              child: FutureBuilder<List<dynamic>>(

                future: futureOrders,

                builder: (context, snapshot) {

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Text("Error: ${snapshot.error}"),
                    );
                  }

                  final orders = filterOrders(snapshot.data ?? []);

                  if (orders.isEmpty) {
                    return const Center(child: Text("No orders found"));
                  }

                  return ListView.builder(

                    padding: const EdgeInsets.symmetric(horizontal: 18),

                    itemCount: orders.length,

                    itemBuilder: (context, index) {

                      final order = orders[index];

                      return buildOrderCard(order);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildFilter(String label, String value) {

    bool selected = selectedFilter == value;

    return FilterChip(

      label: Text(label),

      selected: selected,

      onSelected: (val) {
        setState(() {
          selectedFilter = value;
        });
      },

      backgroundColor: Colors.white70,

      selectedColor: Colors.redAccent,

      labelStyle: TextStyle(
        color: selected ? Colors.white : Colors.black,
      ),
    );
  }

  Widget buildOrderCard(dynamic order) {

    final total = double.parse(order["total"]);

    return GestureDetector(

      onTap: () {
        showOrderDetails(order);
      },

      child: Container(

        margin: const EdgeInsets.only(bottom: 12),

        padding: const EdgeInsets.all(14),

        decoration: BoxDecoration(
          color: Colors.white70,
          borderRadius: BorderRadius.circular(12),
        ),

        child: Column(

          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            Row(

              mainAxisAlignment: MainAxisAlignment.spaceBetween,

              children: [

                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Text(
                      "ORD${order["id"]}",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      order["created_at"].toString().split("T")[0],
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),

                Container(

                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),

                  decoration: BoxDecoration(
                    color: getStatusColor(order["status"]).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),

                  child: Row(

                    children: [

                      Icon(
                        getStatusIcon(order["status"]),
                        size: 14,
                        color: getStatusColor(order["status"]),
                      ),

                      const SizedBox(width: 6),

                      Text(
                        getStatusLabel(order["status"]),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: getStatusColor(order["status"]),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const Divider(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [

                const Text(
                  "Total",
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.black54,
                  ),
                ),

                Text(
                  "\$${total.toStringAsFixed(2)}",
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void showOrderDetails(dynamic order) {

    final total = double.parse(order["total"]);

    showModalBottomSheet(

      context: context,

      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),

      builder: (context) {

        return Padding(

          padding: const EdgeInsets.all(20),

          child: Column(

            mainAxisSize: MainAxisSize.min,

            crossAxisAlignment: CrossAxisAlignment.start,

            children: [

              const Text(
                "Order Details",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              detailRow("Order ID", "ORD${order["id"]}"),
              detailRow("Status", getStatusLabel(order["status"])),
              detailRow("Address", order["address"]),
              detailRow("Phone", order["phone"]),

              const Divider(),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [

                  const Text(
                    "Total",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Text(
                    "\$${total.toStringAsFixed(2)}",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.redAccent,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(

                  onPressed: () {
                    Navigator.pop(context);
                  },

                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                  ),

                  child: const Text(
                    "Close",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              )
            ],
          ),
        );
      },
    );
  }

  Widget detailRow(String label, String value) {

    return Padding(

      padding: const EdgeInsets.only(bottom: 10),

      child: Row(

        mainAxisAlignment: MainAxisAlignment.spaceBetween,

        children: [

          Text(
            label,
            style: const TextStyle(color: Colors.black54),
          ),

          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}