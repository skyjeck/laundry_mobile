import 'package:flutter/material.dart';
import 'package:freshclean/api/dashboard_api.dart';
import 'package:freshclean/screens/dashboard_screen.dart';
import 'package:freshclean/screens/order_tracking_screen.dart';

import 'package:freshclean/screens/widget/bottombar.dart';

class OrdersScreen extends StatefulWidget {
  final Map<String, dynamic>? user;
  const OrdersScreen({super.key, this.user});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool isLoading = true;
  List<dynamic> allOrders = [];
  List<dynamic> filteredOrders = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(_handleTabSelection);
    fetchOrders();
  }

  void _handleTabSelection() {
    if (_tabController.indexIsChanging) {
      _filterOrders();
    }
  }

  void fetchOrders() async {
    setState(() => isLoading = true);

    final userId = widget.user?['id']?.toString() ?? "1";
    final response = await DashboardApi.getOrders(userId);

    if (mounted) {
      setState(() {
        if (response['success'] == true) {
          allOrders = response['orders'];
          _filterOrders();
        }
        isLoading = false;
      });
    }
  }

  void _filterOrders() {
    setState(() {
      if (_tabController.index == 0) {
        filteredOrders = allOrders;
      } else if (_tabController.index == 1) {
        filteredOrders = allOrders
            .where(
              (o) =>
                  o['status'].toString().toLowerCase() != 'completed' &&
                  o['status'].toString().toLowerCase() != 'delivered',
            )
            .toList();
      } else {
        filteredOrders = allOrders
            .where(
              (o) =>
                  o['status'].toString().toLowerCase() == 'completed' ||
                  o['status'].toString().toLowerCase() == 'delivered',
            )
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "My Orders",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.blue,
          unselectedLabelColor: Colors.grey,
          indicatorColor: Colors.blue,
          tabs: const [
            Tab(text: "All"),
            Tab(text: "Active"),
            Tab(text: "Completed"),
          ],
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () async => fetchOrders(),
              child: filteredOrders.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: filteredOrders.length,
                      itemBuilder: (context, index) {
                        return _buildOrderCard(filteredOrders[index]);
                      },
                    ),
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_bag_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 20),
          Text(
            "No orders found",
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            "You haven't placed any orders yet.",
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(dynamic order) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                OrderDetailsScreen(orderId: order['order_id'].toString()),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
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
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        order['service_name'] ?? "General Service",
                        style: TextStyle(color: Colors.grey[600], fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Text(
                  "\$${order['price']}",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today,
                      size: 14,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      order['date'].toString(),
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor(order['status']).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    order['status'].toString().toUpperCase(),
                    style: TextStyle(
                      fontSize: 10,
                      color: _getStatusColor(order['status']),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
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
    if (status.contains("progress") || status.contains("accepted")) {
      return Colors.blue;
    }
    if (status.contains("completed") || status.contains("delivered")) {
      return Colors.green;
    }
    return Colors.grey;
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}
