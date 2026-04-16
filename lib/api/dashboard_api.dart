import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:freshclean/constants/api_constants.dart';

class DashboardApi {
  static Future<Map<String, dynamic>> getDashboardData(String userId) async {
    final url = Uri.parse(ApiConstants.dashboardEndpoint);

    try {
      final response = await http.post(
        url,
        body: {
          "user_id": userId,
        },
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {
        "success": false,
        "message": "Network error: $e",
      };
    }
  }

  static Future<Map<String, dynamic>> getServices() async {
    final url = Uri.parse(ApiConstants.servicesEndpoint);

    try {
      final response = await http.get(url);
      return jsonDecode(response.body);
    } catch (e) {
      return {
        "success": false,
        "message": "Network error: $e",
      };
    }
  }

  static Future<Map<String, dynamic>> getOrders(String userId) async {
    final url = Uri.parse(ApiConstants.ordersEndpoint);

    try {
      final response = await http.post(
        url,
        body: {
          "user_id": userId,
        },
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {
        "success": false,
        "message": "Network error: $e",
      };
    }
  }

  static Future<Map<String, dynamic>> trackOrder(String orderId, String userId) async {
    final url = Uri.parse("${ApiConstants.trackOrderEndpoint}?order_id=$orderId&user_id=$userId");

    try {
      final response = await http.get(url);
      return jsonDecode(response.body);
    } catch (e) {
      return {
        "success": false,
        "message": "Network error: $e",
      };
    }
  }
}
