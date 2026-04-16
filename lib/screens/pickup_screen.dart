import 'package:flutter/material.dart';
import 'package:freshclean/api/dashboard_api.dart';
import 'package:freshclean/api/pickup_api.dart';
import 'package:freshclean/api/session_manager.dart';
import 'package:flutter_paystack_plus/flutter_paystack_plus.dart';

class SchedulePickupScreen extends StatefulWidget {
  const SchedulePickupScreen({super.key});

  @override
  State<SchedulePickupScreen> createState() => _SchedulePickupScreenState();
}

class _SchedulePickupScreenState extends State<SchedulePickupScreen> {
  DateTime pickupDate = DateTime.now().add(const Duration(days: 1));
  DateTime deliveryDate = DateTime.now().add(const Duration(days: 3));
  String pickupTimeSlot = "08:00 AM - 10:00 AM"; // Default slot
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _instructionsController = TextEditingController();

  List<dynamic> services = [];
  Map<String, dynamic>? selectedService;
  int weight = 0; 
  List<String> selectedItems = [];

  final Map<String, int> _itemWeights = {
    "Shirts": 2,
    "Pants": 3,
    "Bedding": 10,
    "Towels": 5,
  };

  void _updateWeight() {
    int newWeight = 0;
    for (var item in selectedItems) {
      newWeight += _itemWeights[item] ?? 0;
    }
    setState(() => weight = newWeight);
  }
  bool isLoading = false;
  bool isServicesLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchServices();
  }

  Future<void> _fetchServices() async {
    final response = await DashboardApi.getServices();
    if (mounted) {
      setState(() {
        if (response['success'] == true) {
          services = response['services'];
          if (services.isNotEmpty) {
            selectedService = services[0];
          }
        }
        isServicesLoading = false;
      });
    }
  }

  Future<void> _selectDate(BuildContext context, bool isPickup) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isPickup ? pickupDate : deliveryDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null) {
      setState(() {
        if (isPickup) {
          pickupDate = picked;
          if (deliveryDate.isBefore(pickupDate)) {
            deliveryDate = pickupDate.add(const Duration(days: 2));
          }
        } else {
          deliveryDate = picked;
        }
      });
    }
  }

  Future<void> _selectTimeSlot(BuildContext context) async {
    final List<String> timeSlots = [
      "08:00 AM - 10:00 AM",
      "10:00 AM - 12:00 PM",
      "01:00 PM - 03:00 PM",
      "03:00 PM - 05:00 PM",
      "05:00 PM - 07:00 PM",
    ];

    await showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Select a Pickup Time Slot",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),
              ...timeSlots.map((slot) {
                return ListTile(
                  title: Text(slot),
                  trailing: pickupTimeSlot == slot
                      ? const Icon(Icons.check, color: Colors.blue)
                      : null,
                  onTap: () {
                    setState(() => pickupTimeSlot = slot);
                    Navigator.pop(context);
                  },
                );
              }),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  void _schedulePickup() async {
    if (selectedService == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please select a service")));
      return;
    }

    setState(() => isLoading = true);

    final user = await SessionManager.getUser();
    if (user == null) {
      if (mounted) {
        setState(() => isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("User session not found. Please log in again."),
          ),
        );
      }
      return;
    }

    final userId = user['id'] ?? user['user_id'];
    if (userId == null) {
      if (mounted) {
        setState(() => isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Invalid user data. Please log in again."),
          ),
        );
      }
      return;
    }

    final response = await PickupApi.schedulePickup(
      userId: userId.toString(),
      pickupDate: "${pickupDate.toLocal()}".split(' ')[0],
      pickupTime: pickupTimeSlot,
      location: _locationController.text,
      specialInstructions: _instructionsController.text,
      serviceId: int.parse(selectedService!['service_id'].toString()),
      weight: weight.toDouble(),
      items: selectedItems,
      deliveryDate: "${deliveryDate.toLocal()}".split(' ')[0],
    );

    if (mounted) {
      if (response['success'] == true) {
        final orderId = response['order_id'];
        final totalAmount = response['total_amount'];
        final userEmail = user['email'] ?? "";

        // Start Payment Process
        _initializeAndProcessPayment(
          totalAmount.toDouble(),
          userEmail,
          orderId.toString(),
          userId.toString(),
        );
      } else {
        setState(() => isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response['message'] ?? "Failed to schedule pickup"),
          ),
        );
      }
    }
  }

  void _initializeAndProcessPayment(
    double amount,
    String email,
    String orderId,
    String userId,
  ) async {
    debugPrint("Starting payment initialization for order $orderId");
    try {
      // 1. Get Authorization URL from our backend
      final initResponse = await PickupApi.initializePayment(
        userId: userId,
        orderId: orderId,
        amount: amount,
        email: email,
      );

      debugPrint("Init Response: $initResponse");

      if (initResponse['success'] != true) {
        debugPrint("Init Failed: ${initResponse['message']}");
        if (mounted) setState(() => isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Payment Init Error: ${initResponse['message']}"),
          ),
        );
        return;
      }

      final authUrl = initResponse['authorization_url'];
      final reference = initResponse['reference'];
      debugPrint("Launching Paystack WebView with reference: $reference");

      // 2. Launch flutter_paystack_plus WebView popup
      await FlutterPaystackPlus.openPaystackPopup(
        context: context,
        authorizationUrl: authUrl,
        customerEmail: email,
        amount: (amount * 100).round().toString(),
        reference: reference,
        callBackUrl: 'https://freshclean.com/verify',
        onSuccess: () async {
          debugPrint(
            "Payment Successful at Paystack UI. Waiting 5s before verification...",
          );
          // Wait 5 seconds to allow Paystack backend to sync
          await Future.delayed(const Duration(seconds: 5));
          // 3. Complete verification with backend
          _verifyPayment(userId, orderId, reference);
        },
        onClosed: () {
          debugPrint("Paystack WebView closed by user.");
          if (mounted) {
            setState(() => isLoading = false);
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text("Payment cancelled")));
          }
        },
      );
    } catch (e) {
      debugPrint("Payment Flow Exception: $e");
      if (mounted) setState(() => isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Payment Flow Error: $e")));
    }
  }

  void _verifyPayment(String userId, String orderId, String reference) async {
    debugPrint("Verifying reference $reference on backend for order $orderId");
    final response = await PickupApi.verifyPayment(
      userId: userId,
      orderId: orderId,
      paymentReference: reference,
    );

    debugPrint("Verify Response: $response");

    if (mounted) {
      setState(() => isLoading = false);

      if (response['success'] == true) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            title: const Text("Success"),
            content: const Text(
              "Order scheduled and payment verified successfully!",
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  Navigator.of(context).pop();
                },
                child: const Text("OK"),
              ),
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response['message'] ?? "Failed to verify payment"),
          ),
        );
      }
    }
  }

  double _calculateTotal() {
    if (selectedService == null) return 0.0;
    double basePrice =
        double.tryParse(selectedService!['base_price'].toString()) ?? 0.0;
    return (weight * basePrice) + 6.0; // $3 pickup + $3 delivery
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Schedule Pickup",
          style: TextStyle(color: Colors.black),
        ),
        centerTitle: true,
      ),
      body: isServicesLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  "Pickup Details",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 15),
                GestureDetector(
                  onTap: () => _selectDate(context, true),
                  child: buildInputField(
                    icon: Icons.calendar_today,
                    text: "${pickupDate.toLocal()}".split(' ')[0],
                  ),
                ),
                const SizedBox(height: 15),
                GestureDetector(
                  onTap: () => _selectTimeSlot(context),
                  child: buildInputField(
                    icon: Icons.access_time,
                    text: pickupTimeSlot,
                    trailing: Icons.keyboard_arrow_down,
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: _locationController,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(
                      Icons.location_on,
                      color: Colors.grey,
                    ),
                    hintText: "Pickup Location",
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: _instructionsController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: "Gate code, instructions, etc.",
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 25),
                const Text(
                  "Laundry Details",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 15),
                // Service Type selection
                if (services.isNotEmpty)
                  SizedBox(
                    height: 50,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: services.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (ctx, index) {
                        final service = services[index];
                        bool isSelected =
                            selectedService?['service_id'] ==
                            service['service_id'];
                        return GestureDetector(
                          onTap: () =>
                              setState(() => selectedService = service),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Colors.blue.withOpacity(0.1)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? Colors.blue
                                    : Colors.grey.shade300,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                service['service_name'],
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.blue
                                      : Colors.black,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 20),
                const Text("Estimated Weight (lbs)"),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove),
                        onPressed: () {
                          if (weight > 1) setState(() => weight--);
                        },
                      ),
                      Text("$weight", style: const TextStyle(fontSize: 18)),
                      IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: () => setState(() => weight++),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const Text("Items to Clean"),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  children: ["Shirts", "Pants", "Bedding", "Towels"].map((
                    item,
                  ) {
                    bool isSelected = selectedItems.contains(item);
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          if (isSelected) {
                            selectedItems.remove(item);
                          } else {
                            selectedItems.add(item);
                          }
                          _updateWeight();
                        });
                      },
                      child: Chip(
                        label: Text(item),
                        backgroundColor: isSelected
                            ? Colors.blue.withOpacity(0.2)
                            : Colors.grey[200],
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                GestureDetector(
                  onTap: () => _selectDate(context, false),
                  child: buildInputField(
                    icon: Icons.local_shipping,
                    text: "${deliveryDate.toLocal()}".split(' ')[0],
                  ),
                ),
                const SizedBox(height: 25),
                const Text(
                  "Order Summary",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                if (selectedService != null)
                  summaryRow(
                    "${selectedService!['service_name']} ($weight lbs x \$${selectedService!['base_price']})",
                    "\$${(weight * (double.tryParse(selectedService!['base_price'].toString()) ?? 0.0)).toStringAsFixed(2)}",
                  ),
                summaryRow("Pickup Fee", "\$3.00"),
                summaryRow("Delivery Fee", "\$3.00"),
                const Divider(),
                summaryRow(
                  "Total",
                  "\$${_calculateTotal().toStringAsFixed(2)}",
                  isBold: true,
                ),
                const SizedBox(height: 30),
                SizedBox(
                  height: 55,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _schedulePickup,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[800],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            "Schedule Pickup",
                            style: TextStyle(fontSize: 16, color: Colors.white),
                          ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
    );
  }

  Widget buildInputField({
    required IconData icon,
    required String text,
    IconData? trailing,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
          if (trailing != null) Icon(trailing, color: Colors.grey),
        ],
      ),
    );
  }

  Widget summaryRow(String title, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
