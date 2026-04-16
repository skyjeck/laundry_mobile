import 'package:flutter/material.dart';
import 'package:freshclean/api/dashboard_api.dart';
import 'package:freshclean/screens/widget/bottombar.dart';

class PriceScreen extends StatefulWidget {
  final Map<String, dynamic>? user;
  const PriceScreen({super.key, this.user});

  @override
  State<PriceScreen> createState() => _PriceScreenState();
}

class _PriceScreenState extends State<PriceScreen> {
  bool isLoading = true;
  List<dynamic> servicesList = [];
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    fetchPricing();
  }

  Future<void> fetchPricing() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    final response = await DashboardApi.getServices();

    if (mounted) {
      if (response['success'] == true) {
        setState(() {
          servicesList = response['services'] ?? [];
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = response['message'] ?? 'Failed to load services';
          isLoading = false;
        });
      }
    }
  }

  IconData _getServiceIcon(String serviceName) {
    serviceName = serviceName.toLowerCase();
    if (serviceName.contains("wash")) return Icons.local_laundry_service_outlined;
    if (serviceName.contains("dry")) return Icons.checkroom_outlined;
    if (serviceName.contains("iron")) return Icons.iron_outlined;
    if (serviceName.contains("alter")) return Icons.content_cut_outlined;
    if (serviceName.contains("delivery")) return Icons.local_shipping_outlined;
    return Icons.cleaning_services_outlined;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      bottomNavigationBar: CustomBottomNav(
        currentIndex: 2,
        user: widget.user,
      ),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Pricing & Services",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 60, color: Colors.red),
            const SizedBox(height: 15),
            Text(
              errorMessage!,
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: fetchPricing,
              child: const Text("Retry"),
            ),
          ],
        ),
      );
    }

    if (servicesList.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cleaning_services, size: 80, color: Colors.grey[300]),
            const SizedBox(height: 20),
            Text(
              "No services found.",
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: fetchPricing,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        itemCount: servicesList.length,
        itemBuilder: (context, index) {
          final service = servicesList[index];
          return _buildPriceCard(service);
        },
      ),
    );
  }

  Widget _buildPriceCard(dynamic service) {
    final String serviceName = service['service_name'] ?? "Unknown Service";
    final String basePrice = service['base_price']?.toString() ?? "0.00";

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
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
              _getServiceIcon(serviceName),
              color: Colors.blue,
              size: 28,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  serviceName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "Price starting from",
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              "\$$basePrice",
              style: const TextStyle(
                color: Colors.blue,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
