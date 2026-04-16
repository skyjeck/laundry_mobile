import 'package:flutter/material.dart';
import 'package:freshclean/api/dashboard_api.dart';
import 'package:freshclean/api/session_manager.dart';
import 'package:freshclean/screens/widget/timeline.dart';

class OrderDetailsScreen extends StatefulWidget {
  final String orderId;
  const OrderDetailsScreen({super.key, required this.orderId});

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  bool isLoading = true;
  Map<String, dynamic>? orderData;
  List<dynamic> historyData = [];

  @override
  void initState() {
    super.initState();
    _fetchTrackingDetails();
  }

  void _fetchTrackingDetails() async {
    setState(() => isLoading = true);

    final user = await SessionManager.getUser();
    final userId = user != null ? (user['id'] ?? user['user_id']).toString() : "";

    final response = await DashboardApi.trackOrder(widget.orderId, userId);

    if (mounted) {
      if (response['success'] == true) {
        setState(() {
          orderData = response['order'];
          historyData = response['history'] ?? [];
          isLoading = false;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response['message'] ?? 'Failed to load tracking')),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: Text("Order #${widget.orderId}", style: const TextStyle(color: Colors.black)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                /// HEADER
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Order #${widget.orderId}",
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          orderData?['service_name'] ?? "General Service",
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        (orderData?['status'] ?? 'unknown').toString().toUpperCase(),
                        style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                /// TIMELINE CARD
                if (historyData.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Column(
                      children: List.generate(historyData.length, (index) {
                        final item = historyData[index];
                        final isLast = index == historyData.length - 1;
                        final statusStr = item['status'].toString().toLowerCase();
                        final isActive = statusStr != 'cancelled' && statusStr != 'rejected';

                        return TimelineItem(
                          title: item['status'].toString().toUpperCase(),
                          subtitle: item['remarks'] ?? '',
                          date: item['created_at'] ?? '',
                          isActive: isActive,
                          isLast: isLast,
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 25),
                ],

                /// DRIVER DETAILS
                if (orderData?['driver_name'] != null) ...[
                  const Text("Driver Details", style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Column(
                      children: [
                        const CircleAvatar(
                          radius: 35,
                          backgroundColor: Colors.teal,
                          child: Icon(Icons.person, color: Colors.white),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          orderData!['driver_name'],
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const SizedBox(height: 5),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            5,
                            (index) => const Icon(Icons.star, color: Colors.orange, size: 18),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          orderData!['driver_email'] ?? "No email provided",
                          style: const TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(height: 15),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[300]),
                            child: const Text("Contact Driver", style: TextStyle(color: Colors.black)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),
                ],

                /// ORDER DETAILS
                const Text("Order Details", style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                buildDetailCard(),
                const SizedBox(height: 20),
              ],
            ),
    );
  }

  Widget buildDetailCard() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          detailRow("Service Type", orderData?['service_name'] ?? "Unknown"),
          detailRow("Pickup Date", orderData?['pickup_date']?.split(' ')[0] ?? "Not specified"),
          detailRow("Pickup Location", orderData?['pickup_location'] ?? "Not specified"),
          detailRow("Delivery Location", orderData?['delivery_location'] ?? "Not specified"),
          detailRow("Order Total", "\$${orderData?['total_amount'] ?? '0.00'}"),
        ],
      ),
    );
  }

  Widget detailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: Colors.grey)),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.blue),
            ),
          ),
        ],
      ),
    );
  }
}
