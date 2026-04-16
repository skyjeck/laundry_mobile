import 'package:flutter/material.dart';
import 'package:freshclean/api/dashboard_api.dart';
import 'package:freshclean/screens/orders_screen.dart';
import 'package:freshclean/screens/pickup_screen.dart';
import 'package:freshclean/screens/service_screen.dart';
import 'package:freshclean/screens/notifications_screen.dart';
import 'package:freshclean/screens/widget/bottombar.dart';

class HomeScreen extends StatefulWidget {
  final Map<String, dynamic>? user;
  const HomeScreen({super.key, this.user});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isLoading = true;
  Map<String, dynamic> stats = {"total_orders": 0, "total_spent": "0.00"};
  List<dynamic> orders = [];
  List<dynamic> services = [];

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  void fetchData() async {
    setState(() {
      isLoading = true;
    });

    final userId = widget.user?['id']?.toString() ?? "1"; // Default to 1 for testing if not provided
    
    final dashboardData = await DashboardApi.getDashboardData(userId);
    final servicesData = await DashboardApi.getServices();

    if (mounted) {
      setState(() {
        if (dashboardData['success'] == true) {
          stats = dashboardData['stats'];
          orders = dashboardData['orders'];
        }
        if (servicesData['success'] == true) {
          services = servicesData['services'];
        }
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final userName = widget.user?['name'] ?? "User";

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      bottomNavigationBar: CustomBottomNav(
        currentIndex: 0,
        user: widget.user,
      ),
      body: SafeArea(
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: () async => fetchData(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: ListView(
                    children: [
                      const SizedBox(height: 10),

                      /// HEADER
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Good Morning,",
                                style: TextStyle(color: Colors.grey),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                userName,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Stack(
                            children: [
                              CircleAvatar(
                                radius: 22,
                                backgroundColor: const Color(0xFFEAF3FF),
                                child: IconButton(
                                  onPressed: () {
                                    Navigator.push(context, MaterialPageRoute(builder: (context) => const NotificationsScreen()));
                                  },
                                  icon: const Icon(
                                    Icons.notifications_none,
                                    color: Colors.blue,
                                  ),
                                ),
                              ),
                              Positioned(
                                right: 2,
                                top: 2,
                                child: Container(
                                  height: 10,
                                  width: 10,
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 25),

                      /// STATS BOX (Optional Addition to show real stats)
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              "Total Orders",
                              stats['total_orders'].toString(),
                              Icons.shopping_bag_outlined,
                              Colors.orange,
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: _buildStatCard(
                              "Total Spent",
                              "\$${stats['total_spent']}",
                              Icons.account_balance_wallet_outlined,
                              Colors.green,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 25),

                      /// PICKUP BUTTON
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const SchedulePickupScreen(),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          decoration: BoxDecoration(
                            color: Colors.blue,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.blue.withOpacity(0.3),
                                blurRadius: 10,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add, color: Colors.white),
                              SizedBox(width: 10),
                              Text(
                                "Schedule a Pickup",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),

                      /// ACTIVE ORDERS
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Recent Orders",
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => OrdersScreen(user: widget.user),
                                ),
                              );
                            },
                            child: const Text("View All", style: TextStyle(color: Colors.blue)),
                          ),
                        ],
                      ),

                      const SizedBox(height: 15),

                      /// ORDERS LIST
                      orders.isEmpty
                          ? const Center(child: Text("No recent orders found"))
                          : Column(
                              children: orders.map((order) => _buildOrderCard(order)).toList(),
                            ),

                      const SizedBox(height: 30),

                      /// SERVICES
                      const Text(
                        "Our Services",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),

                      const SizedBox(height: 15),

                      services.isEmpty
                          ? const Center(child: Text("No services available"))
                          : SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: services.map((service) => Padding(
                                  padding: const EdgeInsets.only(right: 15),
                                  child: ServiceCard(
                                    icon: _getServiceIcon(service['service_name']),
                                    title: service['service_name'],
                                  ),
                                )).toList(),
                              ),
                            ),

                      const SizedBox(height: 30),

                      /// DISCOUNT CARD
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2C3E50),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "First Order Discount",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              "Get 20% off your first laundry experience with us.",
                              style: TextStyle(color: Colors.white70),
                            ),
                            const SizedBox(height: 15),
                            ElevatedButton(
                              onPressed: () {},
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: const Text("Claim Now"),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(color: Colors.grey[600], fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(dynamic order) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF3FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _getServiceIcon(order['service_name'] ?? ""),
              color: Colors.blue,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Order #${order['order_id']}",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 5),
                Text(
                  "Status: ${order['status'].toString().toUpperCase()}",
                  style: TextStyle(
                    fontSize: 12,
                    color: _getStatusColor(order['status']),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Date: ${order['date']}",
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ),
          Text(
            "\$${order['price']}",
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ],
      ),
    );
  }

  IconData _getServiceIcon(String serviceName) {
    serviceName = serviceName.toLowerCase();
    if (serviceName.contains("wash")) return Icons.local_laundry_service;
    if (serviceName.contains("dry")) return Icons.checkroom;
    if (serviceName.contains("iron")) return Icons.iron;
    return Icons.inventory_2_outlined;
  }

  Color _getStatusColor(String status) {
    status = status.toLowerCase();
    if (status.contains("pending")) return Colors.orange;
    if (status.contains("progress")) return Colors.blue;
    if (status.contains("completed")) return Colors.green;
    return Colors.grey;
  }
}
