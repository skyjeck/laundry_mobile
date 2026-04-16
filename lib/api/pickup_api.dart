import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:freshclean/constants/api_constants.dart';

class PickupApi {
  static Future<Map<String, dynamic>> schedulePickup({
    required String userId,
    required String pickupDate,
    required String pickupTime,
    required String location,
    String? specialInstructions,
    required int serviceId,
    required double weight,
    required List<String> items,
    required String deliveryDate,
  }) async {
    final url = Uri.parse(ApiConstants.pickupEndpoint);

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "user_id": userId,
          "pickup_date": pickupDate,
          "pickup_time": pickupTime,
          "location": location,
          "special_instructions": specialInstructions ?? "",
          "service_id": serviceId,
          "weight": weight,
          "items": items,
          "delivery_date": deliveryDate,
        }),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {
        "success": false,
        "message": "Network error: $e",
      };
    }
  }

  static Future<Map<String, dynamic>> verifyPayment({
    required String userId,
    required String orderId,
    required String paymentReference,
  }) async {
    final url = Uri.parse(ApiConstants.verifyPaymentEndpoint);

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "user_id": userId,
          "order_id": orderId,
          "payment_reference": paymentReference,
        }),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {
        "success": false,
        "message": "Network error: $e",
      };
    }
  }

  static Future<Map<String, dynamic>> initializePayment({
    required String userId,
    required String orderId,
    required double amount,
    required String email,
  }) async {
    final url = Uri.parse(ApiConstants.initializePaymentEndpoint);

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "user_id": userId,
          "order_id": orderId,
          "amount": amount,
          "email": email,
        }),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {
        "success": false,
        "message": "Network error: $e",
      };
    }
  }
}
